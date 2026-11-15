import '../data/decision_store.dart';
import '../data/models.dart';

// Model of the 3 AI-written plans (contracts/plan-options.schema.json, §4.2).
// Parsed leniently like the indices file: missing fields stay empty so the validator reports them instead of the app crashing.

class EvidenceLine {
  const EvidenceLine(this.index, this.text);

  /// Index code the reason line is based on (§4.3, rule 1).
  final String index;
  final String text;
}

class PlanCalendar {
  const PlanCalendar({this.landPrep, required this.sow, required this.harvest, required this.fallowDays});

  final DateTime? landPrep;
  final DateTime sow;
  final DateTime harvest;
  final int fallowDays;

  static PlanCalendar? fromJson(Object? json) {
    if (json is! Map) return null;
    final sow = _date(json['sow']), harvest = _date(json['harvest']);
    final fallow = json['fallow_days'];
    if (sow == null || harvest == null || fallow is! num) return null;
    return PlanCalendar(landPrep: _date(json['land_prep']), sow: sow, harvest: harvest, fallowDays: fallow.toInt());
  }
}

/// Criteria of the rotation score (MCDA): water need, salinity risk, soil benefit, profit.
enum ScoreAxisId { water, salinity, soil, profit }

/// One criterion of a plan's score. [score] is 0–100 (higher is better for the farmer), null when the data behind it
/// is missing: the axis is then left out of the total and the remaining weights are rescaled.
class ScoreAxis {
  const ScoreAxis({
    required this.id,
    required this.weight,
    this.score,
    this.value,
    this.unit,
    this.source,
  });

  final ScoreAxisId id;

  /// Weight of this axis for the farmer's priority, from the knowledge base ([tham số nhóm] until sourced).
  final double weight;
  final double? score;

  /// The measured or sourced number behind the score (e.g. water need in m³/ha), for the comparison table.
  final num? value;
  final String? unit;

  /// Where [value] comes from (knowledge base source, or the index's NASA/local source).
  final String? source;

  bool get missing => score == null;
}

/// Multi-criteria score of one plan, computed by code (domain/rotation_engine.dart), not measured. Every input number
/// has a source or an [unverified] label in the knowledge base; [total] is null when no axis has data.
class RotationScore {
  const RotationScore({required this.total, required this.axes});

  /// 0–100: weighted mean of the axes that have data.
  final double? total;
  final List<ScoreAxis> axes;

  ScoreAxis? axis(ScoreAxisId id) => axes.where((a) => a.id == id).firstOrNull;
  List<ScoreAxisId> get missingAxes => [for (final a in axes) if (a.missing) a.id];
}

/// The 4 sliders the plans were ranked with: a level 0–[maxLevel] per axis. [auto] is true when the levels come from
/// "Tự chỉnh theo ruộng"; [reasons] then says, with the day's numbers, why each slider moved.
class PriorityWeights {
  const PriorityWeights({required this.levels, required this.maxLevel, this.auto = false, this.reasons = const []});

  final Map<ScoreAxisId, int> levels;
  final int maxLevel;
  final bool auto;
  final List<String> reasons;

  int level(ScoreAxisId id) => levels[id] ?? 0;

  /// Rank of [id] among the 4 sliders, 1 = highest level; equal levels share a rank.
  int rankOf(ScoreAxisId id) => 1 + levels.values.where((v) => v > level(id)).length;
}

/// One candidate of the rotation table in the full ranking under the 3 plans: every strategy the engine looked at,
/// best first, with the reason when it cannot be proposed.
class RankedStrategy {
  const RankedStrategy({
    required this.strategyId,
    required this.crop,
    required this.title,
    this.titleEn,
    this.total,
    this.planKey,
    this.lockReasons = const [],
    this.waitUntil,
    this.missingAxes = const [],
    this.sameNumbersAsCurrent = false,
  });

  final String strategyId;
  final String crop;
  final String title;
  final String? titleEn;

  /// Score for the current sliders; null when locked or without data.
  final double? total;

  /// "A", "B" or "C" when the strategy is one of the 3 plans.
  final String? planKey;

  /// Why the rotation table locks this branch today; empty when open.
  final List<String> lockReasons;

  /// Earliest sowing day when the strategy misses its planting window this season (too far after the harvest).
  final DateTime? waitUntil;
  final List<ScoreAxisId> missingAxes;

  /// A variety of the current crop without its own numbers: same score as plan A, only the calendar differs.
  final bool sameNumbersAsCurrent;

  /// Ranked with a place number: open, sowable this season.
  bool get placed => !locked && waitUntil == null;

  bool get locked => lockReasons.isNotEmpty;
}

class PlanOption {
  const PlanOption({
    required this.key,
    required this.isCurrentPractice,
    required this.crop,
    required this.title,
    required this.calendar,
    required this.evidence,
    required this.benefits,
    required this.soilBenefit,
    required this.risks,
    required this.infoGaps,
    required this.prep,
    required this.confidence,
    this.strategyId,
    this.score,
    this.titleEn,
  });

  final String key;

  /// Id of the candidate strategy in the knowledge base (e.g. "lua_nhu_cu", "dau_xanh").
  final String? strategyId;

  /// Multi-criteria score; null for plans read from JSON.
  final RotationScore? score;
  final bool isCurrentPractice;
  final String crop;
  final String title;

  /// English title for the language switch; null shows [title].
  final String? titleEn;
  final PlanCalendar? calendar;
  final List<EvidenceLine> evidence;
  final List<String> benefits;
  final String soilBenefit;
  final List<String> risks;
  final List<String> infoGaps;
  final List<String> prep;
  final Confidence confidence;

  /// Every piece of text the farmer will read, so the validator can check numbers.
  Iterable<String> get texts sync* {
    yield title;
    for (final e in evidence) {
      yield e.text;
    }
    yield* benefits;
    yield soilBenefit;
    yield* risks;
    yield* infoGaps;
    yield* prep;
    yield confidence.reason;
  }

  factory PlanOption.fromJson(Map json) => PlanOption(
        key: (json['key'] ?? '').toString(),
        isCurrentPractice: json['is_current_practice'] == true,
        crop: (json['crop'] ?? '').toString(),
        title: (json['title'] ?? '').toString(),
        calendar: PlanCalendar.fromJson(json['calendar']),
        evidence: [
          for (final e in (json['evidence'] as List? ?? const []))
            if (e is Map) EvidenceLine((e['index'] ?? '').toString(), (e['text'] ?? '').toString()),
        ],
        benefits: _strings(json['benefits']),
        soilBenefit: (json['soil_benefit'] ?? '').toString(),
        risks: _strings(json['risks']),
        infoGaps: _strings(json['info_gaps']),
        prep: _strings(json['prep']),
        confidence: Confidence.fromJson(json['confidence']),
      );
}

class PlanOptions {
  const PlanOptions({
    required this.fieldId,
    required this.decisionDate,
    required this.fromCrop,
    required this.options,
    this.nextSeasonName,
    this.isSimulationPreview = false,
    this.priority,
    this.ranking = const [],
  });

  final String fieldId;

  /// True before the decision milestone opens: the 3 plans are a preview computed from the data up to today,
  /// to be computed again at the milestone (§6.1).
  final bool isSimulationPreview;
  final DateTime? decisionDate;
  final String fromCrop;
  final String? nextSeasonName;
  final List<PlanOption> options;

  /// Sliders the plans were ranked with; null for plans read from JSON.
  final PriorityWeights? priority;

  /// Every candidate strategy, best first, locked ones last.
  final List<RankedStrategy> ranking;

  factory PlanOptions.fromJson(Map<String, dynamic> json) => PlanOptions(
        fieldId: (json['field_id'] ?? '').toString(),
        decisionDate: _date(json['decision_date']),
        fromCrop: (json['from_crop'] ?? '').toString(),
        nextSeasonName: json['next_season_name']?.toString(),
        options: [
          for (final o in (json['options'] as List? ?? const []))
            if (o is Map) PlanOption.fromJson(o),
        ],
      );
}

List<String> _strings(Object? v) => [for (final s in (v as List? ?? const [])) s.toString()];

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;

extension PlanOptionDecision on PlanOption {
  /// Record to store when the farmer picks this plan at the milestone with harvest date [harvestOn].
  /// Returns null if the plan has no calendar (it would not have been shown if it failed validation).
  DecisionRecord? toDecisionRecord({required DateTime harvestOn, required DateTime chosenOn, required String source}) {
    final c = calendar;
    if (c == null) return null;
    return DecisionRecord(
      harvestOn: harvestOn,
      optionKey: key,
      crop: crop,
      sow: c.sow,
      harvest: c.harvest,
      chosenOn: chosenOn,
      source: source,
    );
  }
}
