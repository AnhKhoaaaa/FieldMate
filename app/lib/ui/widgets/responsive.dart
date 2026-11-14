import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';

/// Layout widths for wide screens (the web build on laptops). Phones are narrower than every value here,
/// so they keep the original layout unchanged.
abstract final class AppWidth {
  /// Readable column for tabs, cards and setup steps.
  static const content = 720.0;

  /// From this width the 3 plans sit side by side as 3 columns.
  static const planColumns = 1100.0;

  /// Max width of the 3-column plan comparison.
  static const plans = 1280.0;
}

/// Horizontal padding that keeps content within [maxWidth], centered; never less than the phone gutter.
double sideInset(BuildContext context, {double maxWidth = AppWidth.content}) =>
    math.max(AppSpace.gutter, (MediaQuery.sizeOf(context).width - maxWidth) / 2 + AppSpace.gutter);

/// Centers [child] in a column at most [maxWidth] wide, using the full height.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, this.maxWidth = AppWidth.content, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}
