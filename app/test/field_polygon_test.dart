import 'dart:convert';

import 'package:app/ui/map/geocoder.dart';
import 'package:app/ui/setup/field_polygon.dart';
import 'package:app/ui/setup/field_rect.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart' show LatLng;

const _c = LatLng(10.03111, 105.76849);

void main() {
  group('ruộng không vuông', () {
    test('bắt đầu từ khung chữ nhật: cùng 4 góc, cùng diện tích', () {
      const r = FieldRect(center: _c, width: 40, height: 20);
      final p = FieldPolygon.fromRect(r);
      expect(p.points, hasLength(4));
      expect(p.areaM2, closeTo(800, 1));
    });

    test('kéo một góc: chỉ góc đó đổi, ra hình thang; diện tích tính lại', () {
      const r = FieldRect(center: _c, width: 40, height: 20);
      final p = FieldPolygon.fromRect(r);
      // Move the top-right corner 20 m left: trapezoid with a 40 m base, 20 m top, 20 m height → 600 m².
      final tr = p.points[1];
      final moved = p.moveVertex(1, LatLng(tr.latitude, tr.longitude - 20 / (111320 * 0.9849)));
      expect(moved.points[0], p.points[0]);
      expect(moved.points[2], p.points[2]);
      expect(moved.areaM2, closeTo(600, 5));
    });

    test('thêm góc ở giữa cạnh rồi kéo vào trong: ra hình có góc khuyết', () {
      const r = FieldRect(center: _c, width: 40, height: 40);
      final p = FieldPolygon.fromRect(r);
      final added = p.insertOnEdge(0, p.edgeMids[0]);
      expect(added.points, hasLength(5));
      expect(added.areaM2, closeTo(1600, 2), reason: 'góc mới nằm trên cạnh thì chưa đổi diện tích');
      final notched = added.moveVertex(1, _c);
      expect(notched.areaM2, lessThan(1600));
    });

    test('bỏ góc: không bao giờ còn dưới 3 góc', () {
      const r = FieldRect(center: _c, width: 40, height: 20);
      final tri = FieldPolygon.fromRect(r).removeVertex(0);
      expect(tri.points, hasLength(3));
      expect(tri.areaM2, closeTo(400, 2));
      expect(tri.removeVertex(0).points, hasLength(3));
    });

    test('dời cả hình giữ nguyên diện tích', () {
      final p = FieldPolygon.fromRect(const FieldRect(center: _c, width: 30, height: 30));
      final moved = p.moveBy(_c, const LatLng(10.04, 105.77));
      expect(moved.areaM2, closeTo(p.areaM2, 1));
    });
  });

  group('tìm địa chỉ (Nominatim)', () {
    late List<http.Request> calls;
    NominatimGeocoder geocoder(String body) {
      calls = [];
      return NominatimGeocoder(
        minGap: Duration.zero,
        client: MockClient((req) async {
          calls.add(req);
          return http.Response.bytes(utf8.encode(body), 200);
        }),
      );
    }

    const body = '[{"lat":"10.03","lon":"105.77","display_name":"Phường Xuân Khánh, Ninh Kiều, Cần Thơ",'
        '"boundingbox":["10.02","10.04","105.76","105.78"]}]';

    test('đọc kết quả và khung bao; hỏi đúng cách điều khoản yêu cầu', () async {
      final g = geocoder(body);
      final r = await g.search('Xuân Khánh Cần Thơ');
      expect(r.single.name, contains('Xuân Khánh'));
      expect(r.single.hasBounds, isTrue);
      final q = calls.single.url.queryParameters;
      expect(q['countrycodes'], 'vn');
      expect(q['accept-language'], 'vi');
      expect(calls.single.headers['User-Agent'], contains('vn.trolymuavu.app'));
    });

    test('cùng một câu tìm thì dùng lại kết quả, không hỏi lại máy chủ', () async {
      final g = geocoder(body);
      await g.search('Cần Thơ');
      await g.search('  cần thơ ');
      expect(calls, hasLength(1));
    });

    test('ô trống thì không hỏi máy chủ', () async {
      final g = geocoder(body);
      expect(await g.search('   '), isEmpty);
      expect(calls, isEmpty);
    });

    test('ghi nguồn OpenStreetMap', () {
      expect(geocoder(body).attribution, contains('OpenStreetMap'));
    });
  });

  group('tìm địa chỉ (Photon, dự phòng)', () {
    const body = '{"features":[{"geometry":{"coordinates":[105.98,9.62]},"properties":{"name":"Xã Long Phú",'
        '"county":"Huyện Long Phú","state":"Cần Thơ","extent":[105.9,9.7,106.1,9.5]}}]}';

    test('đọc tên ghép huyện, tỉnh và khung bao; chỉ tìm trong Việt Nam', () async {
      late http.Request call;
      final g = PhotonGeocoder(
        minGap: Duration.zero,
        client: MockClient((req) async {
          call = req;
          return http.Response.bytes(utf8.encode(body), 200);
        }),
      );
      final r = (await g.search('Long Phú')).single;
      expect(r.name, 'Xã Long Phú, Huyện Long Phú, Cần Thơ');
      expect(r.point.latitude, 9.62);
      expect((r.south, r.north, r.west, r.east), (9.5, 9.7, 105.9, 106.1));
      expect(call.url.queryParameters['bbox'], PhotonGeocoder.vietnamBbox);
    });

    test('dịch vụ đầu bị chặn thì tự thử dịch vụ sau', () async {
      final blocked = PhotonGeocoder(minGap: Duration.zero, client: MockClient((_) async => throw http.ClientException('bị cắt')));
      final ok = PhotonGeocoder(minGap: Duration.zero, client: MockClient((_) async => http.Response.bytes(utf8.encode(body), 200)));
      expect(await FallbackGeocoder([blocked, ok]).search('Long Phú'), hasLength(1));
      await expectLater(FallbackGeocoder([blocked]).search('Long Phú'), throwsA(isA<http.ClientException>()));
    });
  });
}
