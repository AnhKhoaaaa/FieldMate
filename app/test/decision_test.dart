import 'dart:convert';
import 'dart:io';

import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/decision.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

/// Sample file (surrounding fields 55% flooded, flood frequency 0,25, rice 9 seasons in a row), with some indices changed or removed.
DailyIndices _data({Map<String, Object?> set = const {}, List<String> remove = const []}) {
  final j = _json('assets/sample/daily-indices.example.json');
  final idx = j['indices'] as Map<String, dynamic>;
  set.forEach((k, v) => (idx[k] as Map<String, dynamic>)['value'] = v);
  remove.forEach(idx.remove);
  return DailyIndices.fromJson(j);
}

BranchCheck _branch(DailyIndices d, String to) =>
    checkBranches(_catalog, d, 'lua').firstWhere((b) => b.transition.to == to);

void main() {
  group('mốc quyết định', () {
    // Sown 27/8, 95-day season → expected harvest 30/11, milestone opens 21 days before: 9/11.
    final m = milestoneFor(_data().season, leadDays: 21)!;

    test('đặt trước gặt dự kiến đúng số ngày trong kho tri thức', () {
      expect(m.harvestOn, DateTime(2026, 11, 30));
      expect(m.opensOn, DateTime(2026, 11, 9));
      expect(_catalog.decisionLeadDays, 21);
    });

    test('mở từ ngày mốc tới trước ngày gặt', () {
      expect(m.isOpen(DateTime(2026, 11, 8)), isFalse);
      expect(m.isOpen(DateTime(2026, 11, 9)), isTrue);
      expect(m.isOpen(DateTime(2026, 11, 29)), isTrue);
      expect(m.isOpen(DateTime(2026, 11, 30)), isFalse);
    });

    test('thiếu ngày gieo hoặc độ dài vụ thì chưa có mốc', () {
      expect(milestoneFor(null, leadDays: 21), isNull);
      expect(milestoneFor(const SeasonInfo(crop: 'lua'), leadDays: 21), isNull);
    });
  });

  group('bảng chuyển đổi', () {
    test('chỉ có các cặp trong bảng; cặp lạ là không hợp lệ', () {
      // Agronomy rotation table: rice → mung bean needs at least 15 fallow days, rice → rice 20 days.
      expect(_catalog.transition('lua', 'dau_xanh')?.minFallowDays, 15);
      expect(_catalog.transition('lua', 'lua')?.minFallowDays, 20);
      expect(_catalog.transition('lua', 'bap')?.source, contains('Viện Lúa'));
      expect(_catalog.transition('dau_xanh', 'lua')?.note, contains('đạm'));
      expect(_catalog.transition('lua', 'ca_phe'), isNull);
      expect(checkBranches(_catalog, _data(), 'lua').map((b) => b.transition.to), ['lua', 'dau_xanh', 'bap', 'dua_leo', 'kho_qua', 'dau_phong', 'me']);
      // Newly added crops are in the crop catalog, with planting calendar and season length, sourced.
      for (final id in ['dua_leo', 'kho_qua', 'dau_phong', 'me']) {
        final c = _catalog.crops[id]!;
        expect(c.sowWindows, isNotEmpty);
        expect(c.minLengthDays, isNotNull);
      }
    });

    test('ruộng quanh ngập từ 20%: mở nhánh đậu, thêm lưu ý, hạ độ tin cậy', () {
      final b = _branch(_data(), 'dau_xanh');
      expect(b.status, BranchStatus.caution);
      expect(b.prepNotes.single, contains('lên luống cao'));
      expect(b.lowerConfidence, isTrue);
    });

    test('ruộng quanh ngập dưới 20%: mở bình thường', () {
      final b = _branch(_data(set: {'neighbor_flooded_pct': 15}), 'dau_xanh');
      expect(b.status, BranchStatus.open);
      expect(b.prepNotes, isEmpty);
      expect(b.lowerConfidence, isFalse);
    });

    test('bắp: lưu ý từ 30% ruộng quanh ngập, dưới thì mở bình thường', () {
      expect(_branch(_data(set: {'neighbor_flooded_pct': 25}), 'bap').status, BranchStatus.open);
      final b = _branch(_data(set: {'neighbor_flooded_pct': 30}), 'bap');
      expect(b.status, BranchStatus.caution);
      expect(b.prepNotes.single, contains('Cày ải lên luống'));
    });

    test('ruộng hay ngập (từ 0,15): khóa nhánh cây màu, kèm lý do', () {
      final dau = _branch(_data(set: {'flood_frequency': 0.15}), 'dau_xanh');
      expect(dau.status, BranchStatus.locked);
      expect(dau.lockReasons.single, contains('hay ngập'));
      expect(_branch(_data(set: {'flood_frequency': 0.2}), 'bap').lockReasons.single, contains('thối rễ'));
      expect(_branch(_data(set: {'flood_frequency': 0.1}), 'bap').status, isNot(BranchStatus.locked));
    });

    test('lúa sang lúa không bị khóa', () {
      expect(_branch(_data(set: {'neighbor_flooded_pct': 95, 'flood_frequency': 0.9}), 'lua').status, BranchStatus.open);
    });

    test('thiếu số liệu thì không khóa, nhưng hạ độ tin cậy và ghi chỉ số còn thiếu', () {
      final b = _branch(_data(remove: ['neighbor_flooded_pct', 'flood_frequency']), 'dau_xanh');
      expect(b.status, BranchStatus.open);
      expect(b.lowerConfidence, isTrue);
      expect(b.missingIndices, containsAll(['neighbor_flooded_pct', 'flood_frequency']));
    });

    test('lưu ý không kèm điều kiện thì luôn áp dụng', () {
      final b = checkTransition(_catalog.transition('dau_xanh', 'dau_xanh')!, _data());
      expect(b.status, BranchStatus.caution);
      expect(b.prepNotes.single, contains('sâu bệnh'));
    });
  });

  group('nêu lợi ích đổi cây (bảng luân canh, "Nên đổi khi")', () {
    test('lúa liền từ 3 vụ trở lên thì có câu gợi ý', () {
      expect(rotationHint(_catalog, _data(), 'lua'), contains('đổi sang trồng màu'));
    });

    test('mới 2 vụ thì không', () {
      expect(rotationHint(_catalog, _data(set: {'consecutive_rice_seasons': 2}), 'lua'), isNull);
    });

    test('nhánh sang cây màu gợi ý từ 2 vụ lúa liền, kèm "được gì"; nhánh bị khóa thì không gợi ý', () {
      final dau = _branch(_data(set: {'consecutive_rice_seasons': 2}), 'dau_xanh');
      expect(dau.suggested, isTrue);
      expect(dau.transition.rotationGain, contains('Tiết kiệm 50–65% nước'));
      expect(_branch(_data(set: {'consecutive_rice_seasons': 1}), 'dau_xanh').suggested, isFalse);
      expect(_branch(_data(set: {'flood_frequency': 0.3}), 'dau_xanh').suggested, isFalse);
      expect(_branch(_data(set: {'consecutive_rice_seasons': 2}), 'lua').suggested, isFalse);
      expect(_branch(_data(), 'lua').suggested, isTrue);
    });
  });

  group('hàm cập nhật chung có mốc quyết định', () {
    final engine = UpdateEngine(
      source: MemoryIndicesSource([_data(set: {'water_deficit_7d': 0})]),
      catalog: _catalog,
      notifications: RecordingNotificationService(),
      widget: RecordingWidgetBridge(),
    );

    test('trước mốc: chưa có mốc, ruộng ổn', () async {
      final r = await engine.compute(DateTime(2026, 11, 8));
      expect(r.decision, isNull);
      expect(r.status, FieldStatus.ok);
    });

    test('tới mốc: có mốc quyết định, trạng thái cần để ý', () async {
      final r = await engine.compute(DateTime(2026, 11, 10));
      expect(r.decision?.harvestOn, DateTime(2026, 11, 30));
      expect(r.status, FieldStatus.watch);
    });
  });
}
