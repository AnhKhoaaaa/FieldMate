import 'dart:convert';
import 'dart:io';

import 'package:app/ai/plan_options.dart';
import 'package:app/data/choice_store.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/self_check.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

/// Sample file with no tasks (water deficit 0), plus a "water in" season event on 3/10.
DailyIndices _data() {
  final j = _json('assets/sample/daily-indices.example.json');
  ((j['indices'] as Map)['water_deficit_7d'] as Map)['value'] = 0;
  (j['season_events'] as List).add({
    'type': 'water_up',
    'date': '2026-10-03',
    'confidence': {'level': 'vua', 'reason': 'vệ tinh nhìn xuyên mây thấy mặt nước'},
  });
  return DailyIndices.fromJson(j);
}

void main() {
  sqfliteFfiInit();

  late MemoryChoiceStore choices;
  late MemoryDecisionStore decisions;
  late UpdateEngine engine;

  setUp(() {
    choices = MemoryChoiceStore();
    decisions = MemoryDecisionStore();
    engine = UpdateEngine(
      source: MemoryIndicesSource([_data()]),
      catalog: _catalog,
      notifications: RecordingNotificationService(),
      widget: RecordingWidgetBridge(),
      choiceStore: choices,
      decisionStore: decisions,
    );
  });

  group('tự kiểm trong kết quả của ngày', () {
    test('đã chọn phương án, vệ tinh thấy dấu hiệu: kết quả có "đã làm (chắc)"', () async {
      await choices.save(Choice('cho_nuoc', 'bom', DateTime(2026, 10, 1)));
      final r = await engine.compute(DateTime(2026, 10, 5));
      // Today there is no watering task anymore, so the pick is no longer "current", but it is still self-checked.
      expect(r.choices, isEmpty);
      expect(r.checks['cho_nuoc']?.outcome, CheckOutcome.daLamChac);
    });

    test('lựa chọn quá 30 ngày thì thôi kiểm', () async {
      await choices.save(Choice('cho_nuoc', 'bom', DateTime(2026, 8, 20)));
      expect((await engine.compute(DateTime(2026, 10, 5))).checks, isEmpty);
    });

    test('lựa chọn của việc không còn trong kho tri thức thì bỏ qua', () async {
      await choices.save(Choice('viec_cu', 'x', DateTime(2026, 10, 1)));
      expect((await engine.compute(DateTime(2026, 10, 5))).checks, isEmpty);
    });
  });

  group('cách làm đã chọn ở mốc quyết định', () {
    // Expected harvest 30/11, milestone opens from 9/11.
    final plan = PlanOptions.fromJson(_json('../contracts/plan-options.example.json'));

    test('chưa chọn: mốc đang chờ, trạng thái cần để ý', () async {
      final r = await engine.compute(DateTime(2026, 11, 10));
      expect(r.decisionPending, isTrue);
      expect(r.status, FieldStatus.watch);
    });

    test('đã chọn: không nhắc mốc nữa, ruộng ổn', () async {
      final record = plan.options[1].toDecisionRecord(
          harvestOn: DateTime(2026, 11, 30), chosenOn: DateTime(2026, 11, 10), source: 'template')!;
      await decisions.save(record);
      final r = await engine.compute(DateTime(2026, 11, 12));
      expect(r.decisionMade?.optionKey, 'B');
      expect(r.decisionMade?.sow, DateTime(2026, 12, 20));
      expect(r.decisionPending, isFalse);
      expect(r.status, FieldStatus.ok);
    });

    test('không nhìn trước: chọn ngày 12/11 thì ngày 10/11 vẫn đang chờ', () async {
      await decisions.save(plan.options[0].toDecisionRecord(
          harvestOn: DateTime(2026, 11, 30), chosenOn: DateTime(2026, 11, 12), source: 'ai')!);
      expect((await engine.compute(DateTime(2026, 11, 10))).decisionPending, isTrue);
    });
  });

  final stores = <String, DecisionStore Function()>{
    'bộ nhớ': MemoryDecisionStore.new,
    'SQLite': () => SqfliteDecisionStore(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  };
  for (final entry in stores.entries) {
    test('kho cách làm đã chọn (${entry.key}): lưu, đọc lại, ghi đè', () async {
      final store = entry.value();
      DecisionRecord rec(String key) => DecisionRecord(
            harvestOn: DateTime(2026, 11, 30),
            optionKey: key,
            crop: 'lua',
            sow: DateTime(2026, 12, 10),
            harvest: DateTime(2027, 3, 15),
            chosenOn: DateTime(2026, 11, 10),
            source: 'ai',
          );
      await store.save(rec('A'));
      await store.save(rec('C'));
      final got = await store.forMilestone(DateTime(2026, 11, 30), DateTime(2026, 11, 10));
      expect(got?.optionKey, 'C');
      expect(got?.harvest, DateTime(2027, 3, 15));
      expect(await store.forMilestone(DateTime(2026, 11, 30), DateTime(2026, 11, 9)), isNull);
      if (store is SqfliteDecisionStore) await store.close();
    });

    test('kho cách làm đã chọn (${entry.key}): lựa chọn gần nhất, không nhìn trước', () async {
      final store = entry.value();
      DecisionRecord rec(DateTime harvestOn, DateTime chosenOn, String crop) => DecisionRecord(
            harvestOn: harvestOn, optionKey: 'A', crop: crop, sow: harvestOn.add(const Duration(days: 10)),
            harvest: harvestOn.add(const Duration(days: 100)), chosenOn: chosenOn, source: 'ai');
      expect(await store.latest(DateTime(2027, 1, 1)), isNull);
      await store.save(rec(DateTime(2026, 11, 30), DateTime(2026, 11, 10), 'lua'));
      await store.save(rec(DateTime(2027, 3, 15), DateTime(2027, 2, 20), 'dau_xanh'));
      expect((await store.latest(DateTime(2027, 1, 1)))?.crop, 'lua');
      expect((await store.latest(DateTime(2027, 2, 20)))?.crop, 'dau_xanh');
      if (store is SqfliteDecisionStore) await store.close();
    });
  }
}
