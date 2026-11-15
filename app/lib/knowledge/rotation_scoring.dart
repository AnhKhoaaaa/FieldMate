import '../ai/plan_options.dart';
import 'catalog.dart';

/// A number from the knowledge base with its source. [status] is "nguon" (sourced) or "chua_xac_minh" (hard rule 2).
class SourcedValue {
  const SourcedValue(this.value, {this.source, this.status});

  final num value;
  final String? source;
  final String? status;

  static SourcedValue? fromJson(Object? json) {
    if (json is num) return SourcedValue(json);
    if (json is! Map || json['value'] is! num) return null;
    return SourcedValue(json['value'] as num, source: json['source']?.toString(), status: json['status']?.toString());
  }
}

/// Agronomic numbers of one candidate strategy, used by the rotation score. Each is optional: a missing number leaves
/// its part of the score out and is listed as an information gap. Filled from the agronomy lane's rotation table
/// (knowledge/luan-canh/bang-luan-canh.json), each with its source.
class StrategyProfile {
  const StrategyProfile({
    this.waterM3PerHa,
    this.nitrogenKgPerHa,
    this.saltTolerancePpt,
    this.profitMillionVndPerHa,
    this.costMillionVndPerHa,
    this.pestBreakScore,
  });

  /// Water the crop needs over the season, m³/ha (FAO-56 crop water use).
  final SourcedValue? waterM3PerHa;

  /// Nitrogen left in the soil for the next crop, kg N/ha (positive for legumes, negative when the crop draws it down).
  final SourcedValue? nitrogenKgPerHa;

  /// Highest canal salinity the crop tolerates, ‰.
  final SourcedValue? saltTolerancePpt;

  /// Expected net profit, million VND/ha.
  final SourcedValue? profitMillionVndPerHa;

  /// Money to put in before harvest (seed, fertilizer, labor), million VND/ha: the less, the less is lost in a bad year.
  final SourcedValue? costMillionVndPerHa;

  /// How well the crop breaks the pest and disease cycle of rice, 0–100 (agronomy lane's rating).
  final SourcedValue? pestBreakScore;

  bool get isEmpty =>
      waterM3PerHa == null &&
      nitrogenKgPerHa == null &&
      saltTolerancePpt == null &&
      profitMillionVndPerHa == null &&
      costMillionVndPerHa == null &&
      pestBreakScore == null;

  static StrategyProfile? fromJson(Object? json) {
    if (json is! Map) return null;
    final p = StrategyProfile(
      waterM3PerHa: SourcedValue.fromJson(json['water_m3_ha']),
      nitrogenKgPerHa: SourcedValue.fromJson(json['nitrogen_kg_ha']),
      saltTolerancePpt: SourcedValue.fromJson(json['salt_tolerance_ppt']),
      profitMillionVndPerHa: SourcedValue.fromJson(json['profit_million_vnd_ha']),
      costMillionVndPerHa: SourcedValue.fromJson(json['cost_million_vnd_ha']),
      pestBreakScore: SourcedValue.fromJson(json['pest_break_score']),
    );
    return p.isEmpty ? null : p;
  }

  /// This profile, with missing numbers taken from [fallback] (e.g. the crop's profile under a variety's profile).
  StrategyProfile orElse(StrategyProfile? fallback) => StrategyProfile(
        waterM3PerHa: waterM3PerHa ?? fallback?.waterM3PerHa,
        nitrogenKgPerHa: nitrogenKgPerHa ?? fallback?.nitrogenKgPerHa,
        saltTolerancePpt: saltTolerancePpt ?? fallback?.saltTolerancePpt,
        profitMillionVndPerHa: profitMillionVndPerHa ?? fallback?.profitMillionVndPerHa,
        costMillionVndPerHa: costMillionVndPerHa ?? fallback?.costMillionVndPerHa,
        pestBreakScore: pestBreakScore ?? fallback?.pestBreakScore,
      );
}

/// One rule of "Tự chỉnh theo ruộng": when [when] holds on the day's indices, the slider of [axis] moves by [delta].
/// [reason] is a template filled with the day's numbers, shown to the farmer under the sliders.
class AutoWeightRule {
  const AutoWeightRule(this.when, this.axis, this.delta, this.reason);

  final Condition when;
  final ScoreAxisId axis;
  final int delta;
  final String reason;
}

/// Settings of the rotation score (catalog `rotation_scoring`). Levels, mixes and points are team parameters until the
/// agronomy lane sources them; the catalog keeps the [unverified] label in [source].
class RotationScoring {
  const RotationScoring({
    this.defaultLevels = const {},
    this.maxLevel = 10,
    this.presets = const {},
    this.autoRules = const [],
    this.salinityIndex = 'salinity_canal',
    this.salinityReference,
    this.soilMix = const (0.5, 0.5),
    this.profitMix = const (0.6, 0.4),
    this.cautionPenalty = 10,
    this.nitrogenPointsPerKg = 0.5,
    this.nitrogenMaxPoints = 30,
    this.rotationPoints = 20,
    this.maxWaitDays = 45,
    this.axisNames = const {},
    this.missingGap,
    this.salinityRisk,
    this.genericTitle,
    this.genericTitleEn,
    this.source,
  });

  /// Slider levels (0–[maxLevel]) before the farmer or the field moves them: the agronomy lane's MCDA weights.
  final Map<ScoreAxisId, int> defaultLevels;
  final int maxLevel;

  /// Named slider settings offered at setup (e.g. "loi_nhieu", "tot_cho_dat").
  final Map<String, Map<ScoreAxisId, int>> presets;

  /// Rules of "Tự chỉnh theo ruộng", applied over [defaultLevels].
  final List<AutoWeightRule> autoRules;

  /// Index of the measured canal salinity (‰) compared with each crop's tolerance.
  final String salinityIndex;

  /// Salinity used when the field has no measurement: the level at which the local sluice gate closes. Sourced.
  final SourcedValue? salinityReference;

  /// Soil axis = nitrogen-and-rotation part × [soilMix].$1 + pest-cycle part × [soilMix].$2.
  final (double, double) soilMix;

  /// Profit axis = net profit part × [profitMix].$1 + low-cost part × [profitMix].$2.
  final (double, double) profitMix;

  /// Points taken off a branch that is open with caution (transition table, §5.3).
  final double cautionPenalty;

  /// Soil axis: points per kg N/ha the crop leaves, capped at [nitrogenMaxPoints].
  final double nitrogenPointsPerKg;
  final double nitrogenMaxPoints;

  /// Soil axis: points added when the rotation table suggests switching crops (same crop: taken off).
  final double rotationPoints;

  /// A strategy whose sowing must wait longer than this after the earliest possible day misses its planting window this
  /// season: it is listed apart, without a place, and offered as B or C only when nothing else is left.
  final int maxWaitDays;

  /// Farmer-facing name of each axis, for information-gap sentences.
  final Map<ScoreAxisId, String> axisNames;

  /// Sentence with an `{axis}` slot, added to "App chưa biết chắc" when an axis has no data.
  final String? missingGap;

  /// Risk sentence when the measured salinity reaches the crop's tolerance.
  final String? salinityRisk;

  /// Title with a `{crop}` slot for a candidate crop that has no written strategy.
  final String? genericTitle;
  final String? genericTitleEn;
  final String? source;

  /// Weights summing to 1 for slider [levels] (missing axes take the default level). All at zero: equal weights.
  Map<ScoreAxisId, double> weightsFor(Map<ScoreAxisId, int> levels) {
    final l = {for (final a in ScoreAxisId.values) a: (levels[a] ?? defaultLevels[a] ?? 0).clamp(0, maxLevel)};
    final sum = l.values.fold<int>(0, (t, v) => t + v);
    return {for (final a in ScoreAxisId.values) a: sum == 0 ? 1 / l.length : l[a]! / sum};
  }

  static ScoreAxisId? axisOf(Object? k) => ScoreAxisId.values.where((a) => a.name == k).firstOrNull;

  static Map<ScoreAxisId, int> levelsFromJson(Object? json) => {
        for (final e in (json is Map ? json : const {}).entries)
          if (axisOf(e.key) case final a? when e.value is num) a: (e.value as num).round(),
      };

  static RotationScoring? fromJson(Object? json) {
    if (json is! Map) return null;
    num? n(String k) => json[k] is num ? json[k] as num : null;
    (double, double) mix(Object? m, String a, String b, (double, double) fallback) => m is Map && m[a] is num && m[b] is num
        ? ((m[a] as num).toDouble(), (m[b] as num).toDouble())
        : fallback;
    final auto = json['auto'] is Map ? json['auto'] as Map : const {};
    return RotationScoring(
      defaultLevels: levelsFromJson(json['default_levels']),
      maxLevel: n('max_level')?.toInt() ?? 10,
      presets: {
        for (final e in (json['presets'] as Map? ?? const {}).entries) e.key.toString(): levelsFromJson(e.value),
      },
      autoRules: [
        for (final r in (auto['rules'] as List? ?? const []))
          if (r is Map && axisOf(r['axis']) != null && r['delta'] is num)
            AutoWeightRule(Condition.fromJson(r), axisOf(r['axis'])!, (r['delta'] as num).round(), (r['reason'] ?? '').toString()),
      ],
      salinityIndex: (json['salinity_index'] ?? 'salinity_canal').toString(),
      salinityReference: SourcedValue.fromJson(json['salinity_reference']),
      soilMix: mix(json['soil_mix'], 'nitrogen_rotation', 'pest_break', (0.5, 0.5)),
      profitMix: mix(json['profit_mix'], 'net_profit', 'low_cost', (0.6, 0.4)),
      cautionPenalty: n('caution_penalty')?.toDouble() ?? 10,
      nitrogenPointsPerKg: n('nitrogen_points_per_kg')?.toDouble() ?? 0.5,
      nitrogenMaxPoints: n('nitrogen_max_points')?.toDouble() ?? 30,
      rotationPoints: n('rotation_points')?.toDouble() ?? 20,
      maxWaitDays: n('max_wait_days')?.toInt() ?? 45,
      axisNames: {
        for (final e in (json['axis_names'] as Map? ?? const {}).entries)
          if (axisOf(e.key) case final a?) a: e.value.toString(),
      },
      missingGap: json['missing_gap']?.toString(),
      salinityRisk: json['salinity_risk']?.toString(),
      genericTitle: json['generic_title']?.toString(),
      genericTitleEn: json['generic_title_en']?.toString(),
      source: json['source']?.toString(),
    );
  }
}
