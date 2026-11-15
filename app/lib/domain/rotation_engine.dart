import 'dart:math' as math;

import '../ai/plan_options.dart';
import '../data/models.dart';
import '../knowledge/catalog.dart';
import '../knowledge/rotation_scoring.dart';
import 'decision.dart';
import 'rules.dart';

// Builds the 3 plans by code (team decision 14/11/2026: no LLM). Two tiers, as in the agronomy lane's rotation table
// (knowledge/luan-canh/bang-luan-canh.json): the transition table locks the branches that cannot work (decision.dart),
// then a multi-criteria score (MCDA) on 4 axes ranks the open ones with the farmer's 4 sliders. The wording comes from
// the knowledge base and every number from the indices file or a sourced knowledge-base value (hard rule 1).

/// One strategy the engine can propose: a written strategy of the catalog, or the crop of an open branch without one.
class _Candidate {
  _Candidate({required this.id, required this.crop, required this.branch, required this.profile, this.variant});

  final String id;
  final CropInfo crop;
  final BranchCheck branch;
  final StrategyProfile profile;
  final FallbackVariant? variant;
  late final PlanCalendar calendar;
  late RotationScore score;

  /// The measured canal salinity has reached what this crop tolerates.
  bool salinityReached = false;

  /// The crop misses its planting window this season: sowing would wait longer than the knowledge base allows.
  bool late = false;

  bool get isCurrent => variant?.isCurrent ?? false;

  /// A variety of the current crop with no numbers of its own (e.g. early-sown rice): it scores exactly like plan A,
  /// so it is ranked but not offered as B or C.
  bool sameNumbersAsCurrent = false;
  bool get locked => branch.status == BranchStatus.locked;
}

/// Slider levels for the field: the farmer's own [levels], or, when null, "Tự chỉnh theo ruộng": the default levels
/// moved by every auto rule that holds on the day's indices, each with its reason filled with the day's numbers.
PriorityWeights priorityFor(KnowledgeCatalog catalog, DailyIndices data, {Map<ScoreAxisId, int>? levels}) {
  final s = catalog.rotationScoring ?? const RotationScoring();
  int clamp(int v) => v.clamp(0, s.maxLevel);
  if (levels != null) {
    return PriorityWeights(
      levels: {for (final a in ScoreAxisId.values) a: clamp(levels[a] ?? s.defaultLevels[a] ?? 0)},
      maxLevel: s.maxLevel,
    );
  }
  final out = {for (final a in ScoreAxisId.values) a: s.defaultLevels[a] ?? 0};
  final reasons = <String>[];
  for (final r in s.autoRules) {
    if (!conditionHolds(r.when, data)) continue;
    out[r.axis] = clamp(out[r.axis]! + r.delta);
    final text = fillTemplate(r.reason, data);
    if (!text.contains('?')) reasons.add(text);
  }
  return PriorityWeights(levels: out, maxLevel: s.maxLevel, auto: true, reasons: reasons);
}

/// The 3 plans for a field growing [currentCrop] whose season ends on [harvestOn]: plan A is the current practice,
/// B and C the two best-scored open branches for the sliders [priority] ("Tự chỉnh theo ruộng" when null).
/// [preview] marks plans computed before the decision milestone opens. Returns null when the knowledge base has no
/// current-practice strategy for the crop.
PlanOptions? composeRotationPlan({
  required KnowledgeCatalog catalog,
  required DailyIndices data,
  required String currentCrop,
  required DateTime today,
  required DateTime harvestOn,
  PriorityWeights? priority,
  bool preview = false,
}) {
  final spec = catalog.fallbackPlan;
  final scoring = catalog.rotationScoring ?? const RotationScoring();
  final weights = priority ?? priorityFor(catalog, data);
  final branches = {for (final b in checkBranches(catalog, data, currentCrop)) b.transition.to: b};
  final variants = spec?.variants[currentCrop] ?? const <FallbackVariant>[];

  final candidates = <_Candidate>[];
  for (final v in variants) {
    final crop = catalog.crops[v.crop], branch = branches[v.crop];
    if (crop == null || branch == null) continue;
    candidates.add(_Candidate(
        id: v.id,
        crop: crop,
        branch: branch,
        variant: v,
        profile: (v.profile ?? const StrategyProfile()).orElse(crop.profile)));
  }
  // Branches with no written strategy still compete, with the generic wording.
  for (final b in branches.values) {
    final crop = catalog.crops[b.transition.to];
    if (crop == null || crop.id == currentCrop || candidates.any((c) => c.crop.id == crop.id)) continue;
    candidates.add(_Candidate(id: crop.id, crop: crop, branch: b, profile: crop.profile ?? const StrategyProfile()));
  }

  final current = candidates.where((c) => c.isCurrent && c.crop.id == currentCrop).firstOrNull;
  if (current == null) return null;
  final pool = [
    current,
    for (final c in candidates)
      if (!c.isCurrent && !c.locked) c,
  ].where((c) => _setCalendar(c, harvestOn: harvestOn, today: today, maxWaitDays: scoring.maxWaitDays)).toList();
  if (!pool.contains(current) || pool.length < 3) return null;

  _score(pool, data, scoring, weights, currentCrop);
  for (final c in pool) {
    c.sameNumbersAsCurrent = !c.isCurrent && c.crop.id == currentCrop && c.variant?.profile == null;
  }
  // Highest score first; ties keep the knowledge-base order.
  final order = {for (final (i, c) in pool.indexed) c: i};
  final ranked = [...pool]..sort((a, b) => _compare(a, b) ?? order[a]!.compareTo(order[b]!));
  // B and C: the two best other strategies that can be sown this season and have every number; when fewer than two
  // exist, the next ones in the ranking fill in.
  bool fits(_Candidate c) => !c.late && c.score.missingAxes.isEmpty && !c.sameNumbersAsCurrent;
  final others = ranked.where((c) => c != current).toList();
  final picks = [...others.where(fits), ...others.where((c) => !fits(c))].take(2);
  final chosen = [current, ...picks];
  final keys = {for (final (i, c) in chosen.indexed) c: ['A', 'B', 'C'][i]};
  String title(_Candidate c) => c.variant?.title ?? (scoring.genericTitle ?? '{crop}').replaceAll('{crop}', c.crop.name);
  String? titleEn(_Candidate c) =>
      c.variant?.titleEn ?? scoring.genericTitleEn?.replaceAll('{crop}', catalog.cropName(c.crop.id, 'en'));
  final window = current.crop.sowWindows.where((w) => w.contains(current.calendar.sow)).firstOrNull;
  return PlanOptions(
    fieldId: data.fieldId,
    decisionDate: today,
    fromCrop: currentCrop,
    nextSeasonName: window == null ? null : 'Vụ ${window.name}',
    isSimulationPreview: preview,
    priority: weights,
    ranking: [
      for (final c in ranked)
        RankedStrategy(
          strategyId: c.id,
          crop: c.crop.id,
          title: title(c),
          titleEn: titleEn(c),
          total: c.score.total,
          planKey: keys[c],
          waitUntil: c.late ? c.calendar.sow : null,
          missingAxes: c.score.missingAxes,
          sameNumbersAsCurrent: c.sameNumbersAsCurrent,
        ),
      for (final c in candidates)
        if (c.locked)
          RankedStrategy(strategyId: c.id, crop: c.crop.id, title: title(c), titleEn: titleEn(c), lockReasons: c.branch.lockReasons),
    ],
    options: [
      for (final c in chosen) _option(c, keys[c]!, catalog, data, scoring),
    ],
  );
}

/// Ranking order: strategies that can be sown this season first, then those with a number on every axis (a total
/// over fewer axes is not comparable), then the highest score. Null when equal on all three.
int? _compare(_Candidate a, _Candidate b) {
  if (a.late != b.late) return a.late ? 1 : -1;
  final fa = a.score.missingAxes.isEmpty, fb = b.score.missingAxes.isEmpty;
  if (fa != fb) return fa ? -1 : 1;
  final x = a.score.total, y = b.score.total;
  if (x != null && y != null && x != y) return y.compareTo(x);
  if ((x == null) != (y == null)) return x == null ? 1 : -1;
  return null;
}

/// Calendar of [c]: land preparation right after this season's harvest, sowing after the minimum fallow and inside the
/// crop's planting window (moved to the next window start when needed, then marked late when that is more than
/// [maxWaitDays] away). False when the season length is unknown.
bool _setCalendar(_Candidate c, {required DateTime harvestOn, required DateTime today, required int maxWaitDays}) {
  final length = (c.variant?.lengthDays ?? 0) > 0
      ? c.variant!.lengthDays
      : (c.crop.minLengthDays != null && c.crop.maxLengthDays != null)
          ? ((c.crop.minLengthDays! + c.crop.maxLengthDays!) / 2).round()
          : null;
  if (length == null) return false;
  final fallow = math.max(c.variant?.fallowDays ?? 0, c.branch.transition.minFallowDays);
  final afterHarvest = _addDays(harvestOn, fallow);
  final earliest = afterHarvest.isAfter(today) ? afterHarvest : _addDays(today, 1);
  // Resting the land starts right after the harvest: its "window" in the table is when resting helps, not a sowing date.
  final sow = c.crop.isFallow ? earliest : _nextInWindow(c.crop, earliest);
  if (sow == null) return false;
  c.late = _days(earliest, sow) > maxWaitDays;
  c.calendar = PlanCalendar(
    landPrep: _addDays(harvestOn, 1),
    sow: sow,
    harvest: _addDays(sow, length),
    fallowDays: _days(harvestOn, sow),
  );
  return true;
}

/// First day from [from] that falls in one of the crop's planting windows (any day when the crop has none).
DateTime? _nextInWindow(CropInfo crop, DateTime from) {
  if (crop.sowWindows.isEmpty) return from;
  for (var i = 0; i <= 366; i++) {
    final d = _addDays(from, i);
    if (crop.sowWindows.any((w) => w.contains(d))) return d;
  }
  return null;
}

/// Mean of the parts that have a value, each with its weight; null when none has one.
double? _mix(List<(double?, double)> parts) {
  final known = parts.where((p) => p.$1 != null && p.$2 > 0);
  final w = known.fold<double>(0, (t, p) => t + p.$2);
  return w == 0 ? null : known.fold<double>(0, (t, p) => t + p.$1! * p.$2) / w;
}

/// Scores every candidate on the 4 axes, then the weighted total for the sliders over the axes that have data.
void _score(List<_Candidate> pool, DailyIndices data, RotationScoring s, PriorityWeights priority, String currentCrop) {
  final weights = s.weightsFor(priority.levels);
  final measured = data[s.salinityIndex]?.number;
  // Without a measurement the crop's tolerance is compared with the level at which the sluice gate closes.
  final salinity = measured ?? s.salinityReference?.value;
  // Switching is advised when the rotation table's "switch when" holds for the current crop (e.g. rice 3 seasons
  // in a row); known only when the index behind the condition has a value.
  final sameCrop = pool.firstWhere((c) => c.isCurrent).branch;
  final hint = sameCrop.transition.rotationHint;
  final rotationKnown = hint != null && data[hint.index]?.value != null;
  final switchAdvised = rotationKnown && conditionHolds(hint, data);

  double? relative(num? v, Iterable<num?> all, {required bool lowerIsBetter}) {
    if (v == null) return null;
    final known = all.whereType<num>();
    final lo = known.reduce(math.min), hi = known.reduce(math.max);
    if (hi == lo) return 50;
    final x = (v - lo) / (hi - lo) * 100;
    return lowerIsBetter ? 100 - x : x.toDouble();
  }

  final water = [for (final c in pool) c.profile.waterM3PerHa?.value];
  final profit = [for (final c in pool) c.profile.profitMillionVndPerHa?.value];
  final cost = [for (final c in pool) c.profile.costMillionVndPerHa?.value];
  for (final c in pool) {
    final p = c.profile;
    final tolerance = p.saltTolerancePpt?.value;
    final n = p.nitrogenKgPerHa?.value;
    final nitrogenRotation = n == null && !rotationKnown
        ? null
        : (50 +
                (n == null ? 0 : (n * s.nitrogenPointsPerKg).clamp(-s.nitrogenMaxPoints, s.nitrogenMaxPoints)) +
                (!switchAdvised ? 0 : (c.crop.id == currentCrop ? -s.rotationPoints : s.rotationPoints)))
            .clamp(0, 100)
            .toDouble();
    final salinityScore = c.crop.isFallow
        ? 100.0
        : salinity == null || tolerance == null || tolerance <= 0
            ? null
            : (100 * (1 - salinity / tolerance)).clamp(0, 100).toDouble();
    final axes = [
      ScoreAxis(
        id: ScoreAxisId.water,
        weight: weights[ScoreAxisId.water] ?? 0,
        score: relative(p.waterM3PerHa?.value, water, lowerIsBetter: true),
        value: p.waterM3PerHa?.value,
        unit: 'm³/ha',
        source: p.waterM3PerHa?.source,
      ),
      ScoreAxis(
        id: ScoreAxisId.salinity,
        weight: weights[ScoreAxisId.salinity] ?? 0,
        score: salinityScore,
        value: tolerance,
        unit: '‰',
        source: _sources([p.saltTolerancePpt?.source, if (measured == null) s.salinityReference?.source]),
      ),
      ScoreAxis(
        id: ScoreAxisId.soil,
        weight: weights[ScoreAxisId.soil] ?? 0,
        score: _mix([(nitrogenRotation, s.soilMix.$1), (p.pestBreakScore?.value.toDouble(), s.soilMix.$2)]),
        value: n,
        unit: 'kg N/ha',
        source: _sources([p.nitrogenKgPerHa?.source, p.pestBreakScore?.source]),
      ),
      ScoreAxis(
        id: ScoreAxisId.profit,
        weight: weights[ScoreAxisId.profit] ?? 0,
        score: _mix([
          (relative(p.profitMillionVndPerHa?.value, profit, lowerIsBetter: false), s.profitMix.$1),
          (relative(p.costMillionVndPerHa?.value, cost, lowerIsBetter: true), s.profitMix.$2),
        ]),
        value: p.profitMillionVndPerHa?.value,
        unit: 'triệu đồng/ha',
        source: _sources([p.profitMillionVndPerHa?.source, p.costMillionVndPerHa?.source]),
      ),
    ];
    final scored = axes.where((a) => !a.missing && a.weight > 0);
    final w = scored.fold<double>(0, (t, a) => t + a.weight);
    double? total = w == 0 ? null : scored.fold<double>(0, (t, a) => t + a.weight * a.score!) / w;
    if (total != null && c.branch.status == BranchStatus.caution) total = math.max(0, total - s.cautionPenalty);
    c.score = RotationScore(total: total, axes: axes);
    c.salinityReached = measured != null && !c.crop.isFallow && tolerance != null && measured >= tolerance;
  }
}

PlanOption _option(_Candidate c, String key, KnowledgeCatalog catalog, DailyIndices data, RotationScoring s) {
  final spec = catalog.fallbackPlan;
  final v = c.variant;
  final t = c.branch.transition;
  final suggested = c.branch.suggested;
  final missing = [
    for (final a in c.score.missingAxes)
      if (s.axisNames[a] case final n?) n
  ];
  return PlanOption(
    key: key,
    strategyId: c.id,
    isCurrentPractice: c.isCurrent,
    crop: c.crop.id,
    title: v?.title ?? (s.genericTitle ?? '{crop}').replaceAll('{crop}', c.crop.name),
    titleEn: v?.titleEn ?? s.genericTitleEn?.replaceAll('{crop}', catalog.cropName(c.crop.id, 'en')),
    calendar: c.calendar,
    evidence: spec == null ? const [] : _evidence(spec, data, v?.evidence ?? const []),
    // Rotation table: when "Switch when" holds, the plan switching to this crop leads with "What you gain";
    // the plan keeping the current crop puts the switch hint into its risks.
    benefits: [if (suggested && !c.isCurrent && t.rotationGain != null) t.rotationGain!, ...?v?.benefits],
    soilBenefit: v?.soilBenefit ?? '',
    risks: [
      ...?v?.risks,
      if (suggested && c.isCurrent && t.rotationHintText != null) t.rotationHintText!,
      if (c.salinityReached && s.salinityRisk != null) s.salinityRisk!,
      ...c.branch.lockReasons,
    ],
    infoGaps: [
      ...?v?.infoGaps,
      if (missing.isNotEmpty && s.missingGap != null) s.missingGap!.replaceAll('{axis}', missing.join(', ')),
    ],
    prep: [...?v?.prep, ...c.branch.prepNotes],
    confidence: Confidence(
      c.branch.lowerConfidence || missing.length > 2 ? ConfidenceLevel.thap : ConfidenceLevel.vua,
      spec?.confidenceReason ?? '',
    ),
    score: c.score,
  );
}

/// 2–3 reason lines in the strategy's order; if short, other template lines whose numbers are all available.
/// A sentence with an unfilled slot is dropped; a number is never made up.
List<EvidenceLine> _evidence(FallbackPlanSpec spec, DailyIndices data, List<String> preferred) {
  final order = [...preferred, ...spec.evidenceLines.keys.where((k) => !preferred.contains(k))];
  final out = <EvidenceLine>[];
  for (final index in order) {
    if (out.length == 3) break;
    final template = spec.evidenceLines[index];
    if (template == null || data[index]?.value == null) continue;
    final text = fillTemplate(template, data);
    if (!text.contains('?')) out.add(EvidenceLine(index, text));
  }
  return out;
}

String? _sources(List<String?> xs) {
  final known = xs.nonNulls.where((x) => x.isNotEmpty);
  return known.isEmpty ? null : known.join(' · ');
}

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

int _days(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
