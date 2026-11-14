import 'package:intl/intl.dart' as intl;

import '../data/models.dart';
import '../knowledge/action_rules.dart';
import '../knowledge/catalog.dart';

/// Task the app proposes for a day, generated from a task template in the knowledge base.
class TaskSuggestion {
  const TaskSuggestion(this.template, this.reason, this.confidence);

  final TaskTemplate template;

  /// Reason with numbers filled in. Every number here comes from the indices file (hard rule 1).
  final String reason;

  /// Lowest confidence among the indices the conditions use.
  final Confidence confidence;
}

/// Evaluates task templates against the day's indices. A missing index makes its condition false,
/// so tasks do not fire before data is available.
List<TaskSuggestion> evaluateTasks(KnowledgeCatalog catalog, DailyIndices data) {
  final season = data.season;
  final out = <TaskSuggestion>[];
  for (final t in catalog.tasks) {
    if (season != null && t.crop.isNotEmpty && t.crop != season.crop) continue;
    if (!_stageFits(t, season)) continue;
    if (!_daysFit(t, season)) continue;
    if (t.rules case final rules?) {
      if (_fromTable(t, rules, data) case final s?) out.add(s);
      continue;
    }
    if (t.when.isEmpty || !t.when.every((c) => conditionHolds(c, data))) continue;
    final escalated = t.escalateLevel != null && t.escalateWhen.isNotEmpty && t.escalateWhen.every((c) => conditionHolds(c, data));
    final active = escalated ? t.withLevel(t.escalateLevel!) : t;
    final used = escalated ? [...t.when, ...t.escalateWhen] : t.when;
    out.add(TaskSuggestion(
      active,
      fillTemplate(active.reason, data),
      _weakest([for (final c in used) data[c.index]?.confidence ?? Confidence.unknown]),
    ));
  }
  return out;
}

/// Stage matches the template. "nghi": field resting, i.e. no season stage yet.
bool _stageFits(TaskTemplate t, SeasonInfo? season) {
  if (t.stages.isEmpty) return true;
  final stage = season?.stage;
  if (stage == null) return t.stages.contains(TaskTemplate.restStage);
  return t.stages.contains(stage);
}

/// Day in season and days to harvest match the template. Missing numbers produce no task.
bool _daysFit(TaskTemplate t, SeasonInfo? season) {
  final day = season?.dayInSeason;
  if (t.daysInSeason case (final from, final to)) {
    if (day == null || day < from || day > to) return false;
  }
  if (t.daysToHarvest case (final from, final to)) {
    final length = season?.expectedLengthDays;
    if (day == null || length == null) return false;
    final left = length - day;
    if (left < from || left > to) return false;
  }
  return true;
}

bool conditionHolds(Condition c, DailyIndices data) {
  var v = data[c.index]?.value;
  if (v == null && c.index == 'salinity_canal') {
    v = data['salinity_forecast_max']?.value;
  } else if (v == null && c.index == 'salinity_forecast_max') {
    v = data['salinity_canal']?.value;
  }
  if (v == null) {
    if (c.op == '!=' && c.value == true) return true;
    return false;
  }
  if (v is num && c.value is num) {
    final a = v, b = c.value as num;
    return switch (c.op) {
      '>=' => a >= b,
      '>' => a > b,
      '<=' => a <= b,
      '<' => a < b,
      '==' => a == b,
      '!=' => a != b,
      _ => false,
    };
  }
  return switch (c.op) {
    '==' => v == c.value,
    '!=' => v != c.value,
    _ => false,
  };
}

/// Fills {code} with the value and {code.normal} with the normal-year value. Slots without a number become "?",
/// never a made-up number. Boolean values cannot be turned into words here (they would read
/// "true"/"false"), so they also become "?": templates for boolean indices must have the words prewritten.
/// `{code*10}` multiplies by 10 for familiar units (§4.3): greenness 0,61 becomes "6,1 trên 10".
/// `{day_in_season}` takes the day in season from the `season` block (not an index).
String fillTemplate(String template, DailyIndices data) =>
    template.replaceAllMapped(RegExp(r'\{([a-z0-9_]+)(\.normal)?(\*10)?\}'), (m) {
      if (m.group(1) == 'day_in_season' && m.group(2) == null) {
        final d = data.season?.dayInSeason;
        return d == null ? '?' : '$d';
      }
      final key = m.group(1)!;
      final ind = data[key] ??
          (key == 'salinity_canal'
              ? data['salinity_forecast_max']
              : (key == 'salinity_forecast_max' ? data['salinity_canal'] : null));
      final v = m.group(2) != null ? ind?.normal : ind?.value;
      if (v == null || v is bool) return '?';
      return formatValue(m.group(3) != null && v is num ? (v * 10).toDouble() : v);
    });

/// Strips hard-term markup `[[code|text]]`, keeping the text: for notifications and the widget, which cannot underline.
String plainTerms(String s) => s.replaceAllMapped(RegExp(r'\[\[[a-z0-9_]+\|([^\]]*)\]\]'), (m) => m.group(1)!);

/// Active app locale code ('vi' or 'en') for domain formatting.
String currentAppLocale = 'vi';

/// Locale-aware number style:
/// In Vietnamese: decimal comma, no trailing zeros (0.6 becomes "0,6", not "0,60").
/// In English: decimal dot, thousands comma (0.6 becomes "0.6", 5500 becomes "5,500").
String formatValue(Object v, [String? localeCode]) {
  final loc = localeCode ?? currentAppLocale;
  if (v is int) {
    if (loc == 'en' && v.abs() >= 1000) {
      return intl.NumberFormat('#,##0', 'en_US').format(v);
    }
    return '$v';
  }
  if (v is double) {
    if (v == v.roundToDouble()) {
      final i = v.round();
      if (loc == 'en' && i.abs() >= 1000) {
        return intl.NumberFormat('#,##0', 'en_US').format(i);
      }
      return '$i';
    }
    final s = v.toStringAsFixed(v.abs() < 1 ? 2 : 1).replaceFirst(RegExp(r'0+$'), '');
    if (loc == 'en') return s;
    return s.replaceAll('.', ',');
  }
  return '$v';
}

/// Action-table task: fires when the trigger condition is true (missing numbers do not fire); does not fire when a block
/// or skip condition is true; escalates when the escalate condition is true. Missing numbers in block, skip or escalate count as false.
/// With no salinity value yet, "salinity below threshold" counts as met, with low confidence and a note that salinity was not checked.
TaskSuggestion? _fromTable(TaskTemplate t, RuleSet r, DailyIndices data) {
  final fire = evaluateRule(r.when, data, assumeSafe: true);
  if (fire.value != true) return null;
  if (r.block != null && evaluateRule(r.block!, data).value == true) return null;
  if (r.skip.any((n) => evaluateRule(n, data).value == true)) return null;
  // Multi-branch rule: level from the matching branch.
  var active = fire.level == null ? t : t.withLevel(riskLevelFromCode(fire.level));
  final used = [...r.when.indices];
  if (r.escalate != null && r.escalateLevel != null && evaluateRule(r.escalate!, data).value == true) {
    active = t.withLevel(r.escalateLevel!);
    used.addAll(r.escalate!.indices);
  }
  if (r.optionShowWhen.isNotEmpty) {
    active = active.withOptions([
      for (final o in active.options)
        if (r.optionShowWhen[o.id] == null || evaluateRule(r.optionShowWhen[o.id]!, data).value == true) o,
    ]);
  }
  var confidence = _weakest([for (final i in used) if (data[i] != null) data[i]!.confidence]);
  if (fire.assumed.isNotEmpty) {
    confidence = const Confidence(ConfidenceLevel.thap, 'chưa xét độ mặn: app chưa có dự báo mặn của vùng');
  }
  return TaskSuggestion(active, fillTemplate(active.reason, data), confidence);
}

Confidence _weakest(List<Confidence> list) {
  const order = [ConfidenceLevel.unknown, ConfidenceLevel.thap, ConfidenceLevel.vua, ConfidenceLevel.cao];
  if (list.isEmpty) return Confidence.unknown;
  return list.reduce((a, b) => order.indexOf(a.level) <= order.indexOf(b.level) ? a : b);
}
