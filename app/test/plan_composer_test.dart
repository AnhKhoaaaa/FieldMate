import 'dart:convert';
import 'dart:io';

import 'package:app/ai/ai_client.dart';
import 'package:app/ai/fallback_plan.dart';
import 'package:app/ai/plan_composer.dart';
import 'package:app/ai/plan_options.dart';
import 'package:app/ai/plan_validator.dart';
import 'package:app/data/models.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
final _decisionDay = DateTime(2026, 11, 10);

DailyIndices _data({Map<String, Object?> set = const {}, List<String> remove = const [], bool noSeason = false}) {
  final j = _json('assets/sample/daily-indices.example.json');
  final idx = j['indices'] as Map<String, dynamic>;
  set.forEach((k, v) => (idx[k] as Map<String, dynamic>)['value'] = v);
  remove.forEach(idx.remove);
  if (noSeason) j.remove('season');
  return DailyIndices.fromJson(j);
}

final _goodReply = File('../contracts/plan-options.example.json').readAsStringSync();

/// Plan A switches to corn: violates rule 5 (and rule 2).
String _badReply() {
  final j = jsonDecode(_goodReply) as Map<String, dynamic>;
  ((j['options'] as List).first as Map)['crop'] = 'bap';
  return jsonEncode(j);
}

/// Fake AI: returns the given answers in turn, recording the violations sent along.
class _FakeAi implements AiClient {
  _FakeAi(this.replies);

  final List<Object> replies;
  final List<List<Violation>> received = [];
  final List<PlanRequest> requests = [];

  @override
  Future<String> composePlan(PlanRequest request, {List<Violation> fixThese = const []}) async {
    requests.add(request);
    received.add(fixThese);
    final r = replies[received.length - 1];
    if (r is Exception) throw r;
    return r as String;
  }
}

List<Violation> _validate(PlanOptions p, DailyIndices d) =>
    validatePlan(p, catalog: _catalog, data: d, currentCrop: 'lua');

Future<ComposeResult> _compose(AiClient? ai, {DailyIndices? data, PlanOptions? stored}) =>
    PlanComposer(client: ai).compose(
      catalog: _catalog,
      data: data ?? _data(),
      currentCrop: 'lua',
      decisionDate: _decisionDay,
      stored: stored,
    );

void main() {
  group('mẫu câu cố định', () {
    PlanOptions build(DailyIndices d) =>
        buildFallbackPlan(catalog: _catalog, data: d, currentCrop: 'lua', decisionDate: _decisionDay)!;

    test('dựng đủ A, B, C và tự đạt cả 6 luật', () {
      final d = _data();
      final p = build(d);
      expect(p.options.map((o) => o.title), ['Lúa như cũ', 'Trồng đậu xanh rồi quay lại lúa', 'Lúa gieo sớm']);
      expect(p.nextSeasonName, 'Vụ Đông Xuân');
      expect(_validate(p, d), isEmpty);
    });

    test('nhánh có lưu ý thì thêm vào "Cần chuẩn bị" và hạ độ tin cậy', () {
      final dau = build(_data()).options[1];
      expect(dau.prep.last, contains('lên luống cao'));
      expect(dau.confidence.level, ConfidenceLevel.thap);
    });

    test('nhánh bị khóa thì lấy cách khác, vẫn đủ 3 và đạt 6 luật', () {
      // Rotation table: frequently flooded fields (from 0,15) lock both beans and corn.
      final d = _data(set: {'flood_frequency': 0.2});
      final p = build(d);
      expect(p.options.map((o) => o.crop), everyElement('lua'));
      expect(_validate(p, d), isEmpty);
    });

    test('thiếu vài chỉ số thì bỏ câu đó, không để chỗ trống hay tự đặt số', () {
      final d = _data(remove: ['salinity_forecast_max', 'neighbor_flooded_pct']);
      final p = build(d);
      for (final o in p.options) {
        expect(o.evidence.length, inInclusiveRange(2, 3));
        expect(o.evidence.map((e) => e.text).join(), isNot(contains('?')));
      }
      expect(_validate(p, d), isEmpty);
    });

    test('chưa biết ngày gặt vụ này thì không dựng', () {
      expect(buildFallbackPlan(catalog: _catalog, data: _data(noSeason: true), currentCrop: 'lua', decisionDate: _decisionDay), isNull);
    });
  });

  group('vòng soạn lại', () {
    test('AI đạt ngay lần đầu', () async {
      final ai = _FakeAi([_goodReply]);
      final r = await _compose(ai);
      expect(r.source, PlanSource.ai);
      expect(r.aiAttempts, 1);
      expect(ai.received.single, isEmpty);
    });

    test('sai 2 lần, lần 3 đạt; mỗi lần soạn lại được gửi kèm đúng lỗi lần trước', () async {
      final ai = _FakeAi([_badReply(), _badReply(), _goodReply]);
      final r = await _compose(ai);
      expect(r.source, PlanSource.ai);
      expect(r.aiAttempts, 3);
      expect(r.rejected, hasLength(2));
      expect(ai.received[1], r.rejected[0]);
      expect(ai.received[1].map((v) => v.rule), contains(PlanRule.optionAIsCurrent));
    });

    test('sai 3 lần thì dừng (tối đa 2 lần soạn lại) và dùng mẫu câu cố định', () async {
      final ai = _FakeAi([_badReply(), _badReply(), _badReply(), _goodReply]);
      final r = await _compose(ai);
      expect(ai.received, hasLength(3));
      expect(r.source, PlanSource.template);
      expect(_validate(r.plan!, _data()), isEmpty);
    });

    test('trả chữ không phải JSON thì tính là vi phạm cấu trúc', () async {
      final r = await _compose(_FakeAi(['xin lỗi, tôi không biết', _goodReply]));
      expect(r.rejected.single.single.rule, PlanRule.structure);
      expect(r.source, PlanSource.ai);
    });

    test('mất mạng hoặc API lỗi thì dùng dự phòng ngay', () async {
      final r = await _compose(_FakeAi([Exception('mất mạng')]));
      expect(r.source, PlanSource.template);
      expect(r.aiError, isNotNull);
      expect(r.aiAttempts, 1);
    });

    test('chưa có model thì đi thẳng tới dự phòng', () async {
      final r = await _compose(null);
      expect(r.source, PlanSource.template);
      expect(r.aiAttempts, 0);
    });
  });

  group('kết quả lưu sẵn', () {
    final stored = PlanOptions.fromJson(jsonDecode(_goodReply) as Map<String, dynamic>);

    test('AI không dùng được thì ưu tiên kết quả lưu sẵn hợp lệ', () async {
      final r = await _compose(_FakeAi([Exception('API lỗi')]), stored: stored);
      expect(r.source, PlanSource.stored);
    });

    test('kết quả lưu sẵn không còn hợp lệ với số liệu mới thì bỏ, dùng mẫu câu', () async {
      // Surrounding fields 80% flooded: the mung bean branch in the stored result is now locked.
      final r = await _compose(null, data: _data(set: {'neighbor_flooded_pct': 80}), stored: stored);
      expect(r.source, PlanSource.template);
    });
  });

  test('dữ kiện gửi AI có chỉ số đã tính, nhánh và chữ cấm, đổi được sang JSON', () async {
    final ai = _FakeAi([_goodReply]);
    await _compose(ai);
    final j = ai.requests.single.toJson();
    expect(jsonDecode(jsonEncode(j)), isA<Map>());
    expect((j['indices'] as Map)['rain_10d'], containsPair('name', 'Mưa 10 ngày'));
    // Sample: flood frequency 0,1 locks cucumber and bitter melon (rotation table: from 0,1); surrounding fields 55% flooded means upland crops need preparation.
    final branches = {for (final b in j['branches'] as List) (b as Map)['to']: b};
    expect({for (final e in branches.entries) e.key: e.value['status']}, {
      'lua': 'open', 'dau_xanh': 'caution', 'bap': 'caution', 'dua_leo': 'locked', 'kho_qua': 'locked', 'dau_phong': 'caution', 'me': 'caution',
    });
    // Rice 9 seasons in a row: the rotation table suggests switching crops, with "what you gain".
    expect(branches['dau_phong']!['switch_gain'], contains('Tiết kiệm 50–65% nước'));
    expect(branches['dua_leo']!.containsKey('switch_hint'), isFalse);
    expect(j['current_harvest'], '2026-11-30');
    expect(j['banned_terms'], contains('NDVI'));
  });
}
