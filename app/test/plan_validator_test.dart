import 'dart:convert';
import 'dart:io';

import 'package:app/ai/plan_options.dart';
import 'package:app/ai/plan_validator.dart';
import 'package:app/data/models.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

DailyIndices _data({Map<String, Object?> set = const {}}) {
  final j = _json('assets/sample/daily-indices.example.json');
  set.forEach((k, v) => ((j['indices'] as Map)[k] as Map)['value'] = v);
  return DailyIndices.fromJson(j);
}

/// Sample 3-plans file in contracts/, edited with [edit] before parsing.
PlanOptions _plan([void Function(Map<String, dynamic> j, List<Map<String, dynamic>> o)? edit]) {
  final j = _json('../contracts/plan-options.example.json');
  final opts = (j['options'] as List).cast<Map<String, dynamic>>();
  edit?.call(j, opts);
  return PlanOptions.fromJson(j);
}

Map<String, dynamic> _opt(List<Map<String, dynamic>> o, String key) => o.firstWhere((x) => x['key'] == key);

List<Violation> _check(PlanOptions p, {DailyIndices? data}) =>
    validatePlan(p, catalog: _catalog, data: data ?? _data(), currentCrop: 'lua');

Set<PlanRule> _rules(PlanOptions p, {DailyIndices? data}) => _check(p, data: data).map((v) => v.rule).toSet();

void main() {
  test('file mẫu trong contracts/ đạt cả 6 luật', () {
    expect(_check(_plan()), isEmpty);
  });

  group('cấu trúc', () {
    test('thiếu một cách', () {
      expect(_rules(_plan((j, o) => o.removeLast())), contains(PlanRule.structure));
    });

    test('chỉ một dòng lý do', () {
      expect(_rules(_plan((j, o) => (_opt(o, 'B')['evidence'] as List).removeLast())), contains(PlanRule.structure));
    });

    test('thiếu lịch làm', () {
      expect(_rules(_plan((j, o) => _opt(o, 'C').remove('calendar'))), contains(PlanRule.structure));
    });
  });

  test('luật 1: cây không có trong kho', () {
    expect(_rules(_plan((j, o) => _opt(o, 'C')['crop'] = 'ca_phe')), contains(PlanRule.cropInCatalog));
  });

  group('luật 2: bảng chuyển đổi', () {
    test('nhánh đậu xanh bị khóa khi ruộng hay ngập (bảng luân canh: từ 0,15)', () {
      final v = _check(_plan(), data: _data(set: {'flood_frequency': 0.2}));
      expect(v.where((x) => x.rule == PlanRule.validTransition).single.optionKey, 'C');
    });

    test('bỏ trống ít hơn tối thiểu', () {
      final p = _plan((j, o) => _opt(o, 'C')['calendar'] = {'sow': '2026-12-04', 'harvest': '2027-02-12', 'fallow_days': 4});
      expect(_rules(p), contains(PlanRule.validTransition));
    });
  });

  group('luật 3: thời vụ', () {
    test('ngày gieo ngoài cửa sổ thời vụ', () {
      final p = _plan((j, o) => _opt(o, 'A')['calendar'] = {'sow': '2027-02-10', 'harvest': '2027-05-16', 'fallow_days': 72});
      expect(_rules(p), contains(PlanRule.seasonWindow));
    });

    test('vụ dài quá mức của cây', () {
      final p = _plan((j, o) => (_opt(o, 'C')['calendar'] as Map)['harvest'] = '2027-04-30');
      expect(_rules(p), contains(PlanRule.seasonWindow));
    });

    test('số ngày bỏ trống ghi sai so với lịch', () {
      final p = _plan((j, o) => (_opt(o, 'A')['calendar'] as Map)['fallow_days'] = 14);
      expect(_rules(p), contains(PlanRule.seasonWindow));
    });

    test('cửa sổ vắt qua cuối năm', () {
      final w = SowWindow.tryParse('Đông Xuân', '11-15', '01-10')!;
      expect(w.contains(DateTime(2027, 1, 5)), isTrue);
      expect(w.contains(DateTime(2026, 12, 31)), isTrue);
      expect(w.contains(DateTime(2027, 2, 1)), isFalse);
    });
  });

  group('luật 4: con số', () {
    List<Violation> numbersOf(String text) => _check(_plan((j, o) => (_opt(o, 'A')['benefits'] as List).add(text)))
        .where((v) => v.rule == PlanRule.numbersMatch)
        .toList();

    test('số tự đặt bị bắt', () {
      expect(numbersOf('Năng suất tăng 30 phần trăm.'), hasLength(1));
      expect(numbersOf('Lời thêm 1.500.000 đồng mỗi công.').single.message, contains('1.500.000'));
    });

    test('ngày không có trong dữ kiện bị bắt, ngày trong lịch thì được', () {
      expect(numbersOf('Mặn về khoảng 16/12.'), hasLength(1));
      expect(numbersOf('Gieo ngày 20/12.'), isEmpty);
    });

    test('số của chỉ số được nhắc, kể cả số mọi năm, giá trị tuyệt đối và đơn vị quen', () {
      expect(numbersOf('Mưa 12 mm, mọi năm 45 mm, lúa chậm 2 ngày.'), isEmpty);
      expect(numbersOf('Độ xanh 6,1 trên 10.'), isEmpty);
      expect(numbersOf('Độ xanh khoảng 6 trên 10.'), isEmpty);
    });

    test('câu có số của bảng luân canh: chép nguyên câu thì được, lấy riêng số ra dùng thì bị bắt', () {
      expect(numbersOf('Tiết kiệm 50–65% nước so với lúa.'), isEmpty);
      expect(numbersOf('Tiết kiệm 50–65% nước so với lúa. Rễ đậu giữ lại 30–60 kg đạm mỗi héc-ta, bồi đạm tự nhiên cho vụ lúa sau.'), isEmpty);
      expect(numbersOf('Lời thêm 30% nhờ đổi sang đậu.'), hasLength(1));
      expect(numbersOf('Tiết kiệm 65% nước.'), hasLength(1));
      // Minimum fallow days from the table.
      expect(numbersOf('Ruộng nghỉ ít nhất 20 ngày.'), isEmpty);
    });

    test('số nằm trong tên chỉ số được nhắc (tên do code đưa cho AI)', () {
      expect(numbersOf('Chưa có ngày nào nóng trên 35 độ C.'), isEmpty);
    });

    test('số thập phân viết dấu chấm kiểu Anh vẫn đọc đúng', () {
      expect(numbersOf('Mặn khoảng 0.6 phần ngàn.'), isEmpty);
      expect(numbersOf('Mặn khoảng 0.9 phần ngàn.'), hasLength(1));
      expect(numbersOf('Lời thêm 1.500.000 đồng.'), hasLength(1));
    });

    test('độ dài vụ suy từ lịch của cách làm được nhắc (lúa A: 95 ngày)', () {
      expect(numbersOf('Lúa vụ tới khoảng 95 ngày.'), isEmpty);
      expect(numbersOf('Lúa vụ tới khoảng 96 ngày.'), hasLength(1));
    });

    test('số của vụ trong file chỉ số được nhắc (vụ 95 ngày)', () {
      expect(numbersOf('Vụ lúa này khoảng 95 ngày.'), isEmpty);
    });

    test('tên tháng không tính là số liệu', () {
      expect(numbersOf('Trữ nước trước tháng 2.'), isEmpty);
      expect(numbersOf('Trữ nước trước tháng 13.'), hasLength(1));
    });

    test('số trong chỗ gạch chân vẫn bị kiểm', () {
      // 19 is in no provided fact (9 is: rice 9 seasons in a row).
      expect(numbersOf('[[man|mặn 19 phần ngàn]] sẽ về.'), hasLength(1));
    });
  });

  group('luật 5: cách A là cách đang làm', () {
    test('A không phải cây đang trồng', () {
      expect(_rules(_plan((j, o) => _opt(o, 'A')['crop'] = 'bap')), contains(PlanRule.optionAIsCurrent));
    });

    test('hai cách cùng nhận là cách đang làm', () {
      expect(_rules(_plan((j, o) => _opt(o, 'B')['is_current_practice'] = true)), contains(PlanRule.optionAIsCurrent));
    });
  });

  group('luật 6: lý do gắn chỉ số, không thuật ngữ', () {
    void setEvidence(List<Map<String, dynamic>> o, String index, String text) =>
        (_opt(o, 'B')['evidence'] as List)[0] = {'index': index, 'text': text};

    test('dựa vào chỉ số không có trong số liệu', () {
      expect(_rules(_plan((j, o) => setEvidence(o, 'khong_co', 'Ruộng ổn.'))), contains(PlanRule.evidenceGrounded));
    });

    test('dùng thuật ngữ cấm', () {
      final v = _check(_plan((j, o) => setEvidence(o, 'ndvi', 'NDVI của ruộng đang thấp.')));
      expect(v.where((x) => x.rule == PlanRule.evidenceGrounded).single.message, contains('NDVI'));
    });

    test('gạch chân sai: dùng mã chỉ số hoặc gạch chân con số', () {
      final v = _check(_plan((j, o) => setEvidence(o, 'rain_10d', '10 ngày qua mưa [[rain_10d|12 mm]].')));
      expect(v.where((x) => x.rule == PlanRule.evidenceGrounded).single.message, contains('không phải chữ khó'));
    });

    test('thuật ngữ đã gạch chân thì được', () {
      expect(_check(_plan((j, o) => setEvidence(o, 'ndvi', '[[ndvi|Độ xanh (NDVI)]] của ruộng thấp hơn mọi năm.'))), isEmpty);
    });
  });
}
