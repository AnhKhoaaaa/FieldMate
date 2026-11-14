import 'dart:math' as math;

import '../ai/plan_options.dart';
import '../data/models.dart';
import '../knowledge/catalog.dart';
import '../knowledge/rotation_scoring.dart';
import 'decision.dart';
import 'rules.dart';

// Builds the 3 plans by code (team decision 14/11/2026: no LLM). The transition table decides which branches are open
// (decision.dart); a multi-criteria score (MCDA) ranks the open ones for the farmer's profit-versus-soil slider; the wording comes from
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

  bool get isCurrent => variant?.isCurrent ?? false;
}

/// The 3 plans for a field growing [currentCrop] whose season ends on [harvestOn]: plan A is the current practice,
/// B and C the two best-scored open branches for the slider position [balance] (0 = profit, 1 = soil). [preview] marks plans computed before the decision
/// milestone opens. Returns null when the knowledge base has no current-practice strategy for the crop.
PlanOptions? composeRotationPlan({
  required KnowledgeCatalog catalog,
  required DailyIndices data,
  required String currentCrop,
  required DateTime today,
  required DateTime harvestOn,
  double balance = 0.5,
  bool preview = false,
}) {
  final spec = catalog.fallbackPlan;
  final scoring = catalog.rotationScoring ?? const RotationScoring();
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
  // Open branches with no written strategy still compete, with the generic wording.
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
      if (!c.isCurrent && c.branch.status != BranchStatus.locked) c,
  ].where((c) => _setCalendar(c, harvestOn: harvestOn, today: today)).toList();
  if (!pool.contains(current) || pool.length < 3) return null;

  _score(pool, data, scoring, balance, currentCrop);
  final others = pool.where((c) => c != current).toList();
  // Highest score first; without any score (no data yet) keep the knowledge-base order.
  final order = {for (final (i, c) in others.indexed) c: i};
  others.sort((a, b) {
    final x = a.score.total, y = b.score.total;
    if (x != null && y != null && x != y) return y.compareTo(x);
    if ((x == null) != (y == null)) return x == null ? 1 : -1;
    return order[a]!.compareTo(order[b]!);
  });

  final chosen = [current, ...others.take(2)];
  final window = current.crop.sowWindows.where((w) => w.contains(current.calendar.sow)).firstOrNull;
  return PlanOptions(
    fieldId: data.fieldId,
    decisionDate: today,
    fromCrop: currentCrop,
    nextSeasonName: window == null ? null : 'Vụ ${window.name}',
    isSimulationPreview: preview,
    options: [
      for (final (i, c) in chosen.indexed) _option(c, ['A', 'B', 'C'][i], catalog, data, scoring),
    ],
  );
}

/// Calendar of [c]: land preparation right after this season's harvest, sowing after the minimum fallow and inside the
/// crop's planting window (moved to the next window start when needed). False when the season length is unknown.
bool _setCalendar(_Candidate c, {required DateTime harvestOn, required DateTime today}) {
  final length = (c.variant?.lengthDays ?? 0) > 0
      ? c.variant!.lengthDays
      : (c.crop.minLengthDays != null && c.crop.maxLengthDays != null)
          ? ((c.crop.minLengthDays! + c.crop.maxLengthDays!) / 2).round()
          : null;
  if (length == null) return false;
  final fallow = math.max(c.variant?.fallowDays ?? 0, c.branch.transition.minFallowDays);
  final afterHarvest = _addDays(harvestOn, fallow);
  final sow = _nextInWindow(c.crop, afterHarvest.isAfter(today) ? afterHarvest : _addDays(today, 1));
  if (sow == null) return false;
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

/// Scores every candidate on the 4 axes, then the weighted total for [balance] over the axes that have data.
void _score(List<_Candidate> pool, DailyIndices data, RotationScoring s, double balance, String currentCrop) {
  final weights = s.weightsFor(balance);
  final salinity = data[s.salinityIndex]?.number;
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
  for (final c in pool) {
    final p = c.profile;
    final tolerance = p.saltTolerancePpt?.value;
    final n = p.nitrogenKgPerHa?.value;
    final soilKnown = n != null || rotationKnown;
    final soil = !soilKnown
        ? null
        : (50 +
                (n == null ? 0 : (n * s.nitrogenPointsPerKg).clamp(-s.nitrogenMaxPoints, s.nitrogenMaxPoints)) +
                (!switchAdvised ? 0 : (c.crop.id == currentCrop ? -s.rotationPoints : s.rotationPoints)))
            .clamp(0, 100)
            .toDouble();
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
        score: salinity == null || tolerance == null || tolerance <= 0
            ? null
            : (100 * (1 - salinity / tolerance)).clamp(0, 100).toDouble(),
        value: tolerance,
        unit: '‰',
        source: p.saltTolerancePpt?.source,
      ),
      ScoreAxis(
        id: ScoreAxisId.soil,
        weight: weights[ScoreAxisId.soil] ?? 0,
        score: soil,
        value: n,
        unit: 'kg N/ha',
        source: p.nitrogenKgPerHa?.source,
      ),
      ScoreAxis(
        id: ScoreAxisId.profit,
        weight: weights[ScoreAxisId.profit] ?? 0,
        score: relative(p.profitMillionVndPerHa?.value, profit, lowerIsBetter: false),
        value: p.profitMillionVndPerHa?.value,
        unit: 'triệu đồng/ha',
        source: p.profitMillionVndPerHa?.source,
      ),
    ];
    final scored = axes.where((a) => !a.missing && a.weight > 0);
    final w = scored.fold<double>(0, (t, a) => t + a.weight);
    double? total = w == 0 ? null : scored.fold<double>(0, (t, a) => t + a.weight * a.score!) / w;
    if (total != null && c.branch.status == BranchStatus.caution) total = math.max(0, total - s.cautionPenalty);
    c.score = RotationScore(total: total, axes: axes, balance: balance);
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
  final salinityReached = (c.score.axis(ScoreAxisId.salinity)?.score ?? 1) == 0;
  return PlanOption(
    key: key,
    strategyId: c.id,
    isCurrentPractice: c.isCurrent,
    crop: c.crop.id,
    title: v?.title ?? (s.genericTitle ?? '{crop}').replaceAll('{crop}', c.crop.name),
    calendar: c.calendar,
    evidence: spec == null ? const [] : _evidence(spec, data, v?.evidence ?? const []),
    // Rotation table: when "Switch when" holds, the plan switching to this crop leads with "What you gain";
    // the plan keeping the current crop puts the switch hint into its risks.
    benefits: [if (suggested && !c.isCurrent && t.rotationGain != null) t.rotationGain!, ...?v?.benefits],
    soilBenefit: v?.soilBenefit ?? '',
    risks: [
      ...?v?.risks,
      if (suggested && c.isCurrent && t.rotationHintText != null) t.rotationHintText!,
      if (salinityReached && s.salinityRisk != null) s.salinityRisk!,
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

DateTime _addDays(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);

int _days(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
