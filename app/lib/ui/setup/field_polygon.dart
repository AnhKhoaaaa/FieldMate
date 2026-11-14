import 'dart:math' as math;

import 'package:latlong2/latlong.dart' show LatLng;

import 'field_rect.dart';

/// Non-rectangular field (§8.10 of docs/03-thiet-ke/phong-cach-giao-dien.md): a polygon,
/// starting from the rectangle's 4 corners. Drag each corner on its own, add a corner mid-edge, remove a corner
/// (keep at least 3). Area is computed in a local metric plane around the center, accurate enough for fields a few hundred meters wide.
class FieldPolygon {
  const FieldPolygon(this.points);

  factory FieldPolygon.fromRect(FieldRect r) => FieldPolygon(r.corners);

  /// Corners in order around the field.
  final List<LatLng> points;

  static const minPoints = 3;

  LatLng get center => LatLng(
    points.map((p) => p.latitude).reduce((a, b) => a + b) / points.length,
    points.map((p) => p.longitude).reduce((a, b) => a + b) / points.length,
  );

  /// Midpoint of each edge: edge i joins corner i to corner i + 1.
  List<LatLng> get edgeMids => [
    for (var i = 0; i < points.length; i++)
      LatLng(
        (points[i].latitude + points[(i + 1) % points.length].latitude) / 2,
        (points[i].longitude + points[(i + 1) % points.length].longitude) / 2,
      ),
  ];

  /// Area (m²) by the shoelace formula.
  double get areaM2 {
    final c = center;
    final k = 111320 * math.cos(c.latitude * math.pi / 180);
    final xy = [for (final p in points) ((p.longitude - c.longitude) * k, (p.latitude - c.latitude) * 111320)];
    var twice = 0.0;
    for (var i = 0; i < xy.length; i++) {
      final a = xy[i], b = xy[(i + 1) % xy.length];
      twice += a.$1 * b.$2 - b.$1 * a.$2;
    }
    return twice.abs() / 2;
  }

  FieldPolygon moveVertex(int i, LatLng to) => FieldPolygon([...points]..[i] = to);

  /// Adds a new corner on edge [edge] (between corners edge and edge + 1), at [at].
  FieldPolygon insertOnEdge(int edge, LatLng at) => FieldPolygon([...points]..insert(edge + 1, at));

  /// Removes corner [i]; with only 3 corners left, nothing changes.
  FieldPolygon removeVertex(int i) => points.length <= minPoints ? this : FieldPolygon([...points]..removeAt(i));

  FieldPolygon moveBy(LatLng from, LatLng to) {
    final dLat = to.latitude - from.latitude, dLon = to.longitude - from.longitude;
    return FieldPolygon([for (final p in points) LatLng(p.latitude + dLat, p.longitude + dLon)]);
  }
}
