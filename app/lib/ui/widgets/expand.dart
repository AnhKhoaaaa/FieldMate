import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Expand-in-place item: the main part always shows, tapping reveals details right below,
/// tapping again collapses. No separate button; tappable things inside (option buttons, underlined text)
/// still get their own taps first.
class TapToExpand extends StatefulWidget {
  const TapToExpand({super.key, required this.builder});

  /// Builds the item for the expanded or collapsed state.
  final Widget Function(BuildContext context, bool open) builder;

  @override
  State<TapToExpand> createState() => _TapToExpandState();
}

class _TapToExpandState extends State<TapToExpand> {
  bool _open = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    expanded: _open,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => _open = !_open),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        alignment: Alignment.topCenter,
        child: widget.builder(context, _open),
      ),
    ),
  );
}

/// Small chevron showing the item can expand; rotates up when expanded.
class ExpandHint extends StatelessWidget {
  const ExpandHint(this.open, {super.key});

  final bool open;

  @override
  Widget build(BuildContext context) => AnimatedRotation(
    turns: open ? 0.5 : 0,
    duration: const Duration(milliseconds: 200),
    child: const Icon(Icons.expand_more_rounded, size: 22, color: AppColors.textSecondary),
  );
}

/// Detail lines shown when expanded.
class ExpandDetails extends StatelessWidget {
  const ExpandDetails(this.lines, {super.key});

  final List<String> lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(s, style: AppText.label),
          ),
      ],
    ),
  );
}
