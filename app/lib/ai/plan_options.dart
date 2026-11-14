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
  });

  final String key;
  final bool isCurrentPractice;
  final String crop;
  final String title;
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
  });

  final String fieldId;
  final DateTime? decisionDate;
  final String fromCrop;
  final String? nextSeasonName;
  final List<PlanOption> options;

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
