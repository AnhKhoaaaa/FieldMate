import '../data/decision_store.dart';
import '../data/models.dart';
import 'crop_guess.dart';

/// Re-checks the crop the farmer picked at the decision milestone once the new season starts (idea doc §3.4, §8.2).
/// The app already knows the expected crop, so it does not guess from scratch: it only looks for the expected signs.
enum PlanState {
  /// Too early: not yet near the expected sowing date.
  waiting,

  /// Signs match the picked crop.
  matches,

  /// Signs look like another crop: rice without flooding, or an upland crop with a flooded field.
  differs,

  /// Past the expected sowing date and the satellite has seen nothing.
  notSeen,
}

class PlanCheck {
  const PlanCheck(this.plan, this.state, {this.seenOn});

  final DecisionRecord plan;
  final PlanState state;

  /// Date the satellite saw the sign (flooding, green-up).
  final DateTime? seenOn;

  bool get plannedRice => plan.crop == 'lua';
}

/// Compares the picked crop [plan] with what the satellite saw up to [today]. Null when there is no pick, the picked
/// season has not started (still in the previous season), or the picked season has been harvested.
PlanCheck? checkPlannedCrop(
  DecisionRecord? plan,
  DailyIndices? data,
  DateTime today, {
  required int earlyDays,
  required int lateDays,
}) {
  if (plan == null || today.isBefore(plan.harvestOn) || today.isAfter(plan.harvest)) return null;
  final from = DateTime(plan.sow.year, plan.sow.month, plan.sow.day - earlyDays);
  bool inWindow(DateTime d) => !d.isBefore(from) && !d.isAfter(today);
  DateTime? first(String type) {
    final dates = [for (final e in data?.seasonEvents ?? const <SeasonEvent>[]) if (e.type == type && inWindow(e.date)) e.date]..sort();
    return dates.firstOrNull;
  }

  final flooded = first('flooded');
  final greenUp = first('green_up');
  final upland = cropGuessOf(data).upland;
  final late = today.isAfter(DateTime(plan.sow.year, plan.sow.month, plan.sow.day + lateDays));
  final waitingOrNotSeen = late ? PlanState.notSeen : PlanState.waiting;

  if (plan.crop == 'lua') {
    if (flooded != null) return PlanCheck(plan, PlanState.matches, seenOn: flooded);
    if (upland) return PlanCheck(plan, PlanState.differs, seenOn: greenUp);
    // Crop is up but no flooding seen past the deadline: does not look like paddy rice.
    if (late && greenUp != null) return PlanCheck(plan, PlanState.differs, seenOn: greenUp);
    return PlanCheck(plan, waitingOrNotSeen);
  }
  // Upland crop (mung bean, corn): field not flooded, crop is up.
  if (flooded != null) return PlanCheck(plan, PlanState.differs, seenOn: flooded);
  if (upland || greenUp != null) return PlanCheck(plan, PlanState.matches, seenOn: greenUp);
  return PlanCheck(plan, waitingOrNotSeen);
}
