import '../data/models.dart';
import '../domain/decision.dart';
import '../knowledge/catalog.dart';
import 'plan_validator.dart';

/// AI model that writes the 3 plans. The app depends only on this interface so the model can be swapped (§4).
/// Real installs read the API key from an uncommitted file (app/README.md).
abstract interface class AiClient {
  /// Returns a JSON string following contracts/plan-options.schema.json.
  /// [fixThese] are the violations from the previous draft, so the AI fixes exactly those.
  Future<String> composePlan(PlanRequest request, {List<Violation> fixThese = const []});
}

/// Facts given to the AI (§4.1): computed indices only, no raw data, so the AI does not
/// have to compute anything and has little room to invent numbers.
class PlanRequest {
  const PlanRequest({
    required this.fieldId,
    required this.decisionDate,
    required this.currentCrop,
    required this.currentHarvest,
    required this.data,
    required this.branches,
    required this.catalog,
    this.priority,
  });

  final String fieldId;
  final DateTime decisionDate;
  final String currentCrop;
  final DateTime? currentHarvest;
  final DailyIndices data;
  final List<BranchCheck> branches;
  final KnowledgeCatalog catalog;

  /// Farmer's priority: "an_toan" (safe) or "loi_nhieu" (high profit) (§2.2).
  final String? priority;

  /// Date of the latest weather data (NASA POWER); falls back to the file date.
  DateTime get _asOf => data.dataAsOf['nasa_power'] ?? data.date;

  Map<String, Object?> toJson() => {
        'field_id': fieldId,
        'decision_date': _iso(decisionDate),
        'current_crop': currentCrop,
        'current_harvest': currentHarvest == null ? null : _iso(currentHarvest!),
        'priority': priority,
        // Every index is measured up to this date, not a forecast (the AI once wrote "rain over the next
        // 10 days" for the past 10 days' numbers, seen on the emulator).
        'data_as_of': _iso(_asOf),
        'indices': {
          for (final e in data.indices.entries)
            e.key: {
              'name': catalog.indicatorName(e.key),
              if (catalog.indicators[e.key]?.windowDays case final n?) 'period': '$n ngày qua, tính tới ${_iso(_asOf)}',
              'value': e.value.value,
              'unit': e.value.unit,
              'normal': e.value.normal,
              'confidence': {'level': e.value.confidence.level.name, 'reason': e.value.confidence.reason},
            },
        },
        'crops': {
          for (final c in catalog.crops.values)
            c.id: {
              'name': c.name,
              'sow_windows': [
                for (final w in c.sowWindows) {'name': w.name, 'from': '${w.fromMonth}-${w.fromDay}', 'to': '${w.toMonth}-${w.toDay}'},
              ],
              'length_days': [c.minLengthDays, c.maxLengthDays],
            },
        },
        'branches': [
          for (final b in branches)
            {
              'to': b.transition.to,
              'status': b.status.name,
              'min_fallow_days': b.transition.minFallowDays,
              'lock_reasons': b.lockReasons,
              'prep_notes': b.prepNotes,
              'lower_confidence': b.lowerConfidence,
              'missing_indices': b.missingIndices,
              // Rotation table (§5.3): when "Switch when" holds, include the hint and "What you gain".
              if (b.suggested) 'switch_hint': b.transition.rotationHintText,
              if (b.suggested) 'switch_gain': b.transition.rotationGain,
            },
        ],
        'banned_terms': catalog.bannedTerms,
        'glossary_terms': catalog.glossaryTerms.toList()..sort(),
      };
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
