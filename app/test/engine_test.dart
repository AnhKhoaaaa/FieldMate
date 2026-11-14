import 'dart:convert';
import 'dart:io';

import 'package:app/core/clock.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/rules.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';

// flutter test runs in app/, so relative paths start there.
Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

DailyIndices _sample() => DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'));
KnowledgeCatalog _catalog() => KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

DailyIndices _withIndices(Map<String, Object?> overrides, {List<Map<String, Object?>> risks = const []}) {
  final j = _json('assets/sample/daily-indices.example.json');
  final idx = j['indices'] as Map<String, dynamic>;
  overrides.forEach((k, v) => (idx[k] as Map<String, dynamic>)['value'] = v);
  j['disease_risk'] = risks;
  return DailyIndices.fromJson(j);
}

void main() {
  test('bản chép trong assets trùng với contracts/', () {
    expect(File('assets/sample/daily-indices.example.json').readAsStringSync(),
        File('../contracts/daily-indices.example.json').readAsStringSync());
  });

  test('lý do độ tin cậy trong file mẫu không có chữ cấm (luật cứng 9)', () {
    final banned = _catalog().bannedTerms;
    for (final e in _sample().indices.entries) {
      for (final term in banned) {
        expect(RegExp('(?<![\\p{L}])${RegExp.escape(term)}(?![\\p{L}])', unicode: true, caseSensitive: false)
            .hasMatch(e.value.confidence.reason), isFalse, reason: '${e.key}: "${e.value.confidence.reason}" có "$term"');
      }
    }
  });

  group('đọc file chỉ số', () {
    test('đọc đủ 3 trường của mỗi chỉ số', () {
      final d = _sample();
      expect(d.date, DateTime(2026, 10, 1));
      expect(d['water_deficit_7d']!.number, 26);
      expect(d['ndvi']!.confidence.level, ConfidenceLevel.thap);
      expect(d['rain_10d']!.normal, 45);
      expect(d.season!.stage, 'lam_dong');
    });

    test('chịu được trường lạ và trường thiếu', () {
      final d = DailyIndices.fromJson({
        'schema_version': '0.2.0',
        'field_id': 'x',
        'date': '2026-10-01',
        'data_as_of': {},
        'indices': {
          'chi_so_moi': {'value': 3, 'unit': 'mm', 'confidence': {'level': 'cao', 'reason': ''}, 'truong_la': 1},
        },
        'truong_la_o_ngoai': true,
      });
      expect(d['chi_so_moi']!.number, 3);
      expect(d.season, isNull);
      expect(d.diseaseRisk, isEmpty);
    });
  });

  group('luật sinh việc', () {
    test('thiếu nước và ruộng khô thì sinh việc cho nước, điền số từ file', () {
      final tasks = evaluateTasks(_catalog(), _sample());
      expect(tasks.map((t) => t.template.id), ['cho_nuoc']);
      expect(tasks.single.reason, contains('mưa 12 mm'));
      expect(tasks.single.reason, contains('khoảng 45 mm'));
      expect(tasks.single.template.options.length, 3);
    });

    test('ruộng đã có nước thì không sinh việc', () {
      expect(evaluateTasks(_catalog(), _withIndices({'field_water': true})), isEmpty);
    });

    test('thiếu chỉ số thì không sinh việc, không tự đặt số', () {
      final d = _withIndices({'water_deficit_7d': null});
      expect(evaluateTasks(_catalog(), d), isEmpty);
      expect(fillTemplate('{khong_co} mm', d), '? mm');
    });

    test('in số kiểu Việt Nam, bỏ số 0 thừa; giá trị đúng/sai không in ra chữ tiếng Anh', () {
      expect(formatValue(0.6), '0,6');
      expect(formatValue(0.61), '0,61');
      expect(formatValue(12.0), '12');
      expect(formatValue(12.34), '12,3');
      expect(formatValue(7), '7');
      expect(fillTemplate('ruộng có nước: {field_water}', _sample()), 'ruộng có nước: ?');
    });

    test('đếm ngày theo lịch, kể cả qua cuối năm', () {
      expect(daysBetween(DateTime(2026, 12, 30), DateTime(2027, 1, 2)), 3);
      expect(daysBetween(DateTime(2026, 10, 5, 23), DateTime(2026, 10, 6, 1)), 1);
      expect(daysBetween(DateTime(2026, 10, 6), DateTime(2026, 10, 1)), -5);
    });

    DailyIndices customStage(String stage, Map<String, Object?> idxValues) {
      final j = _json('assets/sample/daily-indices.example.json');
      (j['season'] as Map<String, dynamic>)['stage'] = stage;
      final idx = j['indices'] as Map<String, dynamic>;
      idxValues.forEach((k, v) {
        idx[k] = {'value': v, 'unit': k == 'rh2m' ? '%' : '', 'confidence': {'level': 'vua', 'reason': ''}};
      });
      return DailyIndices.fromJson(j);
    }

    test('cho nước chỉ bật ở làm đòng và trổ bông, không bật ở đẻ nhánh', () {
      expect(evaluateTasks(_catalog(), customStage('de_nhanh', {})), isEmpty);
      expect(evaluateTasks(_catalog(), customStage('lam_dong', {})).map((t) => t.template.id), ['cho_nuoc']);
      expect(evaluateTasks(_catalog(), customStage('tro_bong', {})).map((t) => t.template.id), ['cho_nuoc']);
    });

    test('trữ nước ngọt bật từ ngưỡng mặn 1‰ ở làm đòng và trổ bông', () {
      expect(
        evaluateTasks(_catalog(), customStage('lam_dong', {'field_water': true, 'salinity_forecast_max': 1.0}))
            .map((t) => t.template.id),
        ['tru_nuoc_ngot'],
      );
      expect(
        evaluateTasks(_catalog(), customStage('de_nhanh', {'field_water': true, 'salinity_forecast_max': 1.0})),
        isEmpty,
      );
    });

    test('nóng lúc trổ: RH2M ≥ 85% nâng lên khẩn, ẩm thấp dưới 55% không tự nâng mức', () {
      final base = evaluateTasks(_catalog(), customStage('tro_bong', {'field_water': true, 'heat_days_35c': 1, 'rh2m': 50}));
      expect(base.map((t) => (t.template.id, t.template.level)), [('han_nong_tro', RiskLevel.chuanBi)]);

      final humid = evaluateTasks(_catalog(), customStage('tro_bong', {'field_water': true, 'heat_days_35c': 1, 'rh2m': 85}));
      expect(humid.map((t) => (t.template.id, t.template.level)), [('han_nong_tro', RiskLevel.khan)]);
    });

    test('lịch thời vụ lúa trong kho tri thức khớp Đông Xuân và Thu Đông', () {
      final wins = _catalog().crops['lua']!.sowWindows;
      expect(
        wins.map((w) => (w.fromMonth, w.fromDay, w.toMonth, w.toDay)),
        containsAll([(10, 10, 1, 10), (7, 5, 10, 15)]),
      );
    });
  });

  group('hàm cập nhật chung', () {
    late RecordingNotificationService notif;
    late RecordingWidgetBridge widget;

    UpdateEngine engine(IndicesSource source) {
      notif = RecordingNotificationService();
      widget = RecordingWidgetBridge();
      return UpdateEngine(source: source, catalog: _catalog(), notifications: notif, widget: widget);
    }

    test('không nhìn trước: ngày trước ngày tính thì chưa có số liệu', () async {
      final r = await engine(MemoryIndicesSource([_sample()])).runDay(DateTime(2026, 9, 30));
      expect(r.status, FieldStatus.noData);
      expect(r.tasks, isEmpty);
    });

    test('đúng ngày thì sinh việc, đăng thông báo và làm mới widget một lần', () async {
      final r = await engine(MemoryIndicesSource([_sample()])).runDay(DateTime(2026, 10, 1));
      expect(r.status, FieldStatus.watch);
      expect(notif.published, hasLength(1));
      expect(widget.updates, hasLength(1));
    });

    test('bệnh chỉ vào bản tin khi nguy cơ từ mức chuẩn bị trở lên', () async {
      final quiet = await engine(MemoryIndicesSource([_sample()])).compute(DateTime(2026, 10, 1));
      expect(quiet.diseaseAlerts, isEmpty);

      final risky = _withIndices({}, risks: [
        {'disease': 'dao_on', 'level': 'chuan_bi', 'days_in_condition': 4, 'confidence': {'level': 'vua', 'reason': ''}},
        {'disease': 'bac_la', 'level': 'khan', 'days_in_condition': 5, 'confidence': {'level': 'vua', 'reason': ''}},
        {'disease': 'kho_van', 'level': 'theo_doi', 'days_in_condition': 1, 'confidence': {'level': 'vua', 'reason': ''}},
      ]);
      final r = await engine(MemoryIndicesSource([risky])).compute(DateTime(2026, 10, 1));
      expect(r.diseaseAlerts.map((a) => a.disease), ['bac_la', 'dao_on']);
      expect(r.status, FieldStatus.act);
    });

    test('nhiều bản thì lấy bản mới nhất không sau ngày đang xét', () async {
      final a = _sample();
      final bJson = _json('assets/sample/daily-indices.example.json')..['date'] = '2026-10-05';
      final src = MemoryIndicesSource([DailyIndices.fromJson(bJson), a]);
      expect((await src.latestAsOf(DateTime(2026, 10, 3)))!.date, DateTime(2026, 10, 1));
      expect((await src.latestAsOf(DateTime(2026, 10, 9)))!.date, DateTime(2026, 10, 5));
    });
  });
}
