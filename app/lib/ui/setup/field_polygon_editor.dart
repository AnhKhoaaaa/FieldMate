import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../theme/tokens.dart';
import 'field_polygon.dart';
import 'field_rect_editor.dart';

/// Editor layer for non-rectangular fields, overlaid on FlutterMap like FieldRectEditor:
/// - drag a round corner handle: only that corner moves;
/// - drag the + at an edge midpoint: adds a new corner there;
/// - long-press a corner: removes it (at least 3 corners remain);
/// - drag inside the shape: moves the whole shape.
class FieldPolygonEditor extends StatefulWidget {
  const FieldPolygonEditor({super.key, required this.camera, required this.polygon, required this.onChanged});

  final MapCamera camera;
  final FieldPolygon polygon;
  final ValueChanged<FieldPolygon> onChanged;

  @override
  State<FieldPolygonEditor> createState() => _FieldPolygonEditorState();
}

class _FieldPolygonEditorState extends State<FieldPolygonEditor> {
  Offset? _last;

  /// Corner being dragged. Dragging a + inserts the new corner here, then drags on like a normal corner.
  int? _dragging;

  Offset _px(LatLng p) => widget.camera.latLngToScreenOffset(p);
  LatLng _geo(Offset o) => widget.camera.screenOffsetToLatLng(o);
  Offset _here(Offset global) => (context.findRenderObject()! as RenderBox).globalToLocal(global);

  void _moveDragged(Offset global) {
    final i = _dragging;
    if (i != null) widget.onChanged(widget.polygon.moveVertex(i, _geo(_here(global))));
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.polygon.points.map(_px).toList();
    final mids = widget.polygon.edgeMids.map(_px).toList();
    const t = FieldRectEditor.touch;

    Widget dot(double size, {Widget? child}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.lime, width: 3),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 6)],
      ),
      child: child,
    );

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            key: const ValueKey('hinh'),
            onPanStart: (d) => _last = _here(d.globalPosition),
            onPanUpdate: (d) {
              final from = _last, to = _here(d.globalPosition);
              _last = to;
              if (from != null) widget.onChanged(widget.polygon.moveBy(_geo(from), _geo(to)));
            },
            onPanEnd: (_) => _last = null,
            child: CustomPaint(painter: _PolygonPainter(points), size: Size.infinite),
          ),
        ),
        // + at an edge midpoint: drag out to add a corner.
        for (final (i, m) in mids.indexed)
          Positioned(
            left: m.dx - t / 2,
            top: m.dy - t / 2,
            width: t,
            height: t,
            child: GestureDetector(
              key: ValueKey('them$i'),
              behavior: HitTestBehavior.opaque,
              onPanStart: (d) {
                widget.onChanged(widget.polygon.insertOnEdge(i, _geo(_here(d.globalPosition))));
                _dragging = i + 1;
              },
              onPanUpdate: (d) => _moveDragged(d.globalPosition),
              onPanEnd: (_) => _dragging = null,
              child: Center(
                child: Opacity(
                  opacity: 0.85,
                  child: dot(20, child: const Icon(Icons.add_rounded, size: 14, color: AppColors.textOnLight)),
                ),
              ),
            ),
          ),
        for (final (i, p) in points.indexed)
          Positioned(
            left: p.dx - t / 2,
            top: p.dy - t / 2,
            width: t,
            height: t,
            child: GestureDetector(
              key: ValueKey('goc$i'),
              behavior: HitTestBehavior.opaque,
              onPanStart: (_) => _dragging = i,
              onPanUpdate: (d) => _moveDragged(d.globalPosition),
              onPanEnd: (_) => _dragging = null,
              onLongPress: () => widget.onChanged(widget.polygon.removeVertex(i)),
              child: Center(child: dot(22)),
            ),
          ),
      ],
    );
  }
}

class _PolygonPainter extends CustomPainter {
  _PolygonPainter(this.points);

  final List<Offset> points;

  Path get _path => Path()..addPolygon(points, true);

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
  }

  /// Only take touches inside the shape; elsewhere goes to the map.
  @override
  bool? hitTest(Offset position) => _path.contains(position);

  @override
  bool shouldRepaint(_PolygonPainter old) => old.points != points;
}
