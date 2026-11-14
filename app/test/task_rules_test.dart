// Task catalog (§14: 3–5 tasks, each with a satellite self-check sign) and the newer task template filters.
import 'dart:convert';
import 'dart:io';

import 'package:app/data/models.dart';
import 'package:app/domain/rules.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String p) => jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic>;
final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

DailyIndices _data({Map<String, Object?> set = const {}, Map<String, Object?> season = const {}, bool fallow = false}) {
  final j = _json('assets/sample/daily-indices.example.json');
  final ind = j['indices'] as Map;
  set.forEach((k, v) => ind[k] = {'value': v, 'unit': '', 'confidence': {'level': 'vua', 'reason': 'x'}});
  if (fallow) {
    j['season'] = {'crop': 'lua'};
  } else {
    (j['season'] as Map).addAll(season);
  }
  return DailyIndices.fromJson(j);
}

List<String> _ids(DailyIndices d) => [for (final t in evaluateTasks(_catalog, d)) t.template.id];

void main() {
  test('kho có 3–5 việc đang chạy được, mỗi việc có biểu tượng và một lựa chọn vệ tinh tự kiểm được', () {
    final live = _catalog.tasks.where((t) => t.pendingData == null).toList();
    expect(live.length, inInclusiveRange(3, 5));
    for (final t in live) {
      expect(t.icon, isNotNull, reason: t.id);
      expect(t.options.any((o) => o.isCheckable), isTrue, reason: t.id);
      expect(t.options.any((o) => o.isSkip), isTrue, reason: t.id);
    }
    expect(_catalog.tasks.firstWhere((t) => t.id == 'tru_nuoc_ngot').pendingData, contains('dự báo mặn'));
  });

  test('phơi ruộng: chỉ ngày 30–40 sau gieo, đang đẻ nhánh theo nhiệt tích lũy, ruộng không thiếu nước', () {
    Map<String, Object?> ok = {'stage_by_heat': 'de_nhanh', 'water_deficit_7d': 5};
    expect(_ids(_data(set: ok, season: {'day_in_season': 35, 'stage': 'de_nhanh'})), contains('rut_nuoc_phoi_ruong'));
    expect(_ids(_data(set: ok, season: {'day_in_season': 25, 'stage': 'de_nhanh'})), isNot(contains('rut_nuoc_phoi_ruong')));
    expect(_ids(_data(set: {...ok, 'water_deficit_7d': 25}, season: {'day_in_season': 35, 'stage': 'de_nhanh'})),
        isNot(contains('rut_nuoc_phoi_ruong')));
    final t = evaluateTasks(_catalog, _data(set: ok, season: {'day_in_season': 35, 'stage': 'de_nhanh'}))
        .firstWhere((t) => t.template.id == 'rut_nuoc_phoi_ruong');
    expect(t.reason, startsWith('Lúa ngày 35 sau gieo'));
  });

  test('tháo nước trước gặt: chỉ khi còn 7–15 ngày nữa là gặt', () {
    Map<String, Object?> chin = {'stage_by_heat': 'chin'};
    expect(_ids(_data(set: chin, season: {'day_in_season': 85, 'expected_length_days': 95, 'stage': 'chin'})),
        contains('thao_nuoc_truoc_gat'));
    expect(_ids(_data(set: chin, season: {'day_in_season': 92, 'expected_length_days': 95, 'stage': 'chin'})),
        isNot(contains('thao_nuoc_truoc_gat')));
  });

  test('chờ mưa rồi mới sạ: chỉ khi ruộng đang nghỉ và khả năng mưa về thấp', () {
    expect(_ids(_data(set: {'rain_onset_15d_prob': 11}, fallow: true)), contains('cho_mua_moi_sa'));
    expect(_ids(_data(set: {'rain_onset_15d_prob': 70}, fallow: true)), isNot(contains('cho_mua_moi_sa')));
    // During a season, no "wait for rain to sow" reminder.
    expect(_ids(_data(set: {'rain_onset_15d_prob': 11})), isNot(contains('cho_mua_moi_sa')));
  });

  test('cả năm demo: không ngày nào vừa báo cho nước vừa báo rút nước', () {
    final files = Directory('assets/demo/fields/thua-mau').listSync().whereType<File>().where((f) => f.path.endsWith('.json'));
    final seen = <String>{};
    for (final f in files) {
      final ids = _ids(DailyIndices.fromJson(_json(f.path)));
      seen.addAll(ids);
      final water = ids.contains('cho_nuoc');
      final drain = ids.contains('rut_nuoc_phoi_ruong') || ids.contains('thao_nuoc_truoc_gat');
      expect(water && drain, isFalse, reason: f.path);
    }
    // Every active task shows on at least one day of the demo year. Except han_nong_tro: per NASA POWER,
    // Trà Cú 9/2019–8/2020 has no day ≥ 35 °C (heat_days_35c is always 0), so this task correctly never shows.
    const khongCoTrongNamDemo = {'han_nong_tro'};
    expect(seen, containsAll([
      for (final t in _catalog.tasks)
        if (t.pendingData == null && !khongCoTrongNamDemo.contains(t.id)) t.id
    ]));
    expect(seen.intersection(khongCoTrongNamDemo), isEmpty, reason: 'năm demo có ngày nóng thì bỏ miễn trừ này');
  });
}
