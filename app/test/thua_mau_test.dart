// The app's sample field matches contracts/field.example.json (Trà Cú field).
import 'dart:convert';
import 'dart:io';

import 'package:app/ui/map/map_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tâm bản đồ khi chưa chọn ruộng là tâm thửa mẫu trong hợp đồng', () {
    final field = jsonDecode(File('../contracts/field.example.json').readAsStringSync()) as Map<String, dynamic>;
    final c = field['centroid'] as Map<String, dynamic>;
    expect(defaultFieldCenter.latitude, c['lat']);
    expect(defaultFieldCenter.longitude, c['lon']);
  });

  test('ranh mẫu là khung 4 góc bao đủ 3 ô lưới', () {
    final field = jsonDecode(File('../contracts/field.example.json').readAsStringSync()) as Map<String, dynamic>;
    final corners = ((field['boundary'] as Map)['corners'] as List).cast<Map<String, dynamic>>();
    expect(corners, hasLength(4));
    final lats = corners.map((c) => c['lat'] as num), lons = corners.map((c) => c['lon'] as num);
    for (final cell in ((field['grid'] as Map)['cells'] as List).cast<Map<String, dynamic>>()) {
      expect(cell['lat'] as num, inInclusiveRange(lats.reduce((a, b) => a < b ? a : b), lats.reduce((a, b) => a > b ? a : b)));
      expect(cell['lon'] as num, inInclusiveRange(lons.reduce((a, b) => a < b ? a : b), lons.reduce((a, b) => a > b ? a : b)));
    }
  });
}
