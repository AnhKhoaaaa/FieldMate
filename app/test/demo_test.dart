import 'dart:convert';

import 'package:app/app/providers.dart';
import 'package:app/data/choice_store.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/task_log.dart';
import 'package:app/demo/demo_source.dart';
import 'package:app/platform/background.dart';
import 'package:app/platform/services.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_pack.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('đọc gói demo', () {
    test('luật không nhìn trước; ngày thiếu file thì dùng bản trước; file sai thửa bị bỏ', () async {
      final src = DemoIndicesSource(smallPack(), fieldId: 'thua-mau');
      expect(await src.latestAsOf(DateTime(2026, 9, 30)), isNull);
      expect((await src.latestAsOf(DateTime(2026, 10, 1)))!.date, DateTime(2026, 10, 1));
      expect((await src.latestAsOf(DateTime(2026, 10, 2)))!.date, DateTime(2026, 10, 1));
      expect((await src.latestAsOf(DateTime(2026, 10, 3)))!.date, DateTime(2026, 10, 3));
      expect((await src.latestAsOf(DateTime(2026, 10, 9)))!.date, DateTime(2026, 10, 3));
    });

    test('gói đóng gói trong assets/demo/ là gói thật Trà Cú 2019–2020, đọc được đủ 366 ngày', () async {
      final src = DemoIndicesSource(rootBundle, fieldId: 'thua-mau');
      final m = await src.manifest();
      expect(m.days, hasLength(366));
      expect(m.fileFor(m.start), 'fields/thua-mau/2019-09-01.json');
      expect((await src.latestAsOf(m.start))!.date, m.start);
      expect((await src.latestAsOf(m.end))!.date, m.end);
      // Pack built from real NASA data (pipeline/demo/goi/tra-cu-2019-2020/), not synthetic data.
      expect(m.dataSource, 'power');
      expect(m.note ?? '', isNot(contains('Dữ liệu giả')));
      final raw = jsonDecode(await rootBundle.loadString('assets/demo/${m.fileFor(DateTime(2020, 1, 2))}'));
      expect(raw['_note'] ?? '', isNot(contains('Dữ liệu giả')));
      expect((raw['indices'] as Map).keys, containsAll(['field_water', 'rain_onset', 'consecutive_rice_seasons']));
    });
  });

  group('chế độ demo qua provider', () {
    late ProviderContainer c;
    late RecordingNotificationService notif;

    setUp(() {
      notif = RecordingNotificationService();
      c = ProviderContainer(overrides: [
        demoModeProvider.overrideWithValue(true),
        demoSourceProvider.overrideWithValue(DemoIndicesSource(smallPack(), fieldId: 'thua-mau')),
        notificationServiceProvider.overrideWithValue(notif),
        widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
      ]);
    });
    tearDown(() => c.dispose());

    test('demo đổi nguồn, chỗ lưu và lịch chạy nền; bản thật giữ nguyên', () {
      expect(c.read(indicesSourceProvider), isA<DemoIndicesSource>());
      expect(c.read(choiceStoreProvider), isA<MemoryChoiceStore>());
      expect(c.read(decisionStoreProvider), isA<MemoryDecisionStore>());
      expect(c.read(taskLogProvider), isA<MemoryTaskLog>());
      expect(c.read(hostingSyncerProvider), isNull);
      expect(c.read(backgroundSchedulerProvider), isA<WorkmanagerCanceller>());

      final real = ProviderContainer();
      addTearDown(real.dispose);
      expect(real.read(demoModeProvider), isFalse);
      expect(real.read(choiceStoreProvider), isA<SqfliteChoiceStore>());
      expect(real.read(backgroundSchedulerProvider), isA<WorkmanagerScheduler>());
    });

    test('mở app thì đồng hồ về ngày đầu của gói; đổi ngày thì kết quả tính lại', () async {
      expect((await c.read(todayResultProvider.future)).indices, isNull); // day not set yet

      await startDemoIfEnabled(c);
      expect(c.read(demoDayProvider), DateTime(2026, 10, 1));
      var r = await c.read(todayResultProvider.future);
      expect((r.day, r.indices!.date), (DateTime(2026, 10, 1), DateTime(2026, 10, 1)));

      c.read(demoDayProvider.notifier).set(DateTime(2026, 10, 4, 15, 30));
      r = await c.read(todayResultProvider.future);
      expect((r.day, r.indices!.date), (DateTime(2026, 10, 4), DateTime(2026, 10, 3)));

      c.read(demoDayProvider.notifier).set(DateTime(2026, 10, 2));
      r = await c.read(todayResultProvider.future);
      expect((r.day, r.indices!.date), (DateTime(2026, 10, 2), DateTime(2026, 10, 1)));
      // Every day change goes through the shared update function (runDay), so notifications are posted.
      expect(notif.published.map((p) => p.day), [DateTime(1970), DateTime(2026, 10, 1), DateTime(2026, 10, 4), DateTime(2026, 10, 2)]);
    });

    test('chọn phương án ở ngày demo thì lưu ngày demo; tua lùi thì chưa thấy lựa chọn đó', () async {
      c.read(demoDayProvider.notifier).set(DateTime(2026, 10, 3));
      await c.read(choicesProvider.future);
      await c.read(choicesProvider.notifier).choose('cho_nuoc', 'bom_hom_nay');
      expect(c.read(choicesProvider).value!['cho_nuoc']!.chosenOn, DateTime(2026, 10, 3));

      c.read(demoDayProvider.notifier).set(DateTime(2026, 10, 1));
      expect(await c.read(choicesProvider.future), isEmpty);
    });
  });
}
