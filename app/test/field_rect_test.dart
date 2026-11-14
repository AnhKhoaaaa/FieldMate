import 'dart:math' as math;

import 'package:app/ui/setup/field_rect.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart' show LatLng;

const _c = LatLng(10.03111, 105.76849);

/// Distance in meters, accurate enough over a few hundred meters.
double _m(LatLng a, LatLng b) {
  final dy = (a.latitude - b.latitude) * 111320;
  final dx = (a.longitude - b.longitude) * 111320 * math.cos(_c.latitude * math.pi / 180);
  return math.sqrt(dx * dx + dy * dy);
}

void main() {
  test('khung mới khoảng 1 công, 4 góc cách tâm bằng nửa đường chéo', () {
    final r = FieldRect.initial(_c);
    expect(r.areaM2, closeTo(1000, 30));
    expect(r.corners, hasLength(4));
    for (final c in r.corners) {
      expect(_m(c, _c), closeTo(math.sqrt(2) * 16, 0.1));
    }
  });

  test('kéo góc: góc đối diện đứng yên, diện tích đổi theo', () {
    const r = FieldRect(center: _c, width: 40, height: 20);
    final opposite = r.corners[3];
    // Drag the top-right corner 10 m further east and 10 m further north.
    final to = LatLng(r.corners[1].latitude + 10 / 111320, r.corners[1].longitude + 10 / (111320 * math.cos(_c.latitude * math.pi / 180)));
    final moved = r.dragCorner(1, to);
    expect(_m(moved.corners[3], opposite), lessThan(0.01));
    expect(moved.width, closeTo(50, 0.05));
    expect(moved.height, closeTo(30, 0.05));
  });

  test('kéo giữa cạnh: chỉ đổi một chiều, cạnh đối diện đứng yên', () {
    const r = FieldRect(center: _c, width: 40, height: 20);
    final bottomLeft = r.corners[3], bottomRight = r.corners[2];
    final to = LatLng(r.edgeMids[0].latitude + 15 / 111320, r.edgeMids[0].longitude);
    final moved = r.dragEdge(0, to);
    expect(moved.width, closeTo(40, 0.01));
    expect(moved.height, closeTo(35, 0.05));
    expect(_m(moved.corners[3], bottomLeft), lessThan(0.01));
    expect(_m(moved.corners[2], bottomRight), lessThan(0.01));
  });

  test('kéo cạnh qua cạnh đối diện thì khung không lộn ngược, không nhỏ hơn cạnh tối thiểu', () {
    const r = FieldRect(center: _c, width: 40, height: 20);
    final moved = r.dragEdge(1, r.center);
    expect(moved.width, greaterThanOrEqualTo(FieldRect.minSide));
    expect(moved.height, 20);
  });

  test('xoay: kéo nút xoay sang phía đông thì cạnh trên quay về phía đông', () {
    const r = FieldRect(center: _c, width: 40, height: 20);
    final east = LatLng(_c.latitude, _c.longitude + 30 / (111320 * math.cos(_c.latitude * math.pi / 180)));
    final rotated = r.rotateTo(east);
    expect(rotated.angle, closeTo(-math.pi / 2, 1e-9));
    expect(rotated.areaM2, closeTo(r.areaM2, 1e-9));
    // The top edge midpoint is now east of the center.
    expect(rotated.edgeMids[0].longitude, greaterThan(_c.longitude));
    expect(rotated.edgeMids[0].latitude, closeTo(_c.latitude, 1e-9));
  });

  test('dời cả khung giữ nguyên cỡ và góc', () {
    const r = FieldRect(center: _c, width: 40, height: 20, angle: 0.3);
    const to = LatLng(10.0312, 105.7686);
    final moved = r.moveBy(_c, to);
    expect(moved.center.latitude, closeTo(to.latitude, 1e-12));
    expect(moved.width, 40);
    expect(moved.angle, 0.3);
  });
}
