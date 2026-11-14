import 'package:flutter/material.dart';

/// Thin line icons from the HTML demo (24 × 24 box, 1.8 stroke, round caps),
/// redrawn with Path to avoid adding an SVG package.
enum LineIconKind {
  /// Season Map: a line with two markers and an arrow.
  flow,

  /// Crop Condition: bars and a rising line.
  chart,

  /// Soil Ledger: a seedling on the ground.
  soil,

  /// 3 plans: one stem forking into two branches.
  fork,
}

class LineIcon extends StatelessWidget {
  const LineIcon(this.kind, {super.key, this.size = 24, this.color});

  final LineIconKind kind;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(painter: _LineIconPainter(kind, color ?? IconTheme.of(context).color ?? Colors.white)),
  );
}

class _LineIconPainter extends CustomPainter {
  _LineIconPainter(this.kind, this.color);

  final LineIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final p = Path();
    switch (kind) {
      case LineIconKind.flow:
        // M3 12h18 · two circles at 7 and 14 · arrow M18 8l3 4-3 4
        p
          ..moveTo(3, 12)
          ..lineTo(21, 12)
          ..addOval(Rect.fromCircle(center: const Offset(7, 12), radius: 2))
          ..addOval(Rect.fromCircle(center: const Offset(14, 12), radius: 2))
          ..moveTo(18, 8)
          ..lineTo(21, 12)
          ..lineTo(18, 16);
      case LineIconKind.chart:
        // M3 20h18 · bars M6 20v-6 M11 20V8 M16 20v-9 · line M21 4l-6 5-4-3-6 5
        p
          ..moveTo(3, 20)
          ..lineTo(21, 20)
          ..moveTo(6, 20)
          ..lineTo(6, 14)
          ..moveTo(11, 20)
          ..lineTo(11, 8)
          ..moveTo(16, 20)
          ..lineTo(16, 11)
          ..moveTo(21, 4)
          ..lineTo(15, 9)
          ..lineTo(11, 6)
          ..lineTo(5, 11);
      case LineIconKind.soil:
        // M3 16h18 · M5 20h14 · stem M12 16V7 · two leaves
        p
          ..moveTo(3, 16)
          ..lineTo(21, 16)
          ..moveTo(5, 20)
          ..lineTo(19, 20)
          ..moveTo(12, 16)
          ..lineTo(12, 7)
          ..moveTo(12, 9)
          ..cubicTo(9, 9, 8, 7, 8, 5)
          ..cubicTo(11, 5, 12, 7, 12, 9)
          ..close()
          ..moveTo(12, 11)
          ..cubicTo(15, 11, 16, 9, 16, 7)
          ..cubicTo(13, 7, 12, 9, 12, 11)
          ..close();
      case LineIconKind.fork:
        // M6 3v6a6 6 0 0 0 12 0V3 · M12 15v6
        p
          ..moveTo(6, 3)
          ..lineTo(6, 9)
          ..arcToPoint(const Offset(18, 9), radius: const Radius.circular(6), clockwise: false)
          ..lineTo(18, 3)
          ..moveTo(12, 15)
          ..lineTo(12, 21);
    }
    canvas.drawPath(p, paint);
  }

  @override
  bool shouldRepaint(_LineIconPainter old) => old.kind != kind || old.color != color;
}
