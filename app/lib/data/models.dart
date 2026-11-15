// Model of the daily indices file (contracts/daily-indices.schema.json).
// Parsed leniently: unknown fields are ignored, missing optional fields are null,
// so the pipeline can add new indices without app changes.
// Text shown to the farmer (reasons, units, season labels) goes through [dataText] for the language switch.

import '../knowledge/english.dart';

enum ConfidenceLevel { cao, vua, thap, unknown }

ConfidenceLevel _confidenceLevel(Object? v) => switch (v) {
      'cao' => ConfidenceLevel.cao,
      'vua' => ConfidenceLevel.vua,
      'thap' => ConfidenceLevel.thap,
      _ => ConfidenceLevel.unknown,
    };

class Confidence {
  const Confidence(this.level, this.rawReason);

  final ConfidenceLevel level;

  /// Reason as written in the indices file (Vietnamese), for code that matches it.
  final String rawReason;

  /// Reason in the app language.
  String get reason => dataText(rawReason);

  static const unknown = Confidence(ConfidenceLevel.unknown, '');

  factory Confidence.fromJson(Object? json) {
    if (json is! Map) return unknown;
    return Confidence(_confidenceLevel(json['level']), (json['reason'] ?? '').toString());
  }
}

/// One index: value, unit, confidence (hard rule 4), and the normal-year value if any.
class Indicator {
  const Indicator({
    required this.value,
    required String unit,
    required this.confidence,
    this.normal,
    this.sources = const [],
  }) : rawUnit = unit;

  /// Unit in the app language ("ngày" → "days").
  String get unit => dataText(rawUnit);

  final Object? value;
  final String rawUnit;
  final num? normal;
  final Confidence confidence;
  final List<String> sources;

  num? get number => value is num ? value as num : null;

  factory Indicator.fromJson(Object? json) {
    final m = json is Map ? json : const {};
    return Indicator(
      value: m['value'],
      unit: (m['unit'] ?? '').toString(),
      normal: m['normal'] is num ? m['normal'] as num : null,
      confidence: Confidence.fromJson(m['confidence']),
      sources: [for (final s in (m['sources'] as List? ?? const [])) s.toString()],
    );
  }
}

class SeasonInfo {
  const SeasonInfo({
    required this.crop,
    this.seasonName,
    this.sowDate,
    this.sowDateSource,
    this.expectedLengthDays,
    this.dayInSeason,
    this.stage,
  });

  final String crop;
  final String? seasonName;
  final DateTime? sowDate;
  final String? sowDateSource;
  final int? expectedLengthDays;
  final int? dayInSeason;
  final String? stage;

  static SeasonInfo? fromJson(Object? json) {
    if (json is! Map || json['crop'] == null) return null;
    return SeasonInfo(
      crop: json['crop'].toString(),
      seasonName: json['season_name']?.toString(),
      sowDate: _date(json['sow_date']),
      sowDateSource: json['sow_date_source']?.toString(),
      expectedLengthDays: (json['expected_length_days'] as num?)?.toInt(),
      dayInSeason: (json['day_in_season'] as num?)?.toInt(),
      stage: json['stage']?.toString(),
    );
  }
}

enum RiskLevel { thap, theoDoi, chuanBi, khan }

RiskLevel riskLevelFromCode(Object? v) => switch (v) {
      'khan' => RiskLevel.khan,
      'chuan_bi' => RiskLevel.chuanBi,
      'theo_doi' => RiskLevel.theoDoi,
      _ => RiskLevel.thap,
    };

class DiseaseRisk {
  const DiseaseRisk(this.disease, this.level, this.daysInCondition, this.confidence, {this.forecastDays, this.bulletinIssued});

  final String disease;
  final RiskLevel level;
  final int daysInCondition;
  final Confidence confidence;

  /// Consecutive forecast days still favorable to the disease, from tomorrow. Null when the file has no forecast.
  final int? forecastDays;

  /// Signing date of the provincial plant protection bulletin reporting this disease. Null when there is none.
  final DateTime? bulletinIssued;

  factory DiseaseRisk.fromJson(Map json) => DiseaseRisk(
        json['disease'].toString(),
        riskLevelFromCode(json['level']),
        (json['days_in_condition'] as num?)?.toInt() ?? 0,
        Confidence.fromJson(json['confidence']),
        forecastDays: (json['forecast_days_in_condition'] as num?)?.toInt(),
        bulletinIssued: json['bulletin'] is Map ? _date((json['bulletin'] as Map)['issued']) : null,
      );
}

class SeasonEvent {
  const SeasonEvent(this.type, this.date, this.confidence);

  final String type;
  final DateTime date;
  final Confidence confidence;
}

/// One day of the issued forecast (the indices file's `forecast` block). Missing values are null.
class ForecastDay {
  const ForecastDay(this.date, {this.rainMm, this.rhMax, this.tMin, this.tMax});

  final DateTime date;
  final num? rainMm;

  /// Maximum relative humidity of the day, %.
  final num? rhMax;
  final num? tMin;
  final num? tMax;
}

class Forecast {
  const Forecast({required this.issued, required this.days, String? source, this.simulated = false}) : rawSource = source;

  /// Forecast issue date. No-lookahead rule: not after the file's computation date.
  final DateTime? issued;
  final List<ForecastDay> days;

  /// Where the forecast comes from, e.g. Open-Meteo; in the demo pack "NASA POWER cộng sai số".
  final String? rawSource;
  String? get source => rawSource == null ? null : dataText(rawSource!);

  /// Demo pack: built from observations plus error to mimic a forecast issued that day (§11.1), not a real forecast.
  final bool simulated;

  static Forecast? fromJson(Object? json) {
    if (json is! Map) return null;
    num? n(Object? v) => v is num ? v : null;
    final days = [
      for (final d in (json['days'] as List? ?? const []))
        if (d is Map && _date(d['date']) != null)
          ForecastDay(_date(d['date'])!, rainMm: n(d['rain_mm']), rhMax: n(d['rh_max']), tMin: n(d['t_min']), tMax: n(d['t_max'])),
    ];
    return days.isEmpty
        ? null
        : Forecast(
            issued: _date(json['issued']),
            days: days,
            source: json['source']?.toString(),
            simulated: json['simulated_from_observations'] == true,
          );
  }
}

class DailyIndices {
  const DailyIndices({
    required this.schemaVersion,
    required this.fieldId,
    required this.date,
    required this.dataAsOf,
    required this.indices,
    this.season,
    this.weeklySeries = const [],
    this.diseaseRisk = const [],
    this.seasonEvents = const [],
    this.seasonHistory = const [],
    this.forecast,
  });

  final String schemaVersion;
  final String fieldId;

  /// Computation date. Every number in the file uses data up to this date only.
  final DateTime date;
  final Map<String, DateTime> dataAsOf;
  final SeasonInfo? season;
  final Map<String, Indicator> indices;
  final List<Map<String, num?>> weeklySeries;
  final List<DiseaseRisk> diseaseRisk;
  final List<SeasonEvent> seasonEvents;

  /// Most recent finished seasons (up to 15), oldest first, for the 15-season strip in the Soil Ledger tab.
  final List<PastSeason> seasonHistory;
  final Forecast? forecast;

  Indicator? operator [](String key) => indices[key];

  /// Oldest data date across sources, to show "data as of ...".
  DateTime? get oldestDataDate =>
      dataAsOf.values.isEmpty ? null : dataAsOf.values.reduce((a, b) => a.isBefore(b) ? a : b);

  factory DailyIndices.fromJson(Map<String, dynamic> json) {
    final date = _date(json['date']);
    if (date == null) throw const FormatException('Thiếu trường "date" trong file chỉ số');
    final asOf = <String, DateTime>{};
    (json['data_as_of'] as Map? ?? const {}).forEach((k, v) {
      final d = _date(v);
      if (d != null) asOf[k.toString()] = d;
    });
    final idx = <String, Indicator>{};
    (json['indices'] as Map? ?? const {}).forEach((k, v) => idx[k.toString()] = Indicator.fromJson(v));
    return DailyIndices(
      schemaVersion: (json['schema_version'] ?? '0.0.0').toString(),
      fieldId: (json['field_id'] ?? '').toString(),
      date: date,
      dataAsOf: asOf,
      season: SeasonInfo.fromJson(json['season']),
      indices: idx,
      weeklySeries: [
        for (final w in (json['weekly_series'] as List? ?? const []))
          if (w is Map) {for (final e in w.entries) e.key.toString(): e.value is num ? e.value as num : null},
      ],
      diseaseRisk: [
        for (final r in (json['disease_risk'] as List? ?? const []))
          if (r is Map && r['disease'] != null) DiseaseRisk.fromJson(r),
      ],
      seasonEvents: [
        for (final e in (json['season_events'] as List? ?? const []))
          if (e is Map && _date(e['date']) != null)
            SeasonEvent(e['type'].toString(), _date(e['date'])!, Confidence.fromJson(e['confidence'])),
      ],
      seasonHistory: [
        for (final h in (json['season_history'] as List? ?? const []))
          if (h is Map && h['crop'] != null) PastSeason.fromJson(h),
      ],
      forecast: Forecast.fromJson(json['forecast']),
    );
  }
}

/// A finished season in the field history: which crop (`bo_trong` is fallow; `cay_mau` is a cash crop the satellite
/// could not yet split into beans or corn; `chua_ro` is not enough satellite evidence), straw burned or not, crop group confidence.
class PastSeason {
  const PastSeason({required this.crop, String? label, this.strawBurned = false, this.confidence}) : rawLabel = label;

  final String crop;
  final String? rawLabel;

  /// Season label in the app language ("ĐX 2017" → "WS 2017").
  String? get label => rawLabel == null ? null : dataText(rawLabel!);
  final bool strawBurned;
  final Confidence? confidence;

  factory PastSeason.fromJson(Map m) => PastSeason(
    crop: m['crop'].toString(),
    label: m['label']?.toString(),
    strawBurned: m['straw_burned'] == true,
    confidence: m['confidence'] is Map ? Confidence.fromJson(m['confidence']) : null,
  );
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
