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

/// Test profiles: numbers made up for the test only, never shipped.
void _profiles(Map<String, dynamic> j) {
  Map<String, dynamic> v(num x) => {'value': x, 'source': 'test'};
  final crops = j['crops'] as Map<String, dynamic>;
  crops['lua']['profile'] = {'water_m3_ha': v(12000), 'profit_million_vnd_ha': v(20), 'salt_tolerance_ppt': v(4)};
  crops['dau_xanh']['profile'] = {
    'water_m3_ha': v(3000),
    'profit_million_vnd_ha': v(30),
    'nitrogen_kg_ha': v(40),
    'salt_tolerance_ppt': v(2),
  };
  crops['bap']['profile'] = {'water_m3_ha': v(4500), 'profit_million_vnd_ha': v(40), 'salt_tolerance_ppt': v(3)};
}

PlanOptions _plan(KnowledgeCatalog c, DailyIndices d, {double balance = 0.5, DateTime? today, bool preview = false}) =>
    composeRotationPlan(
      catalog: c,
      data: d,
      currentCrop: 'lua',
      today: today ?? DateTime(2026, 11, 10),
      harvestOn: DateTime(2026, 11, 30),
      balance: balance,
      preview: preview,
    )!;

void main() {
  test('ở mốc: A là cách đang làm, B và C là nhánh mở, đạt bộ kiểm, không có số lạ', () {
    final c = _catalog(), d = _data();
    final plan = _plan(c, d);
    expect([for (final o in plan.options) o.key], ['A', 'B', 'C']);
    expect(plan.options.first.isCurrentPractice, isTrue);
    expect(plan.options.first.crop, 'lua');
    // Locked by flood frequency 0,1 in the rotation table.
    expect(plan.options.map((o) => o.crop), isNot(anyOf(contains('dua_leo'), contains('kho_qua'))));
    expect(plan.isSimulationPreview, isFalse);
    expect(validatePlan(plan, catalog: c, data: d, currentCrop: 'lua'), isEmpty);
  });

  test('chưa có thông số: điểm chỉ theo lợi cho đất, các trục thiếu ghi vào "App chưa biết chắc"', () {
    final plan = _plan(_catalog(), _data());
    // Rice 9 seasons in a row: the table advises switching, so other crops score above rice on soil.
    expect(plan.options.skip(1).every((o) => o.crop != 'lua'), isTrue);
    for (final o in plan.options) {
      expect(o.score!.axis(ScoreAxisId.water)!.missing, isTrue);
      expect(o.score!.axis(ScoreAxisId.soil)!.missing, isFalse);
      expect(o.infoGaps.any((g) => g.contains('nhu cầu nước') && g.contains('tiền lời')), isTrue);
    }
  });

  test('kéo thanh trượt thì đổi thứ tự: phía đất chọn đậu xanh trước, phía lời chọn bắp trước', () {
    final c = _catalog(_profiles), d = _data();
    final safe = _plan(c, d, balance: 1), profit = _plan(c, d, balance: 0);
    expect(safe.options[1].crop, 'dau_xanh');
    expect(profit.options[1].crop, 'bap');
    expect(safe.options[1].score!.total, greaterThan(safe.options[2].score!.total!));
    expect(profit.options[1].score!.balance, 0);
    // The comparison table gets the sourced number behind each axis.
    final water = safe.options[1].score!.axis(ScoreAxisId.water)!;
    expect((water.value, water.unit, water.source), (3000, 'm³/ha', 'test'));
    expect(validatePlan(safe, catalog: c, data: d, currentCrop: 'lua'), isEmpty);
  });

  test('mặn đo ở cống tới ngưỡng chịu của lúa: trục mặn 0 điểm, có câu rủi ro', () {
    final plan = _plan(_catalog(_profiles), _data(salinity: 5));
    final a = plan.options.first;
    expect(a.score!.axis(ScoreAxisId.salinity)!.score, 0);
    expect(a.risks, contains('Độ mặn đo ở cống đã tới mức cây này khó chịu được.'));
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

  test('hồ sơ cũ chỉ có ưu tiên chữ vẫn đọc ra vị trí thanh trượt', () {
    expect(FieldProfile.fromJson({'priority': 'loi_nhieu'}).balance, 0);
    expect(FieldProfile.fromJson({'priority': 'an_toan'}).balance, 0.5);
    expect(FieldProfile.fromJson({'balance': 0.75}).priority, 'an_toan');
    expect(const FieldProfile().copyWith(priority: 'loi_nhieu').balance, 0);
  });
}
