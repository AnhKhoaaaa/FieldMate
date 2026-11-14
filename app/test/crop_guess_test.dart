// Satellite crop guess (idea doc §3.4): prefer the crop_group index, otherwise the crop in the season block.
import 'dart:convert';
import 'dart:io';

import 'package:app/data/models.dart';
import 'package:app/domain/crop_guess.dart';
import 'package:flutter_test/flutter_test.dart';

DailyIndices _data([String? group, String reason = 'lý do']) {
  final j = jsonDecode(File('assets/sample/daily-indices.example.json').readAsStringSync()) as Map<String, dynamic>;
  if (group != null) {
    (j['indices'] as Map)['crop_group'] = {
      'value': group,
      'unit': 'nhóm cây',
      'confidence': {'level': 'vua', 'reason': reason},
    };
  }
  return DailyIndices.fromJson(j);
}

void main() {
  test('chưa có chỉ số nhóm cây thì dùng cây trong khối season', () {
    final g = cropGuessOf(_data());
    expect((g.crop, g.group, g.reason), ('lua', null, null));
    expect(cropGuessOf(null).crop, isNull);
  });

  test('lúa: đoán tới cây lúa, kèm lý do', () {
    final g = cropGuessOf(_data('lua', 'thấy ngập rồi xanh lên'));
    expect((g.crop, g.group, g.reason), ('lua', 'lua', 'thấy ngập rồi xanh lên'));
    expect(g.upland || g.notField, isFalse);
  });

  test('cây màu: chỉ biết nhóm, chưa biết đậu hay bắp', () {
    final g = cropGuessOf(_data('cay_mau'));
    expect(g.crop, isNull);
    expect(g.upland, isTrue);
  });

  test('ao, vườn, mía, đất trống: không phải ruộng cây ngắn ngày', () {
    for (final group in ['mat_nuoc', 'cay_lau_nam', 'mia', 'dat_trong']) {
      expect(cropGuessOf(_data(group)).notField, isTrue, reason: group);
    }
  });

  test('chưa rõ thì như chưa có chỉ số', () {
    expect(cropGuessOf(_data('chua_ro')).group, isNull);
    expect(cropGuessOf(_data('chua_ro')).crop, 'lua');
  });
}
