// Satellite re-check of the crop picked at the decision milestone once the new season starts (idea doc §3.4).
import 'dart:convert';
import 'dart:io';

import 'package:app/data/decision_store.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/plan_check.dart';
import 'package:flutter_test/flutter_test.dart';

final _harvestOld = DateTime(2026, 11, 30);
final _sow = DateTime(2026, 12, 10);

DecisionRecord _plan(String crop) => DecisionRecord(
      harvestOn: _harvestOld, optionKey: 'B', crop: crop, sow: _sow,
      harvest: DateTime(2027, 3, 10), chosenOn: DateTime(2026, 11, 10), source: 'ai');

DailyIndices _data({List<(String, DateTime)> events = const [], String? group}) {
  final j = jsonDecode(File('assets/sample/daily-indices.example.json').readAsStringSync()) as Map<String, dynamic>;
  String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  j['season_events'] = [
    for (final (t, d) in events) {'type': t, 'date': iso(d), 'confidence': {'level': 'vua', 'reason': 'x'}},
  ];
  if (group != null) {
    (j['indices'] as Map)['crop_group'] = {'value': group, 'unit': 'nhóm cây', 'confidence': {'level': 'vua', 'reason': 'x'}};
  }
  return DailyIndices.fromJson(j);
}

PlanCheck? _check(String crop, DailyIndices data, DateTime today) =>
    checkPlannedCrop(_plan(crop), data, today, earlyDays: 15, lateDays: 30);

void main() {
  test('chưa sang vụ đã chọn, hay vụ đó đã gặt xong: không kiểm', () {
    expect(_check('lua', _data(), DateTime(2026, 11, 20)), isNull);
    expect(_check('lua', _data(), DateTime(2027, 3, 20)), isNull);
    expect(checkPlannedCrop(null, _data(), DateTime(2026, 12, 20), earlyDays: 15, lateDays: 30), isNull);
  });

  test('chọn lúa: thấy ruộng ngập quanh ngày gieo là đúng', () {
    final c = _check('lua', _data(events: [('flooded', DateTime(2026, 12, 6))]), DateTime(2026, 12, 20))!;
    expect((c.state, c.seenOn), (PlanState.matches, DateTime(2026, 12, 6)));
  });

  test('chọn lúa: vệ tinh thấy cây màu là khác; quá hạn mà cây lên không ngập cũng khác', () {
    expect(_check('lua', _data(group: 'cay_mau'), DateTime(2026, 12, 20))!.state, PlanState.differs);
    final late = _check('lua', _data(events: [('green_up', DateTime(2026, 12, 25))]), DateTime(2027, 1, 15))!;
    expect(late.state, PlanState.differs);
  });

  test('chọn đậu xanh: không ngập mà cây lên là đúng; ruộng ngập là khác', () {
    expect(_check('dau_xanh', _data(events: [('green_up', DateTime(2026, 12, 22))]), DateTime(2026, 12, 30))!.state, PlanState.matches);
    expect(_check('dau_xanh', _data(group: 'cay_mau'), DateTime(2026, 12, 30))!.state, PlanState.matches);
    expect(_check('dau_xanh', _data(events: [('flooded', DateTime(2026, 12, 8))]), DateTime(2026, 12, 30))!.state, PlanState.differs);
  });

  test('chưa thấy gì: chờ tới khi quá ngày gieo 30 ngày thì ghi chưa thấy dấu hiệu gieo', () {
    expect(_check('lua', _data(), DateTime(2026, 12, 20))!.state, PlanState.waiting);
    expect(_check('lua', _data(), DateTime(2027, 1, 15))!.state, PlanState.notSeen);
  });

  test('dấu hiệu quá sớm (vụ trước) hay sau hôm nay không tính', () {
    // Flooding on 1/11 belongs to the previous season (more than 15 days before sowing); flooding on 25/12 is after the computation date.
    final data = _data(events: [('flooded', DateTime(2026, 11, 1)), ('flooded', DateTime(2026, 12, 25))]);
    expect(_check('lua', data, DateTime(2026, 12, 20))!.state, PlanState.waiting);
  });
}
