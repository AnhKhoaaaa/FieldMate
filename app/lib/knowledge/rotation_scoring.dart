import '../ai/plan_options.dart';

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
/// its axis out of the score and is listed as an information gap. Filled by the agronomy lane from sourced material.
class StrategyProfile {
  const StrategyProfile({this.waterM3PerHa, this.nitrogenKgPerHa, this.saltTolerancePpt, this.profitMillionVndPerHa});

  /// Water the crop needs over the season, m³/ha.
  final SourcedValue? waterM3PerHa;

  /// Nitrogen left in the soil for the next crop, kg N/ha (positive for legumes, negative when the crop draws it down).
  final SourcedValue? nitrogenKgPerHa;

  /// Highest canal salinity the crop tolerates, ‰.
  final SourcedValue? saltTolerancePpt;

  /// Expected profit, million VND/ha.
  final SourcedValue? profitMillionVndPerHa;

  bool get isEmpty =>
      waterM3PerHa == null && nitrogenKgPerHa == null && saltTolerancePpt == null && profitMillionVndPerHa == null;

  static StrategyProfile? fromJson(Object? json) {
    if (json is! Map) return null;
    final p = StrategyProfile(
      waterM3PerHa: SourcedValue.fromJson(json['water_m3_ha']),
      nitrogenKgPerHa: SourcedValue.fromJson(json['nitrogen_kg_ha']),
      saltTolerancePpt: SourcedValue.fromJson(json['salt_tolerance_ppt']),
      profitMillionVndPerHa: SourcedValue.fromJson(json['profit_million_vnd_ha']),
    );
    return p.isEmpty ? null : p;
  }

  /// This profile, with missing numbers taken from [fallback] (e.g. the crop's profile under a variety's profile).
  StrategyProfile orElse(StrategyProfile? fallback) => StrategyProfile(
        waterM3PerHa: waterM3PerHa ?? fallback?.waterM3PerHa,
        nitrogenKgPerHa: nitrogenKgPerHa ?? fallback?.nitrogenKgPerHa,
        saltTolerancePpt: saltTolerancePpt ?? fallback?.saltTolerancePpt,
        profitMillionVndPerHa: profitMillionVndPerHa ?? fallback?.profitMillionVndPerHa,
      );
}

/// Settings of the rotation score (catalog `rotation_scoring`). Weights and points are team parameters until the
/// agronomy lane sources them; the catalog keeps the [unverified] label in [source].
class RotationScoring {
  const RotationScoring({
    this.fixedWeights = const {},
    this.balanceShare = 0,
    this.salinityIndex = 'salinity_canal',
    this.cautionPenalty = 10,
    this.nitrogenPointsPerKg = 0.5,
    this.nitrogenMaxPoints = 30,
    this.rotationPoints = 20,
    this.axisNames = const {},
    this.missingGap,
    this.salinityRisk,
    this.genericTitle,
    this.source,
  });

  /// Weights that do not move with the slider: water and salinity are about safety, not taste.
  final Map<ScoreAxisId, double> fixedWeights;

  /// Weight shared between profit and soil by the farmer's slider ([weightsFor]).
  final double balanceShare;

  /// Index of the measured canal salinity (‰) compared with each crop's tolerance.
  final String salinityIndex;

  /// Points taken off a branch that is open with caution (transition table, §5.3).
  final double cautionPenalty;

  /// Soil axis: points per kg N/ha the crop leaves, capped at [nitrogenMaxPoints].
  final double nitrogenPointsPerKg;
  final double nitrogenMaxPoints;

  /// Soil axis: points added when the rotation table suggests switching crops (same crop: taken off).
  final double rotationPoints;

  /// Farmer-facing name of each axis, for information-gap sentences.
  final Map<ScoreAxisId, String> axisNames;

  /// Sentence with an `{axis}` slot, added to "App chưa biết chắc" when an axis has no data.
  final String? missingGap;

  /// Risk sentence when the measured salinity reaches the crop's tolerance.
  final String? salinityRisk;

  /// Title with a `{crop}` slot for a candidate crop that has no written strategy.
  final String? genericTitle;
  final String? source;

  /// Weights for a slider position [balance]: 0 = "Lời nhiều" (profit takes the whole share), 1 = "Tốt cho đất" (soil does).
  Map<ScoreAxisId, double> weightsFor(double balance) {
    final b = balance.clamp(0.0, 1.0);
    return {
      ...fixedWeights,
      ScoreAxisId.profit: (fixedWeights[ScoreAxisId.profit] ?? 0) + balanceShare * (1 - b),
      ScoreAxisId.soil: (fixedWeights[ScoreAxisId.soil] ?? 0) + balanceShare * b,
    };
  }

  static RotationScoring? fromJson(Object? json) {
    if (json is! Map) return null;
    ScoreAxisId? axis(Object? k) => ScoreAxisId.values.where((a) => a.name == k).firstOrNull;
    num? n(String k) => json[k] is num ? json[k] as num : null;
    return RotationScoring(
      fixedWeights: {
        for (final w in (json['fixed_weights'] as Map? ?? const {}).entries)
          if (axis(w.key) case final a? when w.value is num) a: (w.value as num).toDouble(),
      },
      balanceShare: n('balance_share')?.toDouble() ?? 0,
      salinityIndex: (json['salinity_index'] ?? 'salinity_canal').toString(),
      cautionPenalty: n('caution_penalty')?.toDouble() ?? 10,
      nitrogenPointsPerKg: n('nitrogen_points_per_kg')?.toDouble() ?? 0.5,
      nitrogenMaxPoints: n('nitrogen_max_points')?.toDouble() ?? 30,
      rotationPoints: n('rotation_points')?.toDouble() ?? 20,
      axisNames: {
        for (final e in (json['axis_names'] as Map? ?? const {}).entries)
          if (axis(e.key) case final a?) a: e.value.toString(),
      },
      missingGap: json['missing_gap']?.toString(),
      salinityRisk: json['salinity_risk']?.toString(),
      genericTitle: json['generic_title']?.toString(),
      source: json['source']?.toString(),
    );
  }
}
