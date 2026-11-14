import '../data/models.dart';
import '../domain/decision.dart';
import '../domain/rules.dart';
import '../knowledge/catalog.dart';
import 'plan_options.dart';

/// 3 plans from fixed sentence templates (§4.4): used when the AI fails, is offline, or is wrong 3 times.
/// Wording comes from the knowledge base and numbers from the indices file, so it must also pass all 6 rules.
/// Returns null when there is not enough data to build all 3 (harvest date unknown, missing templates).
PlanOptions? buildFallbackPlan({
  required KnowledgeCatalog catalog,
  required DailyIndices data,
  required String currentCrop,
  required DateTime decisionDate,
}) {
  final spec = catalog.fallbackPlan;
  final variants = spec?.variants[currentCrop];
  final harvest = milestoneFor(data.season, leadDays: catalog.decisionLeadDays)?.harvestOn;
  if (spec == null || variants == null || harvest == null) return null;

  PlanOption? make(FallbackVariant v, String key) {
    final crop = catalog.crops[v.crop];
    final t = catalog.transition(currentCrop, v.crop);
    if (crop == null || t == null) return null;
    final branch = checkTransition(t, data);
    if (branch.status == BranchStatus.locked) return null;

    final fallow = v.fallowDays < t.minFallowDays ? t.minFallowDays : v.fallowDays;
    final sow = _addDays(harvest, fallow);
    if (crop.sowWindows.isNotEmpty && !crop.sowWindows.any((w) => w.contains(sow))) return null;

    final lines = _evidence(spec, data, v.evidence);
    if (lines.length < 2) return null;

    return PlanOption(
      key: key,
      isCurrentPractice: v.isCurrent,
      crop: v.crop,
      title: v.title,
      calendar: PlanCalendar(
        landPrep: _addDays(harvest, 1),
        sow: sow,
        harvest: _addDays(sow, v.lengthDays),
        fallowDays: fallow,
      ),
      evidence: lines,
      // Rotation table: when "Switch when" holds, the plan switching to this crop leads with "What you gain";
      // the plan keeping the current crop puts the switch hint into its risks.
      benefits: [if (branch.suggested && !v.isCurrent && t.rotationGain != null) t.rotationGain!, ...v.benefits],
      soilBenefit: v.soilBenefit,
      risks: [...v.risks, if (branch.suggested && v.isCurrent && t.rotationHintText != null) t.rotationHintText!],
      infoGaps: v.infoGaps,
      prep: [...v.prep, ...branch.prepNotes],
      confidence: Confidence(branch.lowerConfidence ? ConfidenceLevel.thap : ConfidenceLevel.vua, spec.confidenceReason),
    );
  }

  final current = variants.where((v) => v.isCurrent && v.crop == currentCrop).firstOrNull;
  final a = current == null ? null : make(current, 'A');
  if (a == null) return null;

  final others = <PlanOption>[];
  for (final v in variants.where((v) => !v.isCurrent)) {
    if (others.length == 2) break;
    final o = make(v, others.isEmpty ? 'B' : 'C');
    if (o != null) others.add(o);
  }
  if (others.length < 2) return null;

  final window = catalog.crops[currentCrop]?.sowWindows.where((w) => w.contains(a.calendar!.sow)).firstOrNull;
  return PlanOptions(
    fieldId: data.fieldId,
    decisionDate: decisionDate,
    fromCrop: currentCrop,
    nextSeasonName: window == null ? null : 'Vụ ${window.name}',
    options: [a, ...others],
  );
}

/// 2–3 reason lines in template order; if short, take other templates whose numbers are all available.
/// Drop any sentence with an unfilled slot; never make up a number.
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
