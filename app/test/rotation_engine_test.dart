// Rotation engine (team decision 14/11/2026: plans by code, no LLM): branches from the transition table, ranked by
// the multi-criteria score for the farmer's priority, wording from the knowledge base, no made-up number.
import 'dart:convert';
import 'dart:io';

import 'package:app/ai/plan_options.dart';
import 'package:app/ai/plan_validator.dart';
import 'package:app/data/field_profile.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/rotation_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalogJson = _json('assets/knowledge/catalog.json');

KnowledgeCatalog _catalog([void Function(Map<String, dynamic> j)? edit]) {
  final j = jsonDecode(jsonEncode(_catalogJson)) as Map<String, dynamic>;
  edit?.call(j);
  return KnowledgeCatalog.fromJson(j);
}

/// Sample file: sown 27/8, 95-day season, so harvest 30/11 and the milestone opens 9/11; rice 9 seasons in a row,
/// flood frequency 0,1 (locks cucumber and bitter melon).
DailyIndices _data({double? salinity}) {
  final j = _json('assets/sample/daily-indices.example.json');
  if (salinity != null) {
    (j['indices'] as Map)['salinity_canal'] = {
      'value': salinity,
      'unit': '‰',
      'confidence': {'level': 'vua', 'reason': 'đo ở cống'},
      'sources': ['trạm địa phương'],
    };
  }
  return DailyIndices.fromJson(j);
}

Map<ScoreAxisId, int> _only(ScoreAxisId axis) => {for (final a in ScoreAxisId.values) a: a == axis ? 10 : 0};

PlanOptions _plan(
  KnowledgeCatalog c,
  DailyIndices d, {
  Map<ScoreAxisId, int>? levels,
  DateTime? today,
  DateTime? harvestOn,
  bool preview = false,
}) =>
    composeRotationPlan(
      catalog: c,
      data: d,
      currentCrop: 'lua',
      today: today ?? DateTime(2026, 11, 10),
      harvestOn: harvestOn ?? DateTime(2026, 11, 30),
      priority: levels == null ? null : priorityFor(c, d, levels: levels),
      preview: preview,
    )!;

void main() {
  test('ở mốc: A là cách đang làm, B và C là nhánh mở, đạt bộ kiểm, không có số lạ', () {
    final c = _catalog(), d = _data();
    final plan = _plan(c, d);
    expect([for (final o in plan.options) o.key], ['A', 'B', 'C']);
    expect(plan.options.first.isCurrentPractice, isTrue);
    expect(plan.options.first.crop, 'lua');
    expect(plan.isSimulationPreview, isFalse);
    expect(validatePlan(plan, catalog: c, data: d, currentCrop: 'lua'), isEmpty);
    // Every axis has a sourced number from the agronomy lane's table: nothing waits.
    for (final o in plan.options) {
      expect(o.score!.missingAxes, isEmpty, reason: o.crop);
    }
  });

  test('tự chỉnh theo ruộng: bắt đầu từ mức của Nông học, ruộng lúa 9 vụ liền thì thanh "lợi cho đất" lên, có lý do kèm số', () {
    final c = _catalog(), d = _data();
    final p = priorityFor(c, d);
    expect(p.auto, isTrue);
    expect(p.level(ScoreAxisId.soil), greaterThan(c.rotationScoring!.defaultLevels[ScoreAxisId.soil]!));
    expect(p.rankOf(ScoreAxisId.soil), 1);
    expect(p.reasons, contains('Ruộng đã làm lúa 9 vụ liền.'));
    expect(_plan(c, d).priority!.auto, isTrue);
  });

  test('mức tay: 4 thanh 0–10, trọng số theo tỉ lệ, cùng mức thì cùng hạng', () {
    final c = _catalog(), d = _data();
    final p = priorityFor(c, d, levels: {ScoreAxisId.water: 12, ScoreAxisId.soil: 4, ScoreAxisId.profit: 4});
    expect(p.auto, isFalse);
    expect(p.level(ScoreAxisId.water), 10);
    expect(p.rankOf(ScoreAxisId.soil), p.rankOf(ScoreAxisId.profit));
    final w = c.rotationScoring!.weightsFor(p.levels);
    expect(w.values.reduce((a, b) => a + b), closeTo(1, 1e-9));
    expect(w[ScoreAxisId.water], closeTo(10 / (10 + 5 + 4 + 4), 1e-9));
  });

  test('kéo thanh nào thì cách hợp điều đó lên đầu', () {
    final c = _catalog(), d = _data();
    // No salinity measured: tolerance is compared with 1‰, the level at which the sluice gate closes.
    expect(_plan(c, d, levels: _only(ScoreAxisId.salinity)).options[1].crop, 'nghi_dat');
    expect(_plan(c, d, levels: _only(ScoreAxisId.water)).options[1].crop, 'nghi_dat');
    // Soil: resting the land and mung bean lead (mung bean loses a few points: the fields around still hold water).
    expect(_plan(c, d, levels: _only(ScoreAxisId.soil)).options.skip(1).map((o) => o.crop), ['nghi_dat', 'dau_xanh']);
    final profit = _plan(c, d, levels: _only(ScoreAxisId.profit));
    expect(profit.options[1].crop, 'dau_xanh');
    // Harvest on 30/11: watermelon cannot be sown by 05/12 to sell at Tết, so it waits for next year and ranks last.
    final melon = profit.ranking.firstWhere((r) => r.crop == 'dua_hau');
    expect(melon.waitUntil, isNotNull);
    expect(profit.ranking.indexWhere((r) => r.crop == 'dua_hau'), greaterThan(profit.ranking.indexWhere((r) => r.crop == 'bap')));
    // Crops without numbers (peanut) rank after every crop with a full score.
    final open = profit.ranking.where((r) => !r.locked && r.waitUntil == null).toList();
    expect(open.last.missingAxes, isNotEmpty);
    // The comparison table gets the sourced number behind each axis.
    final water = profit.options[1].score!.axis(ScoreAxisId.water)!;
    expect((water.value, water.unit), (3200, 'm³/ha'));
    expect(water.source, contains('FAO-56'));
    expect(validatePlan(profit, catalog: c, data: d, currentCrop: 'lua'), isEmpty);
  });

  test('gặt sớm kịp lịch dưa Tết: thanh "tiền lời" đưa dưa hấu lên B', () {
    final c = _catalog(), d = _data();
    final plan = _plan(c, d, levels: _only(ScoreAxisId.profit), today: DateTime(2026, 10, 25), harvestOn: DateTime(2026, 11, 10));
    expect(plan.options[1].crop, 'dua_hau');
    expect(plan.options[1].calendar!.sow.isBefore(DateTime(2026, 12, 6)), isTrue);
  });

  test('xếp theo điểm: cao xếp trước; B, C là 2 cách điểm cao nhất có đủ số, không lấy giống lúa chung số với A', () {
    final c = _catalog(), d = _data();
    for (final (today, harvest) in [
      (DateTime(2026, 11, 10), DateTime(2026, 11, 30)),
      // Before Thu Đông harvest: only rice can be sown soon, the dry-season crops wait about 3 months.
      (DateTime(2026, 8, 1), DateTime(2026, 8, 20)),
    ]) {
      final plan = _plan(c, d, today: today, harvestOn: harvest);
      final placed = plan.ranking.where((r) => r.placed && r.missingAxes.isEmpty).toList();
      for (var i = 1; i < placed.length; i++) {
        expect(placed[i - 1].total!, greaterThanOrEqualTo(placed[i].total!), reason: '$harvest');
      }
      final bc = plan.ranking.where((r) => r.planKey == 'B' || r.planKey == 'C').toList();
      expect(bc.every((r) => !r.sameNumbersAsCurrent && r.missingAxes.isEmpty), isTrue, reason: '$harvest');
      final best = placed.where((r) => r.planKey != 'A').take(2).map((r) => r.strategyId);
      expect(bc.map((r) => r.strategyId), unorderedEquals(best), reason: '$harvest');
    }
  });

  test('mặn đo ở kênh 1,6‰: khóa đậu xanh và dưa hấu, lúa có câu rủi ro, xếp hạng ghi lý do khóa', () {
    final plan = _plan(_catalog(), _data(salinity: 1.6));
    final locked = {for (final r in plan.ranking.where((r) => r.locked)) r.crop: r.lockReasons.join()};
    expect(locked.keys, containsAll(['dau_xanh', 'dua_hau']));
    expect(locked['dau_xanh'], contains('1,5‰'));
    expect(plan.options.map((o) => o.crop), isNot(contains('dau_xanh')));
    final a = plan.options.first;
    expect(a.score!.axis(ScoreAxisId.salinity)!.score, 0);
    expect(a.risks, contains('Độ mặn đo ở cống đã tới mức cây này khó chịu được.'));
    final p = priorityFor(_catalog(), _data(salinity: 1.6));
    expect(p.reasons, contains('Mặn ở kênh đang 1,6‰, từ 1‰ là cống phải đóng.'));
  });

  test('trước mốc vẫn có 3 cách làm, đánh dấu mô phỏng, lịch gieo sau ngày gặt và đủ ngày nghỉ', () {
    final c = _catalog();
    final plan = _plan(c, _data(), today: DateTime(2026, 10, 1), preview: true);
    expect(plan.isSimulationPreview, isTrue);
    expect(plan.options, hasLength(3));
    for (final o in plan.options) {
      final t = c.transition('lua', o.crop)!;
      expect(o.calendar!.fallowDays, greaterThanOrEqualTo(t.minFallowDays));
      expect(o.calendar!.sow.isAfter(DateTime(2026, 11, 30)), isTrue);
    }
  });

  test('hồ sơ cũ chưa có 4 thanh thì để app tự chỉnh; ưu tiên gửi pipeline suy từ thanh lời và đất', () {
    expect(FieldProfile.fromJson({'priority': 'loi_nhieu', 'balance': 0}).weights, isNull);
    expect(const FieldProfile(weights: {'profit': 10, 'soil': 2}).priority, 'loi_nhieu');
    expect(const FieldProfile().priority, 'an_toan');
    final back = FieldProfile.fromJson(const FieldProfile(weights: {'water': 7}).toJson());
    expect(back.weights, {'water': 7});
    expect(back.copyWith(autoWeights: true).weights, isNull);
  });
}
