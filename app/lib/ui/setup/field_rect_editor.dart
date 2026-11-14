import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../theme/tokens.dart';
import 'field_rect.dart';

/// Layer overlaid on FlutterMap, same size as the map: draws the box and drag handles like resizing a shape
/// in Word. Touches on a handle or inside the box go to this layer; elsewhere they go to the map
/// (pan, zoom as usual). The parent must rebuild this layer when the map moves.
class FieldRectEditor extends StatefulWidget {
  const FieldRectEditor({super.key, required this.camera, required this.rect, required this.onChanged});

  final MapCamera camera;
  final FieldRect rect;
  final ValueChanged<FieldRect> onChanged;

  /// Handles are drawn small but have a 48 px hit area so large fingers still hit them.
  static const touch = 48.0;

  @override
  State<FieldRectEditor> createState() => _FieldRectEditorState();
}

class _FieldRectEditorState extends State<FieldRectEditor> {
  Offset? _last;

  Offset _px(LatLng p) => widget.camera.latLngToScreenOffset(p);
  LatLng _geo(Offset o) => widget.camera.screenOffsetToLatLng(o);

  /// Finger position in this layer's frame (same as the map's). Absolute position is used because handles
  /// move during the drag.
  Offset _here(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);

  @override
  Widget build(BuildContext context) {
    final rect = widget.rect;
    final corners = rect.corners.map(_px).toList();
    final mids = rect.edgeMids.map(_px).toList();
    final centerPx = _px(rect.center);
    // Rotate handle: 40 px beyond the top edge, along the direction from center to top edge.
    final up = mids[0] - centerPx;
    final upLen = up.distance;
    final rotatePx = upLen == 0 ? mids[0] - const Offset(0, 40) : mids[0] + up / upLen * 40;

    Widget handle(Offset at, double size, void Function(LatLng) onDrag, {Widget? child, String? key}) => Positioned(
      left: at.dx - FieldRectEditor.touch / 2,
      top: at.dy - FieldRectEditor.touch / 2,
      width: FieldRectEditor.touch,
      height: FieldRectEditor.touch,
      child: GestureDetector(
        key: key == null ? null : ValueKey(key),
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (d) => onDrag(_geo(_here(d.globalPosition))),
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.lime, width: 3),
              boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6)],
            ),
            child: child,
          ),
        ),
      ),
    );

    return Stack(
      children: [
        // Box and drag area to move the whole box: only takes touches inside the box.
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('khung'),
            onPanStart: (d) => _last = _here(d.globalPosition),
            onPanUpdate: (d) {
              final from = _last, to = _here(d.globalPosition);
              _last = to;
              if (from != null) widget.onChanged(widget.rect.moveBy(_geo(from), _geo(to)));
            },
            onPanEnd: (_) => _last = null,
            child: CustomPaint(painter: _RectPainter(corners, mids[0], rotatePx), size: Size.infinite),
          ),
        ),
        // Read widget.rect while dragging (not the rect captured at build) so each drag step uses the latest box.
        for (final (i, c) in corners.indexed) handle(c, 22, (p) => widget.onChanged(widget.rect.dragCorner(i, p)), key: 'goc$i'),
        for (final (i, m) in mids.indexed) handle(m, 16, (p) => widget.onChanged(widget.rect.dragEdge(i, p)), key: 'canh$i'),
        handle(
          rotatePx,
          30,
          (p) => widget.onChanged(widget.rect.rotateTo(p)),
          key: 'xoay',
          child: const Icon(Icons.rotate_right_rounded, size: 18, color: AppColors.textOnLight),
        ),
      ],
    );
  }
}

class _RectPainter extends CustomPainter {
  _RectPainter(this.corners, this.topMid, this.rotate);

  final List<Offset> corners;
  final Offset topMid;
  final Offset rotate;

  Path get _path => Path()..addPolygon(corners, true);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(_path, Paint()..color = AppColors.lime.withValues(alpha: 0.22));
    canvas.drawPath(
      _path,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    // Line from the top edge to the rotate handle.
    final d = rotate - topMid;
    final n = math.max(1, (d.distance / 6).floor());
    final dash = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5;
    for (var i = 0; i < n; i += 2) {
      canvas.drawLine(topMid + d * (i / n), topMid + d * (math.min(i + 1, n) / n), dash);
    }
  }

  /// Only take touches inside the box; elsewhere goes to the map.
  @override
  bool? hitTest(Offset position) => _path.contains(position);

  @override
  bool shouldRepaint(_RectPainter old) => old.corners != corners || old.rotate != rotate;
}
