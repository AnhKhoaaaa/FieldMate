/// Single source of dates for the engine (shared clock, §11.1).
/// Nothing else in the app may call DateTime.now() to compute tasks.
abstract interface class AppClock {
  DateTime today();
}

/// Real mode: today in Vietnam time, not the device time zone (emulators often use UTC,
/// where 0–7 a.m. in Vietnam is still yesterday). Vietnam has no daylight saving time,
/// so a fixed UTC+7 offset is used.
class SystemClock implements AppClock {
  const SystemClock({this.utcOffset = const Duration(hours: 7)});

  final Duration utcOffset;

  @override
  DateTime today() {
    final now = DateTime.now().toUtc().add(utcOffset);
    return DateTime(now.year, now.month, now.day);
  }
}

/// Calendar days from [a] to [b]. Computed in UTC so device DST cannot shift it by a day.
int daysBetween(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

/// Demo and tests: the day selected on the scrubber.
class FixedClock implements AppClock {
  FixedClock(DateTime day) : _day = DateTime(day.year, day.month, day.day);

  DateTime _day;

  set day(DateTime d) => _day = DateTime(d.year, d.month, d.day);

  @override
  DateTime today() => _day;
}
