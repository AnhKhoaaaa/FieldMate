import 'dart:async';

import '../domain/update_engine.dart';
import 'services.dart';

/// Posts notifications "latest only": if a new day arrives while a post is in flight, keep only the newest day
/// and post it once the current post finishes. The last call is always posted.
///
/// Needed for the demo scrubber (2 days every 110 ms): each post is several calls into Android, slower than
/// the tick, so posting every day would queue up and screens would lag by dozens of days. The real app only
/// posts a few times a day, so nothing changes. Wraps both modes (hard rule 6), like the widget.
class LatestOnlyNotificationService implements NotificationService {
  LatestOnlyNotificationService(this.inner);

  final NotificationService inner;

  Future<void>? _running;
  DayResult? _pending;

  @override
  Future<void> publish(DayResult result) {
    if (_running != null) {
      _pending = result;
      return _running!;
    }
    return _running = _drain(result);
  }

  Future<void> _drain(DayResult first) async {
    DayResult? next = first;
    try {
      while (next != null) {
        final now = next;
        _pending = null;
        await inner.publish(now);
        next = _pending;
      }
    } finally {
      _running = null;
    }
  }
}
