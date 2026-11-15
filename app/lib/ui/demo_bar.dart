import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../demo/event_days.dart';
import '../demo/scrubber.dart';
import '../l10n/app_localizations.dart';
import 'theme/tokens.dart';
import 'widgets/glass.dart';
import 'widgets/language_toggle.dart';

/// Space reserved at the top of tabs for the demo bar (one row of buttons and a slider, plus spacing).
const demoBarReserve = 64.0;

/// Delay after app launch before the demo autoplays, so viewers can see the first day.
const demoAutoStartDelay = Duration(seconds: 2);

/// Demo bar (demo mode only, §11.1): current day, drag to scrub, play and pause buttons.
/// Autoplays on launch; on event days shows the event name while paused.
class DemoBar extends ConsumerStatefulWidget {
  const DemoBar({super.key, this.autoStart = true});

  /// Disabled in tests to drive the scrubber manually.
  final bool autoStart;

  @override
  ConsumerState<DemoBar> createState() => _DemoBarState();
}

class _DemoBarState extends ConsumerState<DemoBar> {
  Timer? _start;
  bool _started = false;

  @override
  void dispose() {
    _start?.cancel();
    super.dispose();
  }

  void _autoStart(Scrubber s) {
    if (_started || !widget.autoStart) return;
    _started = true;
    _start = Timer(demoAutoStartDelay, s.play);
  }

  @override
  Widget build(BuildContext context) {
    final scrubber = ref.watch(scrubberProvider).value;
    if (scrubber == null) return const SizedBox.shrink();
    _autoStart(scrubber);
    final events = ref.watch(demoEventsProvider).value ?? const <DemoEvent>[];
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: scrubber,
      builder: (context, _) {
        final s = scrubber;
        final total = s.last.difference(s.first).inDays;
        final at = s.day.difference(s.first).inDays;
        final holding = s.holdingAt;
        final event = holding == null ? null : events.where((e) => e.day == holding).firstOrNull;
        return FrostedGlass(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('demo-play'),
                      tooltip: s.playing ? l.demoPause : l.demoPlay,
                      color: AppColors.lime,
                      icon: Icon(s.playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      onPressed: () {
                        _start?.cancel();
                        _started = true;
                        s.playing ? s.pause() : s.play();
                      },
                    ),
                    Flexible(
                      child: Text(
                        l.demoDate(s.day.day, s.day.month, s.day.year),
                        style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 3,
                          thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                          overlayShape: SliderComponentShape.noOverlay,
                          activeTrackColor: AppColors.lime,
                          inactiveTrackColor: AppColors.divider,
                          thumbColor: AppColors.lime,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Slider(
                            key: const ValueKey('demo-slider'),
                            value: at.toDouble(),
                            max: total.toDouble(),
                            onChangeStart: (_) {
                              _start?.cancel();
                              _started = true;
                              s.pause();
                            },
                            onChanged: (v) => s.seek(DateTime(s.first.year, s.first.month, s.first.day + v.round())),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const LanguageToggleButton(),
                  ],
                ),
                if (event != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 12, bottom: 4),
                    child: Text(
                      _eventText(l, event),
                      key: const ValueKey('demo-event'),
                      style: const TextStyle(color: AppColors.lime, fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

String _eventText(AppLocalizations l, DemoEvent e) => switch (e.kind) {
      DemoEventKind.decision => l.demoEventDecision,
      DemoEventKind.urgentDisease => l.demoEventDisease(e.names.join(', ')),
      DemoEventKind.task => l.demoEventTask(e.names.join(', ')),
    };
