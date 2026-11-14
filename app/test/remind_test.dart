import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:app/data/choice_store.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/data/task_log.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/notification_plan.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

DailyIndices _data({List<Map<String, Object?>> events = const []}) {
  final j = _json('assets/sample/daily-indices.example.json');
  (j['season_events'] as List).addAll(events);
  return DailyIndices.fromJson(j);
}

DateTime _d(int day) => DateTime(2026, 10, day);

void main() {
  sqfliteFfiInit();

  late MemoryChoiceStore choices;
  UpdateEngine engine(DailyIndices data) => UpdateEngine(
        source: MemoryIndicesSource([data]),
        catalog: _catalog,
        notifications: RecordingNotificationService(),
        widget: RecordingWidgetBridge(),
        choiceStore: choices,
        taskLog: MemoryTaskLog(),
      );
  setUp(() => choices = MemoryChoiceStore());

  test('nhắc đúng một lần, vào ngày thứ 3 liền (theo kho tri thức)', () async {
    final e = engine(_data());
    final reminded = <int>[];
    for (var day = 1; day <= 6; day++) {
      if ((await e.compute(_d(day))).remind != null) reminded.add(day);
    }
    expect(_catalog.notifications.remindAfterDays, 3);
    expect(reminded, [3]);
  });

  test('gọi nhiều lần trong cùng ngày vẫn cho cùng kết quả', () async {
    final e = engine(_data());
    await e.compute(_d(1));
    await e.compute(_d(2));
    expect((await e.compute(_d(3))).remindStreak, 3);
    expect((await e.compute(_d(3))).remindStreak, 3);
  });

  test('đứt quãng một ngày thì đếm lại từ đầu', () async {
    final e = engine(_data());
    final reminded = <int>[];
    for (final day in [1, 2, 4, 5, 6]) {
      if ((await e.compute(_d(day))).remind != null) reminded.add(day);
    }
    expect(reminded, [6]);
  });

  test('đã chọn phương án thì không nhắc', () async {
    await choices.save(Choice('cho_nuoc', 'bom', _d(1)));
    final e = engine(_data());
    for (var day = 1; day <= 3; day++) {
      expect((await e.compute(_d(day))).remind, isNull);
    }
  });

  test('lựa chọn chỉ có hiệu lực trong đợt việc lúc chọn; việc bật lại là đợt mới', () async {
    await choices.save(Choice('cho_nuoc', 'bom', _d(1)));
    final e = engine(_data());
    expect((await e.compute(_d(1))).choices.keys, ['cho_nuoc']);
    expect((await e.compute(_d(2))).choices.keys, ['cho_nuoc']);
    // Day 3 has no task (run breaks). Day 4 the task fires again: option buttons must reappear and it gets reminded.
    final again = await e.compute(_d(4));
    expect(again.choices, isEmpty);
    final l = lookupAppLocalizations(const Locale('vi'));
    final brief = planNotifications(again, _catalog, l, now: _d(4)).firstWhere((p) => p.kind == NotifKind.brief);
    expect(brief.actions, hasLength(3));
    await e.compute(_d(5));
    expect((await e.compute(_d(6))).remind, isNotNull);
    // The old pick is still self-checked (within 30 days), it just does not block the new run.
    expect(again.checks.keys, ['cho_nuoc']);
  });

  test('chọn từ thông báo tính sẵn hôm trước (ngày ghi trong nút) vẫn thuộc đợt hiện tại', () async {
    final e = engine(_data());
    await e.compute(_d(1));
    await choices.save(Choice('cho_nuoc', 'bom', _d(1)));
    expect((await e.compute(_d(2))).choices.keys, ['cho_nuoc']);
  });

  test('vệ tinh đã thấy dấu hiệu làm thì không nhắc', () async {
    final e = engine(_data(events: [
      {'type': 'water_up', 'date': '2026-10-02', 'confidence': {'level': 'vua', 'reason': ''}},
    ]));
    for (var day = 1; day <= 3; day++) {
      expect((await e.compute(_d(day))).remind, isNull);
    }
  });

  test('thông báo nhắc lại có tên việc, số ngày và nút phương án', () async {
    final e = engine(_data());
    await e.compute(_d(1));
    await e.compute(_d(2));
    final plans = planNotifications(await e.compute(_d(3)), _catalog, lookupAppLocalizations(const Locale('vi')), now: _d(3));
    final r = plans.firstWhere((p) => p.kind == NotifKind.remind);
    expect(r.title, 'Nhắc lại: cho nước vào ruộng');
    expect(r.body, contains('3 ngày'));
    expect(r.actions, hasLength(3));
  });

  for (final entry in <String, TaskLog Function()>{
    'bộ nhớ': MemoryTaskLog.new,
    'SQLite': () => SqfliteTaskLog(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  }.entries) {
    test('nhật ký việc (${entry.key}): đếm ngày liền, ghi trùng không sao, không nhìn trước', () async {
      final log = entry.value();
      for (final day in [1, 2, 2, 3, 5]) {
        await log.record('cho_nuoc', _d(day));
      }
      expect(await log.streak('cho_nuoc', _d(3)), 3);
      expect(await log.streak('cho_nuoc', _d(4)), 0);
      expect(await log.streak('cho_nuoc', _d(2)), 2);
      expect(await log.streak('viec_khac', _d(3)), 0);
      if (log is SqfliteTaskLog) await log.close();
    });
  }
}
