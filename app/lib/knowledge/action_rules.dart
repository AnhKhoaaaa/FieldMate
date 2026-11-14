import '../data/models.dart';
import 'catalog.dart';

/// Action rule table (`pipeline/config/action_hash_table.json`, copied verbatim to
/// `assets/knowledge/action_rules.json`; a test fails when the two differ). The app reads it directly to generate tasks,
/// sharing the engine with the catalog tasks (`domain/rules.dart`), so the app, notifications, widget and demo
/// all follow the table (hard rule 6).
///
/// Skips rules handled elsewhere: rules with `catalog_task_id` (task already in the app's task catalog, a disease code,
/// or a `transitions` entry), disease rules (`disease_id`; disease risk is computed by the pipeline), confidence overlay
/// rules (`crop` is `*`), and rotation rules (`crop` is `transition`).

/// A condition node of the table: leaf `{index, op, value}`, group `{logic: AND|OR, clauses: [...]}`, or multi-branch
/// `{logic: BRANCHES, branches: [{name, clauses, level}]}` (each branch is an AND group with its own level).
class RuleNode {
  const RuleNode.leaf(String this.index, String this.op, this.value)
      : logic = null,
        children = const [],
        level = null;
  const RuleNode.group(String this.logic, this.children, {this.level})
      : index = null,
        op = null,
        value = null;

  final String? index;
  final String? op;
  final Object? value;
  final String? logic;
  final List<RuleNode> children;

  /// Branch level (only on branches of a BRANCHES node).
  final String? level;

  static RuleNode? fromJson(Object? j) {
    if (j is! Map) return null;
    if (j['index'] != null) return RuleNode.leaf(j['index'].toString(), (j['op'] ?? '==').toString(), j['value']);
    final logic = (j['logic'] ?? 'AND').toString().toUpperCase();
    if (logic == 'BRANCHES') {
      final branches = [
        for (final b in (j['branches'] as List? ?? const []))
          if (b is Map)
            if (RuleNode.fromJson({'logic': 'AND', 'clauses': b['clauses']}) case final n?)
              RuleNode.group('AND', n.children, level: b['level']?.toString()),
      ];
      return branches.isEmpty ? null : RuleNode.group('BRANCHES', branches);
    }
    final kids = [for (final c in (j['clauses'] as List? ?? const [])) if (RuleNode.fromJson(c) case final n?) n];
    if (kids.isEmpty) return null;
    return RuleNode.group(logic, kids);
  }

  /// Every index code used by the leaves.
  Iterable<String> get indices sync* {
    if (index != null) yield index!;
    for (final c in children) {
      yield* c.indices;
    }
  }
}

/// The rule part of a task, taken from the table.
class RuleSet {
  const RuleSet({required this.when, this.escalate, this.escalateLevel, this.block, this.skip = const [], this.optionShowWhen = const {}});

  final RuleNode when;
  final RuleNode? escalate;
  final RiskLevel? escalateLevel;
  final RuleNode? block;
  final List<RuleNode> skip;

  /// Options shown only when their condition holds (`options[].show_when`).
  final Map<String, RuleNode> optionShowWhen;
}

/// Indices with no source in the app yet (SIWRR salinity forecast, §2.1): in trigger conditions, "salinity below threshold"
/// leaves count as met, noted as "salinity not checked" with lower confidence (like the rotation table). "Salinity at or
/// above threshold" leaves never count as met without a value: no trigger, no block, no escalation.
const pendingSalinityIndices = {'salinity_forecast_max', 'canal_salinity_now', 'salinity_canal', 'soil_salinity'};

/// Table stage → app stage: pre-season and post-harvest both mean the field is resting.
const _stageAlias = {'truoc_vu': TaskTemplate.restStage, 'sau_gat': TaskTemplate.restStage};

String _stage(Object? s) => _stageAlias[s] ?? '$s';

/// Result of evaluating a node: true, false, or unknown (null: missing number). [assumed]: salinity assumed met.
class RuleEval {
  const RuleEval(this.value, this.assumed, {this.level});

  final bool? value;
  final Set<String> assumed;

  /// BRANCHES node: highest level among matching branches.
  final String? level;
}

const _levelRank = {'thap': 0, 'theo_doi': 1, 'chuan_bi': 2, 'khan': 3};

/// Value of an index code in the table, read from the indices file. Besides `indices`, the table also uses:
/// `stage`, `crop`, `day_in_season`, `days_to_expected_harvest`, `season_name` (the `season` block),
/// `disease_risk.<disease>` (risk level), `days_in_condition.<disease>`, `bulletin_active.<disease>` (the `disease_risk` block).
/// Null when absent (unknown); never guessed.
Object? resolveRuleIndex(String index, DailyIndices data) {
  final s = data.season;
  switch (index) {
    case 'stage':
      return s?.stage ?? TaskTemplate.restStage;
    case 'crop':
      return s?.crop;
    case 'day_in_season':
      return s?.dayInSeason;
    case 'days_to_expected_harvest':
      final day = s?.dayInSeason, len = s?.expectedLengthDays;
      return day == null || len == null ? null : len - day;
    case 'season_name':
      return s?.seasonName;
  }
  final dot = index.indexOf('.');
  if (dot > 0) {
    final kind = index.substring(0, dot), disease = index.substring(dot + 1);
    // File has a disease risk block that does not list this disease: that disease is low. No block at all: unknown.
    if (data.diseaseRisk.isEmpty) return null;
    final r = data.diseaseRisk.where((x) => x.disease == disease).firstOrNull;
    return switch (kind) {
      'disease_risk' => switch (r?.level) {
          RiskLevel.khan => 'khan',
          RiskLevel.chuanBi => 'chuan_bi',
          RiskLevel.theoDoi => 'theo_doi',
          _ => 'thap',
        },
      'days_in_condition' => r?.daysInCondition ?? 0,
      'bulletin_active' => r?.bulletinIssued != null,
      _ => null,
    };
  }
  if (index == 'canal_salinity_now') {
    return data['salinity_canal']?.value ?? data['canal_salinity_now']?.value;
  }
  return data[index]?.value;
}

RuleEval evaluateRule(RuleNode n, DailyIndices data, {bool assumeSafe = false}) {
  if (n.index != null) {
    var v = resolveRuleIndex(n.index!, data);
    var target = n.value;
    if (n.index == 'stage') target = target is List ? [for (final x in target) _stage(x)] : _stage(target);
    if (v == null) {
      if (assumeSafe && pendingSalinityIndices.contains(n.index) && (n.op == '<' || n.op == '<=')) {
        return RuleEval(true, {n.index!});
      }
      return const RuleEval(null, {});
    }
    return RuleEval(_compare(v, n.op!, target), const {});
  }
  final results = [for (final c in n.children) evaluateRule(c, data, assumeSafe: assumeSafe)];
  final assumed = {for (final r in results) ...r.assumed};
  final vals = results.map((r) => r.value);
  if (n.logic == 'BRANCHES') {
    String? best;
    final hit = <String>{};
    for (var i = 0; i < results.length; i++) {
      if (results[i].value != true) continue;
      hit.addAll(results[i].assumed);
      final l = n.children[i].level;
      if (l != null && (best == null || (_levelRank[l] ?? 0) > (_levelRank[best] ?? 0))) best = l;
    }
    if (hit.isNotEmpty || results.any((r) => r.value == true)) return RuleEval(true, hit, level: best);
    return RuleEval(vals.contains(null) ? null : false, const {});
  }
  if (n.logic == 'OR') {
    if (vals.contains(true)) return RuleEval(true, assumed);
    return RuleEval(vals.contains(null) ? null : false, const {});
  }
  if (vals.contains(false)) return const RuleEval(false, {});
  return RuleEval(vals.contains(null) ? null : true, assumed);
}

bool? _compare(Object v, String op, Object? target) {
  if (op == 'in') return target is List ? target.contains(v) : null;
  if (v is num && target is num) {
    return switch (op) {
      '>=' => v >= target,
      '>' => v > target,
      '<=' => v <= target,
      '<' => v < target,
      '==' => v == target,
      '!=' => v != target,
      _ => null,
    };
  }
  return switch (op) {
    '==' => v == target,
    '!=' => v != target,
    _ => null,
  };
}

/// Task icon (N2) by rule code: the table has no icon field yet.
String _iconFor(String id) {
  bool has(List<String> words) => words.any(id.contains);
  if (has(['bon_'])) return 'bon_phan';
  if (has(['nuoc', 'awd', 'giu_am'])) return 'nuoc';
  if (has(['gat', 'rom'])) return 'gat';
  if (has(['gieo', 'sa', 'giong', 'mat_do'])) return 'gieo';
  if (has(['phen', 'dat'])) return 'lam_dat';
  return 'tham_dong';
}

/// Short label for widget buttons: the start of the label up to the first comma or bracket, at most 26 characters.
String shortOptionLabel(String label) {
  var s = label.split(RegExp(r'[,(;:]| – | - ')).first.trim();
  if (s.length <= 26) return s;
  final words = s.split(' ');
  var out = '';
  for (final w in words) {
    if ((out.isEmpty ? w.length : out.length + 1 + w.length) > 25) break;
    out = out.isEmpty ? w : '$out $w';
  }
  return '$out…';
}

/// Tasks generated from the table (skipping rules handled elsewhere, see top of file). [crops]: crop codes in the catalog.
List<TaskTemplate> tasksFromActionTable(Map<String, dynamic> table, {required Set<String> crops}) {
  final out = <TaskTemplate>[];
  for (final e in (table['rules_table'] as Map? ?? const {}).entries) {
    final r = e.value;
    if (r is! Map) continue;
    final crop = (r['crop'] ?? '').toString();
    if (r['catalog_task_id'] != null || r['disease_id'] != null || !crops.contains(crop)) continue;
    final when = RuleNode.fromJson(r['when']);
    if (when == null) continue;
    final esc = r['escalate_when'] is Map ? r['escalate_when'] as Map : null;
    final showWhen = <String, RuleNode>{};
    final options = <TaskOption>[];
    for (final o in (r['options'] as List? ?? const [])) {
      if (o is! Map || o['id'] == null) continue;
      final label = (o['label'] ?? o['id']).toString();
      options.add(TaskOption(o['id'].toString(), label, isSkip: o['skip'] == true, short: shortOptionLabel(label)));
      if (RuleNode.fromJson(o['show_when']) case final n?) showWhen[o['id'].toString()] = n;
    }
    final id = (r['rule_id'] ?? e.key).toString();
    out.add(TaskTemplate(
      id: id,
      crop: crop,
      stages: {for (final s in (r['stages'] as List? ?? const [])) if (s != '*') _stage(s)}.toList(),
      level: riskLevelFromCode(r['base_level']),
      title: (r['farmer_title'] ?? id).toString(),
      when: const [],
      reason: (r['farmer_reason'] ?? '').toString(),
      options: options,
      icon: _iconFor(id),
      action: r['farmer_action']?.toString(),
      fieldCheck: r['field_check']?.toString(),
      source: r['_source']?.toString(),
      rules: RuleSet(
        when: when,
        escalate: RuleNode.fromJson(esc),
        escalateLevel: esc?['level'] != null ? riskLevelFromCode(esc!['level']) : null,
        block: RuleNode.fromJson(r['block_when']),
        skip: [
          for (final s in (r['skip_when'] is List ? r['skip_when'] as List : [r['skip_when']]))
            if (RuleNode.fromJson(s) case final n?) n,
        ],
        optionShowWhen: showWhen,
      ),
    ));
  }
  return out;
}
