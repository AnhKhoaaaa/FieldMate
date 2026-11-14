import '../data/choice_store.dart';
import '../data/models.dart';
import '../knowledge/catalog.dart';

/// Satellite self-check result for a task, per the table in §8.3.
enum CheckOutcome {
  /// Picked an option and the satellite sees signs of exactly that option.
  daLamChac,

  /// Picked "skip" or nothing, but the satellite sees signs it was done.
  daLamTheoVeTinh,

  /// Picked an option, but the satellite sees signs of a different option.
  khacLuaChon,

  /// Picked an option, imagery covers the whole window and shows no sign. Low confidence,
  /// not used for calibration this time.
  chuaKhop,

  /// Picked "skip", imagery covers the whole window, no sign seen.
  khongLamChac,

  /// No pick, imagery covers the whole window, no sign seen. Recorded as "unclear" (§8.1).
  chuaRo,

  /// Imagery does not cover the whole window yet (clouds, next pass not due). Never treated as "not done".
  chuaKiem,

  /// The picked option cannot be checked directly by satellite, e.g. fertilizing (§8.2).
  khongKiemDuoc,
}

class CheckResult {
  const CheckResult(this.outcome, {this.evidence});

  final CheckOutcome outcome;

  /// Season event used as evidence, if the satellite saw one.
  final SeasonEvent? evidence;
}

/// Imagery source used to know how far the satellite has seen (key in data_as_of).
const satelliteSources = ['hls', 'sentinel1_rtc'];

const _defaultWindowDays = 7;

/// Compares the picked option with the season events in [data]. [taskDay] is the day the app proposed the task;
/// the check window starts from the pick date (if any) or from [taskDay].
/// Uses data up to [today] only (no-lookahead rule).
CheckResult checkChoice({
  required TaskTemplate task,
  required Choice? choice,
  required DateTime taskDay,
  required DailyIndices data,
  required DateTime today,
}) {
  final chosen = choice == null ? null : task.options.where((o) => o.id == choice.optionId).firstOrNull;
  if (chosen != null && !chosen.isSkip && !chosen.isCheckable) {
    return const CheckResult(CheckOutcome.khongKiemDuoc);
  }

  final start = _day(choice?.chosenOn ?? taskDay);
  final within = chosen?.checkWithinDays ??
      task.options.map((o) => o.checkWithinDays ?? 0).fold<int>(0, (a, b) => a > b ? a : b);
  // Adds calendar days, not 24 hours: in time zones with DST, adding hours can shift by a day.
  final end = DateTime(start.year, start.month, start.day + (within > 0 ? within : _defaultWindowDays));
  final until = _day(today).isBefore(end) ? _day(today) : end;

  final taskEvents = {for (final o in task.options) if (o.checkEvent != null) o.checkEvent!};
  final signs = data.seasonEvents
      .where((e) => !_day(e.date).isBefore(start) && !_day(e.date).isAfter(until) && taskEvents.contains(e.type))
      .toList();

  if (chosen != null && chosen.isCheckable) {
    final own = signs.where((e) => e.type == chosen.checkEvent).firstOrNull;
    if (own != null) return CheckResult(CheckOutcome.daLamChac, evidence: own);
    if (signs.isNotEmpty) return CheckResult(CheckOutcome.khacLuaChon, evidence: signs.first);
  } else if (signs.isNotEmpty) {
    return CheckResult(CheckOutcome.daLamTheoVeTinh, evidence: signs.first);
  }

  final seenUntil = _latestSatelliteDate(data);
  final covered = seenUntil != null && !_day(seenUntil).isBefore(end) && !_day(today).isBefore(end);
  if (!covered) return const CheckResult(CheckOutcome.chuaKiem);
  if (chosen == null) return const CheckResult(CheckOutcome.chuaRo);
  return CheckResult(chosen.isSkip ? CheckOutcome.khongLamChac : CheckOutcome.chuaKhop);
}

DateTime? _latestSatelliteDate(DailyIndices data) {
  DateTime? latest;
  for (final key in satelliteSources) {
    final d = data.dataAsOf[key];
    if (d != null && (latest == null || d.isAfter(latest))) latest = d;
  }
  return latest;
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
