import 'dart:convert';
import 'dart:io';

import 'package:app/data/choice_store.dart';
import 'package:app/data/field_profile.dart';
import 'package:app/data/models.dart';
import 'package:app/data/task_log.dart';
import 'package:app/domain/rules.dart';
import 'package:app/domain/season_history.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
final _data = DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'));

DateTime _d(int day) => DateTime(2026, 10, day);

void main() {
  sqfliteFfiInit();

  group('lịch sử vụ', () {
    test('gom ngày liền thành đợt, gắn lựa chọn trong đợt, đếm đã chọn', () async {
      final log = MemoryTaskLog();
      for (final d in [1, 2, 3, 6, 7]) {
        await log.record('cho_nuoc', _d(d));
      }
      final choices = MemoryChoiceStore();
      await choices.save(Choice('cho_nuoc', 'bom', _d(2)));
      final h = await buildSeasonHistory(catalog: _catalog, log: log, choices: choices, data: _data, from: _d(1), day: _d(7));
      expect(h.runs.map((r) => (r.start.day, r.end.day)), [(1, 3), (6, 7)]);
      expect(h.runs.first.choice?.optionId, 'bom');
      expect(h.runs.last.choice, isNull, reason: 'lựa chọn của đợt trước không tính cho đợt sau');
      expect(h.reported, 2);
      expect(h.chosen, 1);
      expect(h.runs.last.ongoingOn(_d(7)), isTrue);
      expect(h.runs.first.ongoingOn(_d(7)), isFalse);
    });

    test('không nhìn trước: ngày và lựa chọn sau hôm nay không tính', () async {
      final log = MemoryTaskLog();
      await log.record('cho_nuoc', _d(1));
      await log.record('cho_nuoc', _d(9));
      final choices = MemoryChoiceStore();
      await choices.save(Choice('cho_nuoc', 'bom', _d(9)));
      final h = await buildSeasonHistory(catalog: _catalog, log: log, choices: choices, data: _data, from: _d(1), day: _d(5));
      expect(h.runs, hasLength(1));
      expect(h.chosen, 0);
    });

    test('việc không còn trong kho tri thức thì bỏ qua', () async {
      final log = MemoryTaskLog();
      await log.record('viec_cu', _d(1));
      final h = await buildSeasonHistory(catalog: _catalog, log: log, choices: MemoryChoiceStore(), data: _data, from: _d(1), day: _d(2));
      expect(h.runs, isEmpty);
    });
  });

  for (final entry in <String, TaskLog Function()>{
    'bộ nhớ': MemoryTaskLog.new,
    'SQLite': () => SqfliteTaskLog(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  }.entries) {
    test('nhật ký việc (${entry.key}): đọc theo khoảng ngày, xếp theo ngày', () async {
      final log = entry.value();
      await log.record('b', _d(3));
      await log.record('a', _d(1));
      await log.record('a', _d(9));
      expect(await log.entries(_d(1), _d(5)), [('a', _d(1)), ('b', _d(3))]);
      if (log is SqfliteTaskLog) await log.close();
    });
  }

  for (final entry in <String, ChoiceStore Function()>{
    'bộ nhớ': MemoryChoiceStore.new,
    'SQLite': () => SqfliteChoiceStore(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  }.entries) {
    test('kho lựa chọn (${entry.key}): đọc mọi lần chọn tới một ngày', () async {
      final store = entry.value();
      await store.save(Choice('cho_nuoc', 'bom', _d(1)));
      await store.save(Choice('cho_nuoc', 'cong', _d(5)));
      await store.save(Choice('cho_nuoc', 'khong', _d(9)));
      expect((await store.allAsOf(_d(6))).map((c) => c.optionId), ['bom', 'cong']);
      expect((await store.latestAsOf(_d(6)))['cho_nuoc']?.optionId, 'cong');
      if (store is SqfliteChoiceStore) await store.close();
    });
  }

  for (final entry in <String, FieldProfileStore Function()>{
    'bộ nhớ': MemoryFieldProfileStore.new,
    'SQLite': () => SqfliteFieldProfileStore(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  }.entries) {
    test('kho thửa (${entry.key}): chưa cài đặt thì trống; lưu rồi đọc lại đúng', () async {
      final store = entry.value();
      expect((await store.load()).setupDone, isFalse);
      await store.save(const FieldProfile(
        corners: [(10.0, 105.0), (10.0, 105.001), (9.999, 105.001), (9.999, 105.0)],
        areaM2: 1200,
        cropConfirmed: true,
        weights: {'salinity': 5, 'water': 4, 'soil': 2, 'profit': 10},
        setupDone: true,
      ));
      final p = await store.load();
      expect(p.corners, hasLength(4));
      expect(p.corners[1], (10.0, 105.001));
      expect(p.areaM2, 1200);
      expect(p.cropConfirmed, isTrue);
      expect(p.weights, {'salinity': 5, 'water': 4, 'soil': 2, 'profit': 10});
      expect(p.priority, 'loi_nhieu');
      expect(p.setupDone, isTrue);
      if (store is SqfliteFieldProfileStore) await store.close();
    });
  }

  group('kho tri thức cho giao diện', () {
    test('thẻ giải thích: tên thường gọi trước, tên chuyên môn sau; mã gạch chân gồm cả mục giải thích', () {
      expect(_catalog.glossary['ndvi']?.title, 'Độ xanh của ruộng (NDVI)');
      expect(_catalog.glossary['sodat']?.title, 'Sổ đất');
      expect(_catalog.glossaryTerms, containsAll(['ndvi', 'gdd', 'tincay', 'nguyco']));
    });

    test('câu ví dụ điền số của ruộng, đổi độ xanh sang thang 10', () {
      expect(fillTemplate(_catalog.glossary['ndvi']!.example!, _data), 'Ruộng nhà mình đang xanh 6,1 trên 10. Mọi năm cùng lúc khoảng 6,6.');
    });

    test('mọi câu ví dụ chỉ dùng chỉ số có thật, không có chữ cấm', () {
      for (final g in _catalog.glossary.values) {
        for (final m in RegExp(r'\{([a-z0-9_]+)').allMatches(g.example ?? '')) {
          expect(_catalog.indicators.containsKey(m.group(1)), isTrue, reason: '${g.id}: ${m.group(1)}');
        }
      }
    });

    test('trạng thái đất 3 mức theo số vụ lúa liền nhau', () {
      expect(_catalog.soilState(9)?.level, 'act');
      expect(_catalog.soilState(4)?.level, 'watch');
      expect(_catalog.soilState(0)?.level, 'ok');
      expect(_catalog.soilState(null), isNull);
      // The pipeline's status (rice streak and rest days together) wins, so the Soil Ledger matches what the AI reads.
      expect(_catalog.soilState(7, status: 'nghi_du')?.label, 'Đất được nghỉ đủ');
      expect(_catalog.soilState(4, status: 'lam_lien_tuc_lau_nam')?.level, 'act');
      expect(_catalog.soilState(4, status: 'ma_la')?.level, 'watch');
    });

    test('thẻ bệnh có đủ nội dung, không có tên thuốc', () {
      for (final d in _catalog.diseases.values) {
        expect(d.what, isNotNull, reason: d.id);
        expect(d.now, isNotEmpty, reason: d.id);
        expect('${d.what} ${d.look} ${d.now.join(' ')} ${d.ifSeen}'.toLowerCase(), isNot(contains('thuốc')), reason: d.id);
      }
    });

    test('đọc bản dự báo trong file chỉ số', () {
      final f = _data.forecast!;
      expect(f.issued, DateTime(2026, 9, 30));
      expect(f.days, hasLength(3));
      expect(f.days.first.rhMax, 88);
      expect(f.days.first.tMax, isNull);
    });
  });
}
