// Autoplay demo: 366 days in about 20 seconds, pausing 5 seconds at each next-season
// decision milestone and each new task the farmer needs to do, then playing on.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/app/providers.dart';
import 'package:app/demo/demo_source.dart';
import 'package:app/demo/event_days.dart';
import 'package:app/demo/scrubber.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/latest_only_notifications.dart';
import 'package:app/platform/services.dart';
import 'package:app/ui/demo_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_pack.dart';

KnowledgeCatalog _catalog() =>
    KnowledgeCatalog.fromJson(jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);

/// Fake tick counter, to measure play time without waiting on real time.
class _CountingTicker implements Ticker {
  void Function()? onTick;
  @override
  void start(void Function() f) => onTick = f;
  @override
  void stop() => onTick = null;
}

class _FakeDelay implements Delay {
  void Function()? action;
  @override
  void after(Duration d, void Function() f) => action = f;
  @override
  void cancel() => action = null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  latestOnlyTests();

  test('gói thật Trà Cú: dừng ở 3 mốc chọn cách làm vụ tới và mỗi lần có việc mới', () async {
    final src = DemoIndicesSource(rootBundle, fieldId: 'thua-mau');
    final events = await findDemoEvents(source: src, catalog: _catalog(), days: (await src.manifest()).days);
    String iso(DateTime d) => d.toIso8601String().substring(0, 10);
    expect([for (final e in events) '${iso(e.day)} ${e.kind.name} ${e.names.join(',')}'], [
      '2019-09-01 decision ',
      '2019-11-02 task Rút nước phơi ruộng',
      '2019-12-06 task Cho nước vào ruộng',
      '2019-12-13 task Trữ nước ngọt vào ruộng',
      '2019-12-16 decision ',
      '2019-12-22 task Tháo cạn nước trước khi gặt',
      '2020-03-02 task Cho nước vào ruộng,Trữ nước ngọt vào ruộng',
      '2020-03-18 task Cho nước vào ruộng',
      '2020-04-05 decision ',
      '2020-04-11 task Tháo cạn nước trước khi gặt',
      '2020-04-30 task Chờ mưa rồi mới sạ',
      '2020-05-16 task Chờ mưa rồi mới sạ',
      '2020-05-25 task Chờ mưa rồi mới sạ',
      '2020-08-05 task Rút nước phơi ruộng',
      '2020-08-26 task Cho nước vào ruộng',
    ]);
  });

  test('chạy hết năm mất khoảng 20 giây, chưa tính 5 giây dừng ở mỗi sự kiện', () async {
    final src = DemoIndicesSource(rootBundle, fieldId: 'thua-mau');
    final m = await src.manifest();
    final events = await findDemoEvents(source: src, catalog: _catalog(), days: m.days);
    final ticker = _CountingTicker();
    final delay = _FakeDelay();
    final s = Scrubber(
      first: m.start, last: m.end, onDay: (_) {}, ticker: ticker, delay: delay, hold: eventHold,
      eventDays: [for (final e in events) e.day],
    )..speed = autoPlayDaysPerTick;
    var ticks = 0, holds = 0;
    s.play();
    while (s.playing) {
      if (s.holdingAt != null) {
        holds++;
        delay.action!();
      } else {
        ticks++;
        ticker.onTick!();
      }
    }
    final running = autoPlayInterval * ticks;
    expect(s.day, m.end);
    // The pack's first day (1/9/2019) is also an event, but the demo already opens on it so it does not pause again.
    expect(holds, events.where((e) => e.day.isAfter(m.start)).length);
    expect(running.inMilliseconds, inInclusiveRange(19000, 21000));
    // ignore: avoid_print
    print('Demo: chạy ${running.inMilliseconds / 1000} giây + dừng ${holds * eventHold.inSeconds} giây');
  });

  testWidgets('thanh demo tự chạy, dừng ở mốc và ghi tên sự kiện, 5 giây sau chạy tiếp', (tester) async {
    DateTime d(int day) => DateTime(2026, 11, day);
    final days = [for (var i = 6; i <= 12; i++) d(i)];
    final pack = packOf(days, edit: (day, j) {
      if (!day.isBefore(d(11))) {
        j['disease_risk'] = [
          {'disease': 'bac_la', 'level': 'khan', 'days_in_condition': 5, 'confidence': {'level': 'vua', 'reason': ''}},
        ];
      }
    });
    final container = ProviderContainer(overrides: [
      demoModeProvider.overrideWithValue(true),
      demoSourceProvider.overrideWithValue(DemoIndicesSource(pack, fieldId: 'thua-mau')),
      catalogProvider.overrideWith((ref) async => _catalog()),
      notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
      widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
    ]);
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await startDemoIfEnabled(container);
      await container.read(scrubberProvider.future);
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: Center(child: DemoBar())),
      ),
    ));
    await tester.pump();
    expect(find.text('Ngày 6/11/2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('demo-event')), findsNothing);

    // Autoplays 2 seconds after launch; 2 days every 110 ms: 8/11, then stops exactly at the 9/11 milestone.
    await tester.pump(demoAutoStartDelay);
    await tester.pump(autoPlayInterval);
    await tester.pump(autoPlayInterval);
    expect(find.text('Ngày 9/11/2026'), findsOneWidget);
    expect(find.text('Chọn cách làm vụ tới'), findsOneWidget);

    // Paused: more ticks do not change the day.
    await tester.pump(autoPlayInterval * 5);
    expect(find.text('Ngày 9/11/2026'), findsOneWidget);

    // After 5 seconds it plays on and stops at the first day with an urgent disease.
    await tester.pump(eventHold);
    await tester.pump(autoPlayInterval);
    expect(find.text('Ngày 11/11/2026'), findsOneWidget);
    expect(find.textContaining('Bệnh khẩn: '), findsOneWidget);

    // Pressing pause stops autoplay for good.
    await tester.tap(find.byKey(const ValueKey('demo-play')));
    await tester.pump(eventHold + autoPlayInterval * 5);
    expect(find.text('Ngày 11/11/2026'), findsOneWidget);
    expect(find.byKey(const ValueKey('demo-event')), findsNothing);
  });
}

class _SlowNotifications implements NotificationService {
  final sent = <DateTime>[];
  Completer<void>? gate;

  @override
  Future<void> publish(DayResult r) async {
    gate = Completer<void>();
    await gate!.future;
    sent.add(r.day);
  }
}

DayResult _r(int day) =>
    DayResult(day: DateTime(2026, 9, day), indices: null, tasks: const [], diseaseAlerts: const [], status: FieldStatus.noData);

void latestOnlyTests() {
  test('thông báo: đang gửi dở thì chỉ giữ ngày mới nhất; lần cuối luôn được gửi', () async {
    final slow = _SlowNotifications();
    final n = LatestOnlyNotificationService(slow);
    final first = n.publish(_r(1));
    for (var d = 2; d <= 9; d++) {
      unawaited(n.publish(_r(d)));
    }
    await Future<void>.delayed(Duration.zero);
    slow.gate!.complete(); // day 1 done, then send the latest day (9), skipping 2–8
    await Future<void>.delayed(Duration.zero);
    slow.gate!.complete();
    await first;
    expect(slow.sent, [DateTime(2026, 9, 1), DateTime(2026, 9, 9)]);
  });
}
