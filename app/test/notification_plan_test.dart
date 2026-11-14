import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:app/data/choice_store.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/local_notifications.dart';
import 'package:app/platform/notification_plan.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
final _l = lookupAppLocalizations(const Locale('vi'));

DailyIndices _data({Map<String, Object?> set = const {}, List<Map<String, Object?>> risks = const []}) {
  final j = _json('assets/sample/daily-indices.example.json');
  set.forEach((k, v) => ((j['indices'] as Map)[k] as Map)['value'] = v);
  j['disease_risk'] = risks;
  return DailyIndices.fromJson(j);
}

Map<String, Object?> _risk(String disease, String level) =>
    {'disease': disease, 'level': level, 'days_in_condition': 4, 'confidence': {'level': 'vua', 'reason': ''}};

Future<List<NotifPlan>> _plans(
  DailyIndices data,
  DateTime day, {
  DateTime? now,
  ChoiceStore? choices,
  DecisionStore? decisions,
  KnowledgeCatalog? catalog,
}) async {
  final engine = UpdateEngine(
    source: MemoryIndicesSource([data]),
    catalog: catalog ?? _catalog,
    notifications: RecordingNotificationService(),
    widget: RecordingWidgetBridge(),
    choiceStore: choices,
    decisionStore: decisions,
  );
  final r = await engine.compute(day);
  return planNotifications(r, catalog ?? _catalog, _l, now: now ?? DateTime(2026, 10, 1, 13));
}

/// Knowledge base where the "cho_nuoc" task template changes level or reason.
KnowledgeCatalog _catalogWith({String? level, String? reason}) {
  final j = _json('assets/knowledge/catalog.json');
  final t = (j['tasks'] as List).cast<Map<String, dynamic>>().firstWhere((t) => t['id'] == 'cho_nuoc');
  if (level != null) t['level'] = level;
  if (reason != null) t['reason'] = reason;
  return KnowledgeCatalog.fromJson(j);
}

NotifPlan? _of(List<NotifPlan> p, NotifKind k) => p.where((x) => x.kind == k).firstOrNull;

void main() {
  final day = DateTime(2026, 10, 1);

  group('bản tin sáng', () {
    test('hẹn 5:30 sáng mai khi đã quá giờ, 5:30 hôm nay khi chưa tới', () {
      const s = NotificationSettings();
      expect(nextBriefTime(DateTime(2026, 10, 1, 13), s), DateTime(2026, 10, 2, 5, 30));
      expect(nextBriefTime(DateTime(2026, 10, 1, 4), s), DateTime(2026, 10, 1, 5, 30));
    });

    test('có tình trạng ruộng, việc chính và đủ 3 nút phương án', () async {
      final b = _of(await _plans(_data(), day), NotifKind.brief)!;
      // Style A: level word after the title, task on the first line, subtext with season and day in season.
      expect(b.title, 'Bản tin sáng 2/10 · Cần để ý');
      expect(b.lines.first, 'Hôm nay: cho nước vào ruộng.');
      expect(b.body, contains('Ruộng: lúa làm đòng, ngày 35/95.'));
      expect(b.collapsed, startsWith('Hôm nay: cho nước vào ruộng. · thêm'));
      expect(b.subText, 'Lúa Thu Đông · ngày 35/95');
      expect(b.progress, (35, 95));
      expect(b.picture?.taskIcon, 'nuoc');
      expect(b.status, FieldStatus.watch);
      expect(b.actions.map((a) => a.label), ['Bơm nước vào hôm nay', 'Chờ triều lên, mở cống lấy nước', 'Không làm lần này']);
      expect(parseChooseAction(b.actions.first.id), (taskId: 'cho_nuoc', optionId: 'bom', day: day));
      expect(b.payload, 'viec:cho_nuoc');
    });

    test('việc mức theo dõi không vào bản tin sáng (chỉ hiện trong app và widget)', () async {
      final b = _of(await _plans(_data(), day, catalog: _catalogWith(level: 'theo_doi')), NotifKind.brief)!;
      expect(b.body, isNot(contains('cho nước')));
      expect(b.actions, isEmpty);
      expect(b.payload, isNull);
    });

    test('lý do có chữ gạch chân thì thông báo chỉ giữ chữ, bỏ dấu [[…]]', () async {
      final c = _catalogWith(level: 'khan', reason: 'Ruộng [[et|thiếu nước]] {water_deficit_7d} mm.');
      final u = _of(await _plans(_data(), day, catalog: c), NotifKind.urgent)!;
      expect(u.body, startsWith('Ruộng thiếu nước 26 mm.'));
      expect(u.body, isNot(contains('[[')));
    });

    test('đã chọn phương án thì bỏ nút, ghi lựa chọn', () async {
      final choices = MemoryChoiceStore()..save(Choice('cho_nuoc', 'cong', day));
      final b = _of(await _plans(_data(), day, choices: choices), NotifKind.brief)!;
      expect(b.actions, isEmpty);
      expect(b.body, contains('Đã chọn: Chờ triều lên, mở cống lấy nước.'));
    });

    test('không có nguy cơ bệnh thì không nhắc bệnh; có thì thêm một dòng', () async {
      expect(_of(await _plans(_data(), day), NotifKind.brief)!.body, isNot(contains('Bệnh')));
      final withRisk = _of(await _plans(_data(risks: [_risk('dao_on', 'chuan_bi')]), day), NotifKind.brief)!;
      expect(withRisk.body, contains('Bệnh: dễ bị đạo ôn tuần này.'));
    });

    test('có dự báo đủ số thì thêm dòng trời 3 ngày tới; thiếu số thì không đoán', () async {
      // Sample file lacks max temperature: no weather line.
      expect(_of(await _plans(_data(), day), NotifKind.brief)!.body, isNot(contains('Trời:')));
      final j = _json('assets/sample/daily-indices.example.json');
      for (final (i, d) in ((j['forecast'] as Map)['days'] as List).indexed) {
        (d as Map)['t_max'] = 30 + i;
      }
      final b = _of(await _plans(DailyIndices.fromJson(j), day), NotifKind.brief)!;
      // Only days after the computation date (1/10): 2/10 and 3/10.
      expect(b.body, contains('Trời: 2 ngày tới mưa khoảng 1 mm, 24–32 °C.'));
    });

    test('mốc quyết định có biểu tượng 3 nhánh', () async {
      final d = _of(await _plans(_data(), DateTime(2026, 11, 10)), NotifKind.decision)!;
      expect(d.picture?.decision, isTrue);
    });

    test('không có việc thì báo chưa có việc gấp, không có nút', () async {
      final b = _of(await _plans(_data(set: {'water_deficit_7d': 0}), day), NotifKind.brief)!;
      expect(b.body, contains('Hôm nay chưa có việc gấp.'));
      expect(b.actions, isEmpty);
    });
  });

  test('mức theo dõi không gửi gì riêng; khẩn thì gửi ngay', () async {
    final watch = await _plans(_data(risks: [_risk('dao_on', 'theo_doi')]), day);
    expect(_of(watch, NotifKind.urgent), isNull);
    final urgent = _of(await _plans(_data(risks: [_risk('bac_la', 'khan')]), day), NotifKind.urgent)!;
    expect(urgent.title, 'Làm ngay · Dễ bị bạc lá vi khuẩn');
    expect(urgent.at, isNull);
    // Disease alert: small disease photo on the right, expands to a big picture.
    expect(urgent.picture?.asset, 'assets/knowledge/benh-bac-la-1.webp');
    expect(urgent.bigPicture, isTrue);
    expect(urgent.status, FieldStatus.act);
  });

  group('demo: thông báo theo ngày giả lập (mục 11.1)', () {
    test('lịch tính từ đầu ngày giả lập: bản tin mang đúng ngày đó và được gửi ngay, không hẹn theo giờ máy', () async {
      final demoDay = DateTime(2019, 12, 3);
      final b = _of(await _plans(_data(), day, now: demoDay), NotifKind.brief)!;
      expect(b.at, DateTime(2019, 12, 3, 5, 30));
      expect(b.title, startsWith('Bản tin sáng 3/12'));
      expect(deliverNow(b, simulated: true), isTrue);
      // Real app: the bulletin is still scheduled.
      expect(deliverNow(b, simulated: false), isFalse);
    });

    test('thông báo không có giờ hẹn (khẩn) thì gửi ngay ở cả hai chế độ', () async {
      final u = _of(await _plans(_data(), day, catalog: _catalogWith(level: 'khan')), NotifKind.urgent)!;
      expect(deliverNow(u, simulated: false), isTrue);
      expect(deliverNow(u, simulated: true), isTrue);
    });

    test('bấm nút chọn phương án: lưu vào chỗ lưu của app với ngày ghi trong nút (ngày demo)', () async {
      final store = MemoryChoiceStore();
      final b = _of(await _plans(_data(), DateTime(2019, 12, 3)), NotifKind.brief);
      final action = b?.actions.firstOrNull;
      final id = action?.id ?? chooseActionId('cho_nuoc', 'bom', DateTime(2019, 12, 3));
      final saved = await handleNotificationResponse(
        NotificationResponse(notificationResponseType: NotificationResponseType.selectedNotificationAction, actionId: id),
        save: store.save,
      );
      expect(saved, isTrue);
      final got = await store.latestAsOf(DateTime(2019, 12, 3));
      expect(got.values.single.chosenOn, DateTime(2019, 12, 3));
      // Tapping the notification body (not an option button) saves nothing.
      expect(
        await handleNotificationResponse(
          const NotificationResponse(notificationResponseType: NotificationResponseType.selectedNotification, payload: 'viec:cho_nuoc'),
          save: store.save,
        ),
        isFalse,
      );
    });
  });

  group('mốc quyết định', () {
    test('mốc mở mà chưa chọn: có thông báo kèm số ngày tới gặt', () async {
      final d = await _plans(_data(), DateTime(2026, 11, 10));
      expect(_of(d, NotifKind.decision)!.body, 'Còn khoảng 20 ngày là gặt.');
    });

    test('đã chọn cách làm: không nhắc nữa', () async {
      final decisions = MemoryDecisionStore()
        ..save(DecisionRecord(
          harvestOn: DateTime(2026, 11, 30), optionKey: 'A', crop: 'lua', sow: DateTime(2026, 12, 10),
          harvest: DateTime(2027, 3, 15), chosenOn: DateTime(2026, 11, 10), source: 'ai'));
      expect(_of(await _plans(_data(), DateTime(2026, 11, 11), decisions: decisions), NotifKind.decision), isNull);
    });
  });

  test('thông báo ghim khi mặn dự báo vượt ngưỡng', () async {
    expect(_of(await _plans(_data(), day), NotifKind.pinned), isNull);
    final p = _of(await _plans(_data(set: {'salinity_forecast_max': 3.2}), day), NotifKind.pinned)!;
    expect(p.title, 'Mặn dự báo tại cống gần ruộng: 3,2 phần ngàn');
  });

  test('chưa có số liệu thì không gửi gì', () async {
    expect(await _plans(_data(), DateTime(2026, 9, 1)), isEmpty);
  });

  test('mã nút không phải chọn phương án thì bỏ qua', () {
    expect(parseChooseAction('moc'), isNull);
    expect(parseChooseAction(null), isNull);
  });

  test('mã nút mang ngày của đồng hồ dùng chung (demo: ngày đang tua tới); mã cũ không ngày vẫn đọc được', () {
    final id = chooseActionId('cho_nuoc', 'bom', DateTime(2025, 3, 7));
    expect(id, 'chon|cho_nuoc|bom|2025-03-07');
    expect(parseChooseAction(id), (taskId: 'cho_nuoc', optionId: 'bom', day: DateTime(2025, 3, 7)));
    expect(parseChooseAction('chon|cho_nuoc|bom'), (taskId: 'cho_nuoc', optionId: 'bom', day: null));
  });

  group('chống gửi lại', () {
    const p = NotifPlan(kind: NotifKind.urgent, title: '⚠ Cho nước', body: 'Thiếu nước', payload: 'viec:cho_nuoc');
    final day = DateTime(2026, 10, 1);

    test('cùng ngày, cùng thông báo thì cùng khóa, kể cả khi thân và nút đổi (vừa chọn phương án)', () {
      const chosen = NotifPlan(kind: NotifKind.urgent, title: '⚠ Cho nước', body: 'Thiếu nước\nĐã chọn: bơm', payload: 'viec:cho_nuoc');
      expect(sentKey(day, chosen), sentKey(day, p));
    });

    test('sang ngày mới hoặc việc khác thì gửi lại', () {
      expect(sentKey(DateTime(2026, 10, 2), p), isNot(sentKey(day, p)));
      const other = NotifPlan(kind: NotifKind.urgent, title: '⚠ Rút nước', body: '', payload: 'viec:rut_nuoc');
      expect(sentKey(day, other), isNot(sentKey(day, p)));
    });
  });
}
