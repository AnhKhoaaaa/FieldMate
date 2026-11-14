import 'dart:convert';
import 'dart:io';

import 'package:app/data/choice_store.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/self_check.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

final _catalog = KnowledgeCatalog.fromJson(
    jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);
final _choNuoc = _catalog.tasks.firstWhere((t) => t.id == 'cho_nuoc'); // bom, cong: water_up 7 days; khong: skip

final _taskDay = DateTime(2026, 10, 1); // check window: 1/10 → 8/10

const _conf = Confidence(ConfidenceLevel.vua, 'radar');

DailyIndices _data({List<SeasonEvent> events = const [], DateTime? satelliteUntil}) => DailyIndices(
      schemaVersion: '0.1.0',
      fieldId: 'thua-mau',
      date: DateTime(2026, 10, 10),
      dataAsOf: {if (satelliteUntil != null) 'sentinel1_rtc': satelliteUntil},
      indices: const {},
      seasonEvents: events,
    );

SeasonEvent _ev(String type, int day) => SeasonEvent(type, DateTime(2026, 10, day), _conf);

Choice _pick(String option, {int day = 1}) => Choice('cho_nuoc', option, DateTime(2026, 10, day));

CheckOutcome _check({
  TaskTemplate? task,
  Choice? choice,
  List<SeasonEvent> events = const [],
  DateTime? satelliteUntil,
  required int today,
}) =>
    checkChoice(
      task: task ?? _choNuoc,
      choice: choice,
      taskDay: _taskDay,
      data: _data(events: events, satelliteUntil: satelliteUntil),
      today: DateTime(2026, 10, today),
    ).outcome;

void main() {
  group('bảng mục 8.3', () {
    test('chọn một phương án, thấy dấu hiệu của nó: đã làm (chắc)', () {
      expect(_check(choice: _pick('bom'), events: [_ev('water_up', 4)], today: 5), CheckOutcome.daLamChac);
    });

    test('chọn không làm nhưng thấy dấu hiệu: đã làm (theo vệ tinh)', () {
      expect(_check(choice: _pick('khong'), events: [_ev('water_up', 4)], today: 5), CheckOutcome.daLamTheoVeTinh);
    });

    test('chưa chọn nhưng thấy dấu hiệu: đã làm (theo vệ tinh)', () {
      expect(_check(events: [_ev('water_up', 4)], today: 5), CheckOutcome.daLamTheoVeTinh);
    });

    test('chọn một phương án, thấy dấu hiệu của phương án khác', () {
      const task = TaskTemplate(
        id: 'nuoc',
        crop: 'lua',
        stages: [],
        level: RiskLevel.chuanBi,
        title: '',
        when: [],
        reason: '',
        options: [
          TaskOption('vao', '', checkEvent: 'water_up', checkWithinDays: 7),
          TaskOption('ra', '', checkEvent: 'water_down', checkWithinDays: 7),
        ],
      );
      final choice = Choice('nuoc', 'vao', DateTime(2026, 10, 1));
      expect(_check(task: task, choice: choice, events: [_ev('water_down', 3)], today: 5), CheckOutcome.khacLuaChon);
    });

    test('chọn một phương án, ảnh rõ hết hạn mà không thấy: chưa khớp', () {
      expect(_check(choice: _pick('bom'), satelliteUntil: DateTime(2026, 10, 9), today: 10), CheckOutcome.chuaKhop);
    });

    test('chọn không làm, ảnh rõ hết hạn mà không thấy: không làm (chắc)', () {
      expect(_check(choice: _pick('khong'), satelliteUntil: DateTime(2026, 10, 9), today: 10), CheckOutcome.khongLamChac);
    });

    test('chưa chọn, ảnh rõ hết hạn mà không thấy: chưa rõ', () {
      expect(_check(satelliteUntil: DateTime(2026, 10, 9), today: 10), CheckOutcome.chuaRo);
    });

    test('ảnh chưa phủ hết hạn (mây): chưa kiểm, không coi là không làm', () {
      expect(_check(choice: _pick('khong'), satelliteUntil: DateTime(2026, 10, 5), today: 10), CheckOutcome.chuaKiem);
      expect(_check(choice: _pick('bom'), today: 10), CheckOutcome.chuaKiem);
    });

    test('chưa hết hạn thì chưa kết luận', () {
      expect(_check(choice: _pick('bom'), satelliteUntil: DateTime(2026, 10, 5), today: 5), CheckOutcome.chuaKiem);
    });

    test('phương án không kiểm trực tiếp được', () {
      const task = TaskTemplate(
        id: 'bon',
        crop: 'lua',
        stages: [],
        level: RiskLevel.chuanBi,
        title: '',
        when: [],
        reason: '',
        options: [TaskOption('bon_hom_nay', '')],
      );
      final choice = Choice('bon', 'bon_hom_nay', DateTime(2026, 10, 1));
      expect(_check(task: task, choice: choice, events: [_ev('water_up', 3)], today: 5), CheckOutcome.khongKiemDuoc);
    });
  });

  group('chỉ tính dấu hiệu đúng chỗ', () {
    test('không nhìn trước: mốc vụ sau ngày hôm nay không được dùng', () {
      expect(_check(choice: _pick('bom'), events: [_ev('water_up', 6)], today: 5), CheckOutcome.chuaKiem);
    });

    test('mốc vụ trước ngày chọn không tính', () {
      expect(_check(choice: _pick('bom', day: 3), events: [_ev('water_up', 2)], today: 5), CheckOutcome.chuaKiem);
    });

    test('mốc vụ sau hạn không tính', () {
      expect(_check(choice: _pick('bom'), events: [_ev('water_up', 9)], satelliteUntil: DateTime(2026, 10, 9), today: 10),
          CheckOutcome.chuaKhop);
    });

    test('mốc vụ không liên quan tới việc thì bỏ qua', () {
      expect(_check(choice: _pick('bom'), events: [_ev('harvest', 4)], today: 5), CheckOutcome.chuaKiem);
    });

    test('trả kèm mốc vụ làm bằng chứng', () {
      final r = checkChoice(
        task: _choNuoc,
        choice: _pick('cong'),
        taskDay: _taskDay,
        data: _data(events: [_ev('water_up', 4)]),
        today: DateTime(2026, 10, 5),
      );
      expect(r.evidence?.date, DateTime(2026, 10, 4));
    });
  });

  test('kho tri thức: phương án "không làm" có cờ skip', () {
    expect(_choNuoc.options.where((o) => o.isSkip).map((o) => o.id), ['khong']);
    expect(_choNuoc.options.where((o) => o.isCheckable).length, 2);
  });
}
