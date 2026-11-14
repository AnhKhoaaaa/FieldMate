import 'dart:convert';
import 'dart:io';

import 'package:app/ai/plan_options.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/rules.dart';
import 'package:app/platform/widget_snapshot.dart';
import 'package:app/ui/screens/plan_screen.dart';
import 'package:flutter_test/flutter_test.dart';

PlanOptions _plan({bool reversed = false}) {
  final j = jsonDecode(File('../contracts/plan-options.example.json').readAsStringSync()) as Map<String, dynamic>;
  if (reversed) {
    // AI redraft after the app restarts: the same 3 plans but different order and letters.
    final opts = (j['options'] as List).reversed.toList();
    for (final (i, o) in opts.indexed) {
      (o as Map)['key'] = ['A', 'B', 'C'][i];
    }
    j['options'] = opts;
  }
  return PlanOptions.fromJson(j);
}

DecisionRecord _chose(PlanOption o) =>
    o.toDecisionRecord(harvestOn: DateTime(2026, 11, 30), chosenOn: DateTime(2026, 11, 10), source: 'ai')!;

void main() {
  group('cách đã chọn ở mốc quyết định', () {
    test('nhận ra theo cây và ngày gieo, không theo chữ cái', () {
      final first = _plan();
      final picked = first.options.last;
      final record = _chose(picked);
      expect(chosenKeyIn(first, record), picked.key);
      // The later draft is ordered differently: still points to the picked crop, not to the old letter.
      final again = _plan(reversed: true);
      final key = chosenKeyIn(again, record);
      final found = again.options.firstWhere((o) => o.key == key);
      expect(found.crop, picked.crop);
      expect(found.calendar!.sow, picked.calendar!.sow);
      expect(key, isNot(picked.key));
    });

    test('chưa chọn thì không có cách nào được đánh dấu', () => expect(chosenKeyIn(_plan(), null), isNull));
  });

  test('bỏ dấu chữ khó, giữ chữ', () {
    expect(plainTerms('Ruộng [[et|thiếu nước]] và [[ndvi|độ xanh]] thấp.'), 'Ruộng thiếu nước và độ xanh thấp.');
    expect(plainTerms('không có dấu'), 'không có dấu');
  });

  test('số liệu cũ hơn 2 ngày là cũ', () {
    final d = DailyIndices.fromJson({'date': '2026-10-01', 'indices': {}});
    expect(isStale(DateTime(2026, 10, 3), d), isFalse);
    expect(isStale(DateTime(2026, 10, 4), d), isTrue);
  });
}
