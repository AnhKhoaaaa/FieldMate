import '../data/models.dart';
import '../knowledge/catalog.dart';
import 'rules.dart';

/// Decision milestone of the current season (§6.1): about 3–4 weeks before the expected harvest,
/// the app opens the 3-plans screen for the next season.
class DecisionMilestone {
  const DecisionMilestone({required this.opensOn, required this.harvestOn});

  final DateTime opensOn;
  final DateTime harvestOn;

  bool isOpen(DateTime day) {
    final d = DateTime(day.year, day.month, day.day);
    return !d.isBefore(opensOn) && d.isBefore(harvestOn);
  }
}

/// Computes the milestone from the sowing date and season length in the indices file. Missing either means no milestone yet.
DecisionMilestone? milestoneFor(SeasonInfo? season, {required int leadDays}) {
  final sow = season?.sowDate, length = season?.expectedLengthDays;
  if (sow == null || length == null || length <= 0) return null;
  final harvest = DateTime(sow.year, sow.month, sow.day + length);
  return DecisionMilestone(opensOn: DateTime(harvest.year, harvest.month, harvest.day - leadDays), harvestOn: harvest);
}

enum BranchStatus {
  /// Open normally.
  open,

  /// Open, with a note in "Need to prepare" and possibly lower confidence.
  caution,

  /// Locked: still shown on the season map but faded, with the reason (§5.3).
  locked,
}

/// Result of evaluating a previous crop → next crop branch against the transition table.
class BranchCheck {
  const BranchCheck({
    required this.transition,
    required this.status,
    this.lockReasons = const [],
    this.prepNotes = const [],
    this.lowerConfidence = false,
    this.missingIndices = const [],
    this.suggested = false,
  });

  final Transition transition;
  final BranchStatus status;
  final List<String> lockReasons;
  final List<String> prepNotes;
  final bool lowerConfidence;

  /// Indices needed for the conditions that the file does not have. Missing data does not lock,
  /// but lowers confidence so the farmer knows the app has not checked everything.
  final List<String> missingIndices;

  /// The rotation table's "Switch when" condition holds (e.g. rice 2 seasons in a row): the app shows
  /// [Transition.rotationHintText] and [Transition.rotationGain]. Locked branches get no hint.
  final bool suggested;
}

/// Evaluates every branch from [fromCrop] in the transition table using objective indices
/// (flood frequency, surrounding fields), without asking the farmer.
List<BranchCheck> checkBranches(KnowledgeCatalog catalog, DailyIndices data, String fromCrop) => [
      for (final t in catalog.transitions)
        if (t.from == fromCrop) checkTransition(t, data),
    ];

BranchCheck checkTransition(Transition t, DailyIndices data) {
  final missing = <String>[];
  bool holds(Gate g) {
    final c = g.condition;
    if (c == null) return true;
    if (data[c.index]?.value == null) {
      missing.add(c.index);
      return false;
    }
    return conditionHolds(c, data);
  }

  final reasons = [for (final g in t.locks) if (holds(g)) g.reason ?? ''];
  final hint = t.rotationHint;
  final suggested = reasons.isEmpty && hint != null && data[hint.index]?.value != null && conditionHolds(hint, data);
  if (reasons.isNotEmpty) {
    return BranchCheck(transition: t, status: BranchStatus.locked, lockReasons: reasons, missingIndices: missing);
  }
  final hit = [for (final g in t.cautions) if (holds(g)) g];
  return BranchCheck(
    transition: t,
    status: hit.isEmpty ? BranchStatus.open : BranchStatus.caution,
    prepNotes: [for (final g in hit) if (g.prep != null) g.prep!],
    lowerConfidence: missing.isNotEmpty || hit.any((g) => g.lowerConfidence),
    missingIndices: missing,
    suggested: suggested,
  );
}

/// Sentence stating the benefit of switching crops, if the field has grown the same crop for several seasons (§5.3).
String? rotationHint(KnowledgeCatalog catalog, DailyIndices data, String crop) {
  final t = catalog.transition(crop, crop);
  final c = t?.rotationHint;
  if (c == null || !conditionHolds(c, data)) return null;
  return t!.rotationHintText;
}
