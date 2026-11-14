import 'dart:async';

import '../domain/update_engine.dart';
import 'services.dart';

/// Throttles widget refreshes (§11.1): at most once per [interval]. Calls piling up while waiting
/// keep only the latest and send it when the wait ends, so "refresh once more on release" comes for free.
///
/// Wraps the real widget in both modes, so the scrubber needs to know nothing about the widget and there is no
/// demo-only path (hard rule 6). The real app only refreshes a few times a day, so it is not slowed down.
class ThrottledWidgetBridge implements WidgetBridge {
  ThrottledWidgetBridge(this.inner, {this.interval = const Duration(milliseconds: 400)});

  final WidgetBridge inner;
  final Duration interval;

  Timer? _cooldown;
  DayResult? _pending;

  @override
  Future<void> update(DayResult result) async {
    if (_cooldown != null) {
      _pending = result;
      return;
    }
    _cooldown = Timer(interval, _onCooldownEnd);
    await inner.update(result);
  }

  void _onCooldownEnd() {
    final next = _pending;
    _pending = null;
    if (next == null) {
      _cooldown = null;
      return;
    }
    _cooldown = Timer(interval, _onCooldownEnd);
    unawaited(inner.update(next));
  }
}
