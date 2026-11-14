// Action rule table (pipeline/config/action_hash_table.json) running in the app's rule engine.
import 'dart:convert';
import 'dart:io';

import 'package:app/data/models.dart';
import 'package:app/domain/rules.dart';
import 'package:app/knowledge/action_rules.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _table = _json('assets/knowledge/action_rules.json');
final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'), actionTable: _table);
final _tableTasks = {for (final t in _catalog.tasks.where((t) => t.rules != null)) t.id: t};

/// Sample indices file, with a few edits per case.
DailyIndices _data({Map<String, Object?> set = const {}, String? stage, int? day, List<Map<String, Object?>>? risks}) {
  final j = _json('assets/sample/daily-indices.example.json');
  final ind = j['indices'] as Map;
  // The sample file has forecast salinity; the real app has no salinity source yet (waiting on SIWRR), so drop it by default.
  ind.remove('salinity_forecast_max');
  set.forEach((k, v) => ind[k] = {'value': v, 'unit': '', 'confidence': {'level': 'cao', 'reason': ''}});
  final season = j['season'] as Map;
  if (stage != null) season['stage'] = stage;
  if (day != null) season['day_in_season'] = day;
  if (risks != null) j['disease_risk'] = risks;
  return DailyIndices.fromJson(j);
}

RuleNode _n(Object j) => RuleNode.fromJson(j)!;

void main() {
  test('bản trong app trùng bảng luật trong pipeline/config', () {
    expect(File('assets/knowledge/action_rules.json').readAsStringSync(),
        File('../pipeline/config/action_hash_table.json').readAsStringSync());
  });

  test('chỉ lấy luật chưa có chỗ khác lo; mã không trùng việc trong kho', () {
    final rules = (_table['rules_table'] as Map).values.cast<Map>();
    expect(_tableTasks, isNotEmpty);
    for (final r in rules) {
      final handled = r['catalog_task_id'] != null || r['disease_id'] != null || !{'lua', 'dau_xanh', 'bap'}.contains(r['crop']);
      expect(_tableTasks.containsKey(r['rule_id']), !handled, reason: '${r['rule_id']}');
    }
    final kho = _catalog.tasks.where((t) => t.rules == null).map((t) => t.id).toSet();
    expect(_tableTasks.keys.toSet().intersection(kho), isEmpty);
    for (final t in _tableTasks.values) {
      expect(t.title, isNotEmpty);
      expect(t.reason, isNotEmpty);
      expect(t.options.where((o) => !o.isSkip), isNotEmpty, reason: t.id);
      expect(t.stages, isNot(contains('truoc_vu')));
      for (final o in t.options) {
        expect(o.shortLabel.length, lessThanOrEqualTo(26), reason: o.label);
      }
    }
  });

  group('xét điều kiện', () {
    final d = _data(set: {'rain_10d': 30, 'field_water': true}, stage: 'de_nhanh', day: 20);

    test('AND, OR; thiếu số thì chưa biết', () {
      expect(evaluateRule(_n({'index': 'rain_10d', 'op': '>=', 'value': 20}), d).value, isTrue);
      expect(evaluateRule(_n({'logic': 'AND', 'clauses': [{'index': 'rain_10d', 'op': '>=', 'value': 20}, {'index': 'khong_co', 'op': '>', 'value': 1}]}), d).value, isNull);
      expect(evaluateRule(_n({'logic': 'OR', 'clauses': [{'index': 'rain_10d', 'op': '>=', 'value': 20}, {'index': 'khong_co', 'op': '>', 'value': 1}]}), d).value, isTrue);
      expect(evaluateRule(_n({'logic': 'AND', 'clauses': [{'index': 'rain_10d', 'op': '<', 'value': 20}, {'index': 'khong_co', 'op': '>', 'value': 1}]}), d).value, isFalse);
      expect(evaluateRule(_n({'index': 'stage', 'op': 'in', 'value': ['de_nhanh', 'lam_dong']}), d).value, isTrue);
    });

    test('giai đoạn trước vụ, sau gặt là ruộng đang nghỉ', () {
      final nghi = DailyIndices.fromJson({..._json('assets/sample/daily-indices.example.json'), 'season': {'crop': 'lua'}});
      expect(evaluateRule(_n({'index': 'stage', 'op': '==', 'value': 'truoc_vu'}), nghi).value, isTrue);
      expect(evaluateRule(_n({'index': 'stage', 'op': '==', 'value': 'sau_gat'}), nghi).value, isTrue);
    });

    test('mặn chưa có số: chỉ điều kiện "mặn dưới ngưỡng" lúc bật việc mới coi là đạt', () {
      final duoi = _n({'index': 'salinity_forecast_max', 'op': '<', 'value': 1.0});
      final tren = _n({'index': 'salinity_forecast_max', 'op': '>=', 'value': 1.0});
      expect(evaluateRule(duoi, d, assumeSafe: true).value, isTrue);
      expect(evaluateRule(duoi, d, assumeSafe: true).assumed, {'salinity_forecast_max'});
      expect(evaluateRule(tren, d, assumeSafe: true).value, isNull);
      expect(evaluateRule(duoi, d).value, isNull); // block, escalate: never guessed
    });

    test('luật nhiều nhánh: bật theo nhánh đúng, mức của nhánh (cao nhất nếu nhiều nhánh đúng)', () {
      final n = _n({'logic': 'BRANCHES', 'branches': [
        {'name': 'a', 'level': 'chuan_bi', 'clauses': [{'index': 'rain_10d', 'op': '>=', 'value': 20}]},
        {'name': 'b', 'level': 'khan', 'clauses': [{'index': 'rain_10d', 'op': '>=', 'value': 25}]},
        {'name': 'c', 'level': 'khan', 'clauses': [{'index': 'khong_co', 'op': '>', 'value': 1}]},
      ]});
      final r = evaluateRule(n, d);
      expect((r.value, r.level), (true, 'khan'));
      expect(evaluateRule(n, _data(set: {'rain_10d': 21})).level, 'chuan_bi');
      expect(evaluateRule(n, _data(set: {'rain_10d': 5})).value, isNull); // branch c unknown
      expect(_tableTasks.containsKey('quan_ly_nuoc_nay_mam'), isTrue);
    });

    test('mức nguy cơ bệnh, số ngày thuận lợi, bản tin đọc từ khối nguy cơ bệnh', () {
      final b = _data(risks: [
        {'disease': 'dao_on', 'level': 'chuan_bi', 'days_in_condition': 4, 'bulletin': {'issued': '2026-09-28'}, 'confidence': {'level': 'vua', 'reason': ''}},
      ]);
      expect(resolveRuleIndex('disease_risk.dao_on', b), 'chuan_bi');
      expect(resolveRuleIndex('days_in_condition.dao_on', b), 4);
      expect(resolveRuleIndex('bulletin_active.dao_on', b), isTrue);
      expect(resolveRuleIndex('disease_risk.bac_la', b), 'thap');
      expect(resolveRuleIndex('days_to_expected_harvest', b), 60);
    });
  });

  group('việc sinh từ bảng', () {
    Map<String, dynamic> fake({Object? block, Object? skip, Object? esc}) => {
          'rules_table': {
            'thu': {
              'rule_id': 'thu', 'crop': 'lua', 'stages': ['de_nhanh'], 'base_level': 'chuan_bi',
              'when': {'logic': 'AND', 'clauses': [
                {'index': 'rain_10d', 'op': '>=', 'value': 20},
                {'index': 'salinity_forecast_max', 'op': '<', 'value': 1.0},
              ]},
              'escalate_when': esc,
              'block_when': block,
              'skip_when': skip == null ? [] : [skip],
              'options': [
                {'id': 'lam', 'label': 'Làm ngay hôm nay, trước khi mưa lớn'},
                {'id': 'khi_ngap', 'label': 'Chỉ khi ruộng ngập', 'show_when': {'index': 'field_water', 'op': '==', 'value': false}},
                {'id': 'khong', 'label': 'Không làm', 'skip': true},
              ],
              'farmer_title': 'Việc thử', 'farmer_reason': 'Lý do thử.',
            },
          },
        };
    final d = _data(set: {'rain_10d': 30, 'field_water': true, 'rh2m': 90}, stage: 'de_nhanh', day: 20);
    KnowledgeCatalog with_(Map<String, dynamic> table) =>
        KnowledgeCatalog.fromJson({..._json('assets/knowledge/catalog.json'), 'tasks': const []}, actionTable: table);

    test('bật khi điều kiện đúng; chưa xét mặn thì tin cậy thấp và ghi rõ; phương án có điều kiện hiện thì lọc', () {
      final s = evaluateTasks(with_(fake()), d).single;
      expect(s.template.title, 'Việc thử');
      expect(s.confidence.level, ConfidenceLevel.thap);
      expect(s.confidence.reason, contains('chưa xét độ mặn'));
      expect(s.template.options.map((o) => o.id), ['lam', 'khong']);
      expect(s.template.options.first.shortLabel, 'Làm ngay hôm nay');
    });

    test('chặn, bỏ qua thì không bật; nâng mức thì lên khẩn', () {
      expect(evaluateTasks(with_(fake(block: {'index': 'field_water', 'op': '==', 'value': true})), d), isEmpty);
      expect(evaluateTasks(with_(fake(skip: {'index': 'field_water', 'op': '==', 'value': true})), d), isEmpty);
      // Block on a missing index: does not block.
      expect(evaluateTasks(with_(fake(block: {'index': 'salinity_forecast_max', 'op': '>=', 'value': 1.0})), d), hasLength(1));
      final up = evaluateTasks(with_(fake(esc: {'level': 'khan', 'logic': 'AND', 'clauses': [{'index': 'rh2m', 'op': '>=', 'value': 85}]})), d);
      expect(up.single.template.level, RiskLevel.khan);
      // Wrong stage: does not fire.
      expect(evaluateTasks(with_(fake()), _data(set: {'rain_10d': 30}, stage: 'chin', day: 80)), isEmpty);
    });
  });

  test('năm demo Trà Cú: các việc của bảng bật lên, lời không có chữ cấm, không lộ mã chỉ số', () {
    final files = Directory('assets/demo/fields/thua-mau').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
      ..sort((a, b) => a.path.compareTo(b.path));
    final days = <String, int>{};
    for (final f in files) {
      final data = DailyIndices.fromJson(jsonDecode(f.readAsStringSync()) as Map<String, dynamic>);
      for (final s in evaluateTasks(_catalog, data)) {
        if (s.template.rules == null) continue;
        days[s.template.id] = (days[s.template.id] ?? 0) + 1;
        for (final text in [s.template.title, s.reason, if (s.template.action != null) s.template.action!]) {
          for (final term in _catalog.bannedTerms) {
            expect(RegExp('\\b${RegExp.escape(term)}\\b').hasMatch(text), isFalse, reason: '${s.template.id}: $term');
          }
        }
      }
    }
    // Print so test readers can see how far the table runs.
    // ignore: avoid_print
    print('Việc từ bảng bật trong năm demo: $days');
    expect(days.length, greaterThanOrEqualTo(5));
  });
}
