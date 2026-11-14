import 'dart:math' as math;

import 'package:latlong2/latlong.dart' show LatLng;

/// Field picking rectangle (§8.10 of docs/03-thiet-ke/phong-cach-giao-dien.md):
/// center, width, length (meters) and rotation. All drags are computed in a local metric plane around the center
/// (x east, y north), accurate enough for fields a few hundred meters wide.
class FieldRect {
  const FieldRect({required this.center, required this.width, required this.height, this.angle = 0});

  /// New box when tapping the map: square, about 1 công (1,000 m²) [unverified: reasonable default size].
  factory FieldRect.initial(LatLng at) => FieldRect(center: at, width: 32, height: 32);

  final LatLng center;

  /// Side along the u axis (east when angle = 0), meters.
  final double width;

  /// Side along the v axis (north when angle = 0), meters.
  final double height;

  /// Counter-clockwise rotation, radians.
  final double angle;

  /// Smallest side allowed while dragging, so the box never flips or vanishes.
  static const minSide = 5.0;

  double get areaM2 => width * height;

  (double, double) get _u => (math.cos(angle), math.sin(angle));
  (double, double) get _v => (-math.sin(angle), math.cos(angle));

  /// 4 corners clockwise, starting top-left (when angle = 0).
  List<LatLng> get corners => [
    for (final (su, sv) in const [(-1, 1), (1, 1), (1, -1), (-1, -1)]) _at(su * width / 2, sv * height / 2),
  ];

  /// Midpoints of the 4 edges: top, right, bottom, left.
  List<LatLng> get edgeMids => [_at(0, height / 2), _at(width / 2, 0), _at(0, -height / 2), _at(-width / 2, 0)];

  /// Drags corner [i]; the opposite corner stays fixed.
  FieldRect dragCorner(int i, LatLng to) {
    final opp = _local(corners[(i + 2) % 4]);
    final p = _local(to);
    final d = (p.$1 - opp.$1, p.$2 - opp.$2);
    final du = _dot(d, _u), dv = _dot(d, _v);
    final w = math.max(minSide, du.abs()), h = math.max(minSide, dv.abs());
    final su = du.isNegative ? -1.0 : 1.0, sv = dv.isNegative ? -1.0 : 1.0;
    final cu = su * w / 2, cv = sv * h / 2;
    return FieldRect(
      center: _fromLocal(opp.$1 + cu * _u.$1 + cv * _v.$1, opp.$2 + cu * _u.$2 + cv * _v.$2),
      width: w,
      height: h,
      angle: angle,
    );
  }

  /// Drags the midpoint of edge [e] (0 top, 1 right, 2 bottom, 3 left); the opposite edge stays fixed.
  FieldRect dragEdge(int e, LatLng to) {
    final p = _local(to);
    final alongV = e.isEven;
    final axis = alongV ? _v : _u;
    final half = alongV ? height / 2 : width / 2;
    final fixed = (e == 0 || e == 1) ? -half : half;
    final moving = _dot(p, axis);
    final size = math.max(minSide, (moving - fixed).abs());
    final sign = (moving - fixed).isNegative ? -1.0 : 1.0;
    final mid = fixed + sign * size / 2;
    final c = _fromLocal(mid * axis.$1, mid * axis.$2);
    return alongV
        ? FieldRect(center: c, width: width, height: size, angle: angle)
        : FieldRect(center: c, width: size, height: height, angle: angle);
  }

  /// Rotates so the top edge faces point [to] (the rotate handle sits above the top edge).
  FieldRect rotateTo(LatLng to) {
    final p = _local(to);
    if (p.$1 == 0 && p.$2 == 0) return this;
    return FieldRect(center: center, width: width, height: height, angle: math.atan2(p.$2, p.$1) - math.pi / 2);
  }

  /// Moves the whole box by the drag from [from] to [to].
  FieldRect moveBy(LatLng from, LatLng to) => FieldRect(
    center: LatLng(center.latitude + to.latitude - from.latitude, center.longitude + to.longitude - from.longitude),
    width: width,
    height: height,
    angle: angle,
  );

  static double _dot((double, double) a, (double, double) b) => a.$1 * b.$1 + a.$2 * b.$2;

  static const _mPerDegLat = 111320.0;
  double get _mPerDegLon => _mPerDegLat * math.cos(center.latitude * math.pi / 180);

  (double, double) _local(LatLng p) =>
      ((p.longitude - center.longitude) * _mPerDegLon, (p.latitude - center.latitude) * _mPerDegLat);

  LatLng _fromLocal(double x, double y) => LatLng(center.latitude + y / _mPerDegLat, center.longitude + x / _mPerDegLon);

  /// Point at coordinates (a, b) along the box's (u, v) axes.
  LatLng _at(double a, double b) => _fromLocal(a * _u.$1 + b * _v.$1, a * _u.$2 + b * _v.$2);
}
