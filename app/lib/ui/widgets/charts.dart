import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

enum CompareStyle { line, bars }

/// Weekly chart: this season (lime) next to normal years (dashed white line or white tick),
/// per §8.4 of docs/03-thiet-ke/phong-cach-giao-dien.md. Tapping a week calls
/// [readout] to draw the readout line below.
class CompareChart extends StatefulWidget {
  const CompareChart({
    super.key,
    required this.thisSeason,
    required this.normal,
    required this.style,
    required this.readout,
    this.maxY,
    this.height = 170,
    this.unit,
    this.thisLabel,
    this.normalLabel,
  });

  /// Value per week; null is a week without data.
  final List<num?> thisSeason;
  final List<num?> normal;
  final CompareStyle style;
  final Widget Function(int week) readout;
  final double? maxY;
  final double height;

  /// Unit shown in the top-left corner, e.g. "mm/tuần" (like the HTML demo).
  final String? unit;

  /// Labels at the end of the this-season and normal-year lines (line charts).
  final String? thisLabel;
  final String? normalLabel;

  @override
  State<CompareChart> createState() => _CompareChartState();
}

class _CompareChartState extends State<CompareChart> {
  int? _picked;

  int get _weeks => math.max(widget.thisSeason.length, widget.normal.length);

  int get _lastWithData {
    for (var i = widget.thisSeason.length - 1; i >= 0; i--) {
      if (widget.thisSeason[i] != null) return i;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final week = _picked ?? _lastWithData;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, box) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) {
              if (_weeks == 0) return;
              final w = ((d.localPosition.dx - _ChartPainter.left) / (box.maxWidth - _ChartPainter.left) * _weeks).floor();
              setState(() => _picked = w.clamp(0, _weeks - 1));
            },
            child: CustomPaint(
              size: Size(box.maxWidth, widget.height),
              painter: _ChartPainter(
                thisSeason: widget.thisSeason,
                normal: widget.normal,
                style: widget.style,
                weeks: _weeks,
                picked: week,
                maxY: widget.maxY,
                unit: widget.unit,
                thisLabel: widget.thisLabel,
                normalLabel: widget.normalLabel,
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_weeks > 0) widget.readout(week),
      ],
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.thisSeason,
    required this.normal,
    required this.style,
    required this.weeks,
    required this.picked,
    this.maxY,
    this.unit,
    this.thisLabel,
    this.normalLabel,
  });

  static const left = 36.0;
  static const top = 18.0;
  static const bottom = 20.0;

  final List<num?> thisSeason;
  final List<num?> normal;
  final CompareStyle style;
  final int weeks;
  final int picked;
  final double? maxY;
  final String? unit;
  final String? thisLabel;
  final String? normalLabel;

  @override
  void paint(Canvas canvas, Size size) {
    if (weeks == 0) return;
    final all = [...thisSeason, ...normal].whereType<num>().map((v) => v.toDouble());
    // Axis rounded up to a nice step (1, 2, 5 × 10ⁿ) so the mid gridline is a round number, not something like 339.
    final top = maxY ?? _niceCeil(math.max(1.0, (all.isEmpty ? 1.0 : all.reduce(math.max)) * 1.1));
    final h = size.height - bottom, w = size.width - left;
    double x(int i) => left + (i + 0.5) / weeks * w;
    double y(num v) => h - (v / top).clamp(0, 1) * (h - _ChartPainter.top);
    final label = TextStyle(fontFamily: appFont, fontSize: 11, color: AppColors.textMuted);
    final strong = TextStyle(fontFamily: appFont, fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.lime);
    final soft = TextStyle(fontFamily: appFont, fontSize: 12, color: Colors.white.withValues(alpha: 0.85));
    if (unit != null) _text(canvas, unit!, const Offset(0, 0), label);

    // Horizontal grid and axis labels.
    final grid = Paint()
      ..color = AppColors.divider
      ..strokeWidth = 1;
    for (final v in [0.0, top / 2]) {
      canvas.drawLine(Offset(left, y(v)), Offset(size.width, y(v)), grid);
      _text(canvas, _fmt(v), Offset(0, y(v) - 7), label);
    }
    // Week labels: first, middle, last.
    for (final i in {0, weeks ~/ 2, weeks - 1}) {
      _text(canvas, 'T${i + 1}', Offset(x(i) - 8, h + 4), label);
    }
    // Marker for the selected week.
    canvas.drawLine(Offset(x(picked), 0), Offset(x(picked), h), Paint()..color = const Color(0x40FFFFFF));

    final limePaint = Paint()..color = AppColors.lime;
    if (style == CompareStyle.bars) {
      final bw = math.max(4.0, w / weeks - 6);
      for (var i = 0; i < thisSeason.length; i++) {
        final v = thisSeason[i];
        if (v == null) continue;
        final r = RRect.fromRectAndCorners(
          Rect.fromLTRB(x(i) - bw / 2, y(v), x(i) + bw / 2, h),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
        );
        canvas.drawRRect(r, limePaint..color = i == picked ? AppColors.lime : AppColors.lime.withValues(alpha: 0.7));
      }
      final mark = Paint()
        ..color = Colors.white
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round;
      for (var i = 0; i < normal.length; i++) {
        final v = normal[i];
        if (v != null) canvas.drawLine(Offset(x(i) - bw / 2 - 2, y(v)), Offset(x(i) + bw / 2 + 2, y(v)), mark);
      }
    } else {
      _dashedPath(canvas, [
        for (var i = 0; i < normal.length; i++)
          if (normal[i] != null) Offset(x(i), y(normal[i]!)),
      ]);
      final pts = [
        for (var i = 0; i < thisSeason.length; i++)
          if (thisSeason[i] != null) Offset(x(i), y(thisSeason[i]!)),
      ];
      if (pts.length > 1) {
        final path = Path()..moveTo(pts.first.dx, pts.first.dy);
        for (final p in pts.skip(1)) {
          path.lineTo(p.dx, p.dy);
        }
        canvas.drawPath(
          path,
          Paint()
            ..color = AppColors.lime
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3
            ..strokeJoin = StrokeJoin.round,
        );
      }
      final normalPts = [
        for (var i = 0; i < normal.length; i++)
          if (normal[i] != null) Offset(x(i), y(normal[i]!)),
      ];
      // Labels at the line ends, like the HTML demo: "vụ này" next to the last point, "mọi năm" at the end of the dashed line.
      // The higher line gets its label above, the lower one below, so the two never overlap.
      if (pts.isNotEmpty && normalPts.isNotEmpty) {
        final thisHigher = pts.last.dy <= normalPts.last.dy;
        final upper = thisHigher ? pts.last : normalPts.last;
        final lower = thisHigher ? normalPts.last : pts.last;
        final upLabel = thisHigher ? thisLabel : normalLabel;
        final downLabel = thisHigher ? normalLabel : thisLabel;
        if (upLabel != null) _textEnd(canvas, upLabel, upper + const Offset(-12, -26), thisHigher ? strong : soft, size.width);
        if (downLabel != null) {
          _textEnd(canvas, downLabel, Offset(lower.dx - 12, math.max(lower.dy, upper.dy) + 10), thisHigher ? soft : strong, size.width);
        }
      } else if (thisLabel != null && pts.isNotEmpty) {
        _textEnd(canvas, thisLabel!, pts.last + const Offset(-12, -26), strong, size.width);
      }
      if (pts.isNotEmpty) {
        canvas.drawCircle(pts.last, 6, Paint()..color = AppColors.lime);
        canvas.drawCircle(
          pts.last,
          6,
          Paint()
            ..color = AppColors.bgMid
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
  }

  void _dashedPath(Canvas canvas, List<Offset> pts) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..strokeWidth = 2;
    for (var i = 0; i + 1 < pts.length; i++) {
      final a = pts[i], b = pts[i + 1];
      final len = (b - a).distance;
      for (var t = 0.0; t < len; t += 9) {
        canvas.drawLine(Offset.lerp(a, b, t / len)!, Offset.lerp(a, b, math.min(1, (t + 5) / len))!, paint);
      }
    }
  }

  static double _niceCeil(double v) {
    final p = math.pow(10, (math.log(v) / math.ln10).floor()).toDouble();
    for (final m in [1.0, 2.0, 5.0, 10.0]) {
      if (m * p >= v) return m * p;
    }
    return 10 * p;
  }

  String _fmt(double v) =>
      v >= 10 ? v.round().toString() : v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1).replaceAll('.', ',');

  /// Draws text ending at [at] (right-aligned), never overflowing the frame.
  void _textEnd(Canvas canvas, String s, Offset at, TextStyle style, double maxX) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = (at.dx - tp.width).clamp(left, maxX - tp.width);
    tp.paint(canvas, Offset(dx, at.dy));
  }

  void _text(Canvas canvas, String s, Offset at, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  bool shouldRepaint(_ChartPainter old) =>
      old.picked != picked || old.thisSeason != thisSeason || old.normal != normal || old.style != style;
}

/// Small legend under the chart: color swatch + text.
class LegendDot extends StatelessWidget {
  const LegendDot({super.key, required this.color, required this.label, this.dashed = false});

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 14,
        height: dashed ? 2 : 8,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 6),
      // Flexible: a long label (larger text, English) wraps under the swatch line instead of overflowing.
      Flexible(child: Text(label, style: AppText.caption.copyWith(color: AppColors.text))),
    ],
  );
}
