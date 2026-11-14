import 'dart:async';

import 'package:flutter/foundation.dart';

/// Scrubber tick. Runtime uses [PeriodicTicker]; tests use a fake tick and do not wait on real time.
abstract interface class Ticker {
  void start(void Function() onTick);
  void stop();
}

class PeriodicTicker implements Ticker {
  PeriodicTicker(this.interval);

  final Duration interval;
  Timer? _timer;

  @override
  void start(void Function() onTick) {
    _timer?.cancel();
    _timer = Timer.periodic(interval, (_) => onTick());
  }

  @override
  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Simulated days per tick. At 1 day per second a year takes about 6 minutes, too long for a video
/// (§11.1), so there are faster speeds. These are provisional values, to be finalized with the UI (`app-ui-thanh-tua`).
const scrubSpeeds = [1, 3, 7];

/// Interval between ticks while playing [provisional].
const scrubInterval = Duration(milliseconds: 500);

/// Autoplay demo: covers 366 days in about 20 seconds, excluding pauses.
/// 2 days per tick, 110 ms per tick: 183 ticks × 110 ms ≈ 20 seconds. Two days per tick never skips
/// an event: a tick that passes an event day stops exactly on that day.
const autoPlayDaysPerTick = 2;
const autoPlayInterval = Duration(milliseconds: 110);

/// How long to pause on each event day before playing on.
const eventHold = Duration(seconds: 5);

/// One-shot timer for the event pause. Runtime uses [TimerDelay]; tests use a fake.
abstract interface class Delay {
  void after(Duration duration, void Function() action);
  void cancel();
}

class TimerDelay implements Delay {
  Timer? _timer;

  @override
  void after(Duration duration, void Function() action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }

  @override
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

/// 365-day scrubber logic (§11.1): play, pause, seek to a day, pick speed, auto-pause on event days.
///
/// The scrubber computes nothing itself. On each day change it only calls [onDay], i.e. sets the demo day;
/// the shared clock follows and the app calls the same shared update function as real mode (hard rule 6).
///
/// With [hold]: pause for [hold] on an event day, then play on (autoplay). Without it: stop.
/// Notifies the UI whenever the day or state changes ([ChangeNotifier]).
class Scrubber extends ChangeNotifier {
  Scrubber({
    required DateTime first,
    required DateTime last,
    required this.onDay,
    required this.ticker,
    Iterable<DateTime> eventDays = const [],
    DateTime? day,
    this.hold,
    Delay? delay,
  })  : first = _dateOnly(first),
        last = _dateOnly(last),
        _delay = delay ?? TimerDelay() {
    if (this.last.isBefore(this.first)) throw ArgumentError('Ngày cuối phải sau ngày đầu');
    this.eventDays = eventDays;
    _day = _clamp(day ?? first);
  }

  final DateTime first;
  final DateTime last;
  final void Function(DateTime day) onDay;
  final Ticker ticker;

  /// How long to pause on an event day before playing on; null stops.
  final Duration? hold;
  final Delay _delay;

  late DateTime _day;
  DateTime? _holding;
  List<DateTime> _events = const [];
  bool _playing = false;
  int _speed = scrubSpeeds.first;

  /// Currently selected day.
  DateTime get day => _day;
  bool get playing => _playing;

  /// Event day currently paused on, or null.
  DateTime? get holdingAt => _holding;

  /// Simulated days per tick.
  int get speed => _speed;
  set speed(int days) {
    if (days < 1) throw ArgumentError.value(days, 'speed', 'phải từ 1 ngày mỗi nhịp');
    _speed = days;
    notifyListeners();
  }

  /// Days to auto-pause on while playing: decision milestone, urgent task, disease alert (see `event_days.dart`).
  List<DateTime> get eventDays => _events;
  set eventDays(Iterable<DateTime> days) => _events = List.unmodifiable([for (final d in days) _dateOnly(d)]..sort());

  /// First event day after the selected day, or null.
  DateTime? get nextEvent => _events.where((e) => e.isAfter(_day)).firstOrNull;

  void play() {
    if (_playing || !_day.isBefore(last)) return;
    _playing = true;
    ticker.start(_tick);
    notifyListeners();
  }

  void pause() {
    if (!_playing) return;
    _playing = false;
    _holding = null;
    _delay.cancel();
    ticker.stop();
    notifyListeners();
  }

  /// Jump straight to [day]. Does not stop at event days in between.
  void seek(DateTime day) => _go(_clamp(day));

  void seekNextEvent() {
    final e = nextEvent;
    if (e != null) seek(e);
  }

  @override
  void dispose() {
    pause();
    super.dispose();
  }

  void _tick() {
    if (!_playing || _holding != null) return;
    var next = _clamp(DateTime(_day.year, _day.month, _day.day + _speed));
    final end = !next.isBefore(last);
    final e = nextEvent;
    final atEvent = e != null && !e.isAfter(next);
    if (atEvent) next = e;
    _go(next);
    if (atEvent && hold != null && next.isBefore(last)) {
      _holdThenResume(next);
    } else if (atEvent || end) {
      pause();
    }
  }

  void _holdThenResume(DateTime at) {
    ticker.stop();
    _holding = at;
    notifyListeners();
    _delay.after(hold!, () {
      if (!_playing || _holding != at) return;
      _holding = null;
      ticker.start(_tick);
      notifyListeners();
    });
  }

  void _go(DateTime d) {
    if (d == _day) return;
    _day = d;
    onDay(d);
    notifyListeners();
  }

  DateTime _clamp(DateTime d) {
    final x = _dateOnly(d);
    return x.isBefore(first) ? first : (x.isAfter(last) ? last : x);
  }
}

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
