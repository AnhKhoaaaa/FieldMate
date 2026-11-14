// The app's disease catalog is copied from knowledge/benh.json; the demo pack has disease risk computed by the pipeline (§9.4).
import 'dart:convert';
import 'dart:io';

import 'package:app/data/models.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations_vi.dart';
import 'package:app/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final catalogJson = _json('assets/knowledge/catalog.json');
  final catalog = KnowledgeCatalog.fromJson(catalogJson);
  final benh = [for (final d in _json('../knowledge/benh.json')['diseases'] as List) d as Map<String, dynamic>];

  test('kho bệnh của app khớp knowledge/benh.json', () {
    expect(catalog.diseases.keys.toList(), [for (final b in benh) b['id']]);
    for (final b in benh) {
      final d = catalog.diseases[b['id']]!;
      expect(d.name, b['name'], reason: b['id']);
      expect(d.what, b['what'], reason: b['id']);
      expect(d.look, b['look'], reason: b['id']);
      expect(d.now, b['now'], reason: b['id']);
      expect(d.ifSeen, b['if_seen'], reason: b['id']);
      expect(d.image, b['image'], reason: b['id']);
      expect((catalogJson['diseases'] as Map)[b['id']]['images'], b['images'], reason: b['id']);
    }
  });

  test('mọi ảnh bệnh có trong app', () {
    for (final b in benh) {
      for (final img in b['images'] as List) {
        expect(File(img as String).existsSync(), isTrue, reason: img);
      }
    }
  });

  test('gói demo có nguy cơ bệnh, mọi mã bệnh đều có trong kho', () {
    final dir = Directory('assets/demo/fields/thua-mau');
    var days = 0;
    for (final f in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final data = DailyIndices.fromJson(_json(f.path));
      for (final r in data.diseaseRisk) {
        expect(catalog.diseases.containsKey(r.disease), isTrue, reason: '${f.path}: ${r.disease}');
        expect(r.confidence.reason, isNotEmpty);
      }
      if (data.diseaseRisk.isNotEmpty) days++;
    }
    expect(days, greaterThan(0));
  });

  test('đọc số ngày dự báo còn thuận và bản tin BVTV; câu lý do chọn đúng lớp', () {
    final l = AppLocalizationsVi();
    Map<String, dynamic> j(int days, {int? ahead, String? issued}) => {
          'disease': 'dao_on',
          'level': 'chuan_bi',
          'days_in_condition': days,
          if (ahead != null) 'forecast_days_in_condition': ahead,
          if (issued != null) 'bulletin': {'issued': issued, 'url': 'https://www.ppd.gov.vn/x.doc'},
          'confidence': {'level': 'vua', 'reason': 'x'},
        };
    final r = DiseaseRisk.fromJson(j(0, ahead: 3, issued: '2020-07-23'));
    expect(r.forecastDays, 3);
    expect(r.bulletinIssued, DateTime(2020, 7, 23));
    expect(diseaseReasonLine(l, DiseaseRisk.fromJson(j(2))), l.diseaseDays(2));
    expect(diseaseReasonLine(l, r), l.diseaseForecastDays(3));
    expect(diseaseReasonLine(l, DiseaseRisk.fromJson(j(0, issued: '2020-07-23'))), l.diseaseBulletin('23/7'));
    expect(diseaseReasonLine(l, DiseaseRisk.fromJson(j(0))), l.diseaseSeasonOnly);
  });

  test('gói demo có khối dự báo đúng ngày phát hành, có bản tin BVTV thật', () {
    var bulletinDays = 0;
    for (final f in Directory('assets/demo/fields/thua-mau').listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final json = _json(f.path);
      final data = DailyIndices.fromJson(json);
      final day = DateTime.parse(json['date'] as String);
      expect(data.forecast?.issued, day, reason: f.path);
      expect(data.forecast!.days.every((d) => d.date.isAfter(day)), isTrue, reason: f.path);
      if (data.diseaseRisk.any((r) => r.bulletinIssued != null)) bulletinDays++;
      for (final r in data.diseaseRisk) {
        if (r.bulletinIssued != null) expect(r.bulletinIssued!.isAfter(day), isFalse, reason: f.path);
      }
    }
    expect(bulletinDays, greaterThan(0));
    final manifest = _json('assets/demo/manifest.json');
    expect((manifest['forecast_substitutes'] as List).single['field'], 'forecast');
  });

  test('kho bệnh có giai đoạn dễ nhiễm, vụ hay gặp; đạo ôn hay gặp vụ Đông Xuân', () {
    final dao = catalog.diseases['dao_on']!;
    expect(dao.stages, contains('de_nhanh'));
    expect(dao.commonIn('Lúa Đông Xuân'), isTrue);
    expect(dao.commonIn('Lúa Hè Thu'), isFalse);
    expect(dao.commonIn(null), isFalse);
    final stageIds = {for (final s in catalog.crops['lua']!.stages) s.id};
    for (final d in catalog.diseases.values) {
      expect(d.stages, isNotEmpty, reason: d.id);
      expect(stageIds.containsAll(d.stages), isTrue, reason: d.id);
    }
  });
}
