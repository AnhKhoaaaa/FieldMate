import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:app/demo/demo_field.dart';

void main() {
  test('thửa mẫu của demo trùng ranh thửa trong contracts/field.example.json', () {
    final field = jsonDecode(File('../contracts/field.example.json').readAsStringSync()) as Map;
    final corners = [for (final c in (field['boundary'] as Map)['corners'] as List) ((c as Map)['lat'] as num, c['lon'] as num)];
    expect(demoFieldCorners.length, corners.length);
    for (var i = 0; i < corners.length; i++) {
      expect(demoFieldCorners[i].$1, closeTo(corners[i].$1, 1e-9));
      expect(demoFieldCorners[i].$2, closeTo(corners[i].$2, 1e-9));
    }
  });

}
