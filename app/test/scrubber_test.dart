import 'dart:convert';
import 'dart:io';

import 'package:app/app/providers.dart';
import 'package:app/data/choice_store.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/task_log.dart';
import 'package:app/demo/demo_source.dart';
import 'package:app/demo/event_days.dart';
import 'package:app/demo/scrubber.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/services.dart';
import 'package:app/platform/throttled_widget_bridge.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_pack.dart';

/// Fake timer: the test calls [fire] instead of waiting 5 real seconds.
class FakeDelay implements Delay {
  Duration? pending;
  void Function()? _action;

  @override
  void after(Duration duration, void Function() action) {
    pending = duration;
    _action = action;
  }

  @override
  void cancel() {
    pending = null;
    _action = null;
  }

  void fire() {
    final a = _action;
    cancel();
    a?.call();
  }
}

/// Fake tick: the test calls [tick] instead of waiting on real time.
class FakeTicker implements Ticker {
  void Function()? _onTick;
  bool get running => _onTick != null;

  @override
  void start(void Function() onTick) => _onTick = onTick;

  @override
  void stop() => _onTick = null;

  void tick([int n = 1]) {
    for (var i = 0; i < n; i++) {
      _onTick?.call();
    }
  }
}

DateTime _d(int month, int day) => DateTime(2026, month, day);

KnowledgeCatalog _catalog() =>
    KnowledgeCatalog.fromJson(jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('thanh tua', () {
    late FakeTicker ticker;
    late List<DateTime> told;

    Scrubber make({List<DateTime> events = const [], DateTime? day}) {
      ticker = FakeTicker();
      told = [];
      return Scrubber(first: _d(9, 1), last: _d(9, 30), onDay: told.add, ticker: ticker, eventDays: events, day: day);
    }

    test('tốc độ k ngày mỗi nhịp: sau n nhịp tới ngày đầu cộng n·k; đã dừng thì nhịp không đổi ngày', () {
      final s = make()..speed = 3;
      s.play();
      ticker.tick(4);
      expect(s.day, _d(9, 13));
      expect(told, [_d(9, 4), _d(9, 7), _d(9, 10), _d(9, 13)]);

      s.pause();
      expect(ticker.running, isFalse);
      ticker.tick(2);
      expect(s.day, _d(9, 13));
    });

    test('tự dừng ở ngày sự kiện; bấm chạy lại thì đi tiếp; tua thẳng thì không dừng giữa đường', () {
      final s = make(events: [_d(9, 5), _d(9, 20)])..speed = 3;
      s.play();
      ticker.tick(); // 4/9
      ticker.tick(); // would be 7/9, but 5/9 has an event
      expect((s.day, s.playing), (_d(9, 5), false));

      s.play();
      ticker.tick();
      expect(s.day, _d(9, 8)); // does not stop again on 5/9 itself

      s.seek(_d(9, 25)); // passes 20/9 without stopping
      expect(s.day, _d(9, 25));
      expect(told.last, _d(9, 25));
      expect(s.nextEvent, isNull);

      s.seek(_d(9, 2));
      s.seekNextEvent();
      expect(s.day, _d(9, 5));
    });

    test('không ra ngoài ngày đầu, ngày cuối; tới ngày cuối thì dừng', () {
      final s = make(day: _d(9, 27))..speed = 7;
      s.play();
      ticker.tick();
      expect((s.day, s.playing), (_d(9, 30), false));
      s.play(); // already on the last day: no more playing
      expect(s.playing, isFalse);

      s.seek(_d(8, 1));
      expect(s.day, _d(9, 1));
      s.seek(_d(12, 1));
      expect(s.day, _d(9, 30));
      expect(() => s.speed = 0, throwsArgumentError);
    });
  });

  group('demo tự chạy: dừng ở sự kiện rồi chạy tiếp', () {
    late FakeTicker ticker;
    late FakeDelay delay;
    late List<DateTime> told;

    Scrubber make(List<DateTime> events) {
      ticker = FakeTicker();
      delay = FakeDelay();
      told = [];
      return Scrubber(
        first: _d(9, 1), last: _d(9, 30), onDay: told.add, ticker: ticker, eventDays: events,
        hold: const Duration(seconds: 5), delay: delay,
      )..speed = 2;
    }

    test('tới ngày sự kiện thì dừng đúng ngày đó 5 giây, hết giờ tự chạy tiếp tới cuối', () {
      final s = make([_d(9, 6)]);
      s.play();
      ticker.tick(2); // 3/9, 5/9
      ticker.tick(); // would be 7/9, but stops exactly on event day 6/9
      expect((s.day, s.holdingAt, s.playing, ticker.running), (_d(9, 6), _d(9, 6), true, false));
      expect(delay.pending, const Duration(seconds: 5));
      delay.fire();
      expect((s.holdingAt, ticker.running), (null, true));
      ticker.tick(20);
      expect((s.day, s.playing), (_d(9, 30), false));
      expect(told, [_d(9, 3), _d(9, 5), _d(9, 6), for (var d = 8; d <= 30; d += 2) _d(9, d)]);
    });

    test('bấm dừng lúc đang chờ thì không tự chạy lại', () {
      final s = make([_d(9, 6)]);
      s.play();
      ticker.tick(3);
      expect(s.holdingAt, _d(9, 6));
      s.pause();
      delay.fire();
      expect((s.playing, s.holdingAt, ticker.running), (false, null, false));
    });

    test('báo cho giao diện mỗi lần đổi ngày và lúc dừng ở sự kiện', () {
      final s = make([_d(9, 6)]);
      var n = 0;
      s.addListener(() => n++);
      s.play(); // 1
      ticker.tick(3); // 3 days + 1 while paused
      expect(n, 5);
    });
  });

  group('ngày sự kiện', () {
    // Sample file: sown 27/8, 95-day season, so the decision milestone opens on 9/11 (21 days ahead).
    // Every day has a watering task (prepare level), so after 3 days in a row (8/11) there is a reminder.
    final days = [for (var d = 6; d <= 12; d++) _d(11, d)];
    MapBundle pack() => packOf(days, edit: (day, j) {
          if (!day.isBefore(_d(11, 11))) {
            j['disease_risk'] = [
              {'disease': 'bac_la', 'level': 'khan', 'days_in_condition': 5, 'confidence': {'level': 'vua', 'reason': ''}},
            ];
          }
        });

    test('dừng ở ngày có việc mới, ngày mở mốc, ngày đầu có bệnh khẩn; nhắc lại thì không; tính trước không đăng gì', () async {
      final notif = RecordingNotificationService();
      final widget = RecordingWidgetBridge();
      final found = await findEventDays(
        source: DemoIndicesSource(pack(), fieldId: 'thua-mau'),
        catalog: _catalog(),
        l10n: lookupAppLocalizations(const Locale('vi')),
        days: days,
        notifications: notif,
        widget: widget,
      );
      // The first day already has a watering task (new compared to before the pack); 8/11 only reminds an old task, so no pause.
      expect(found, [_d(11, 6), _d(11, 9), _d(11, 11)]);
      final events = await findDemoEvents(
        source: DemoIndicesSource(pack(), fieldId: 'thua-mau'),
        catalog: _catalog(),
        days: days,
      );
      expect(events.map((e) => e.kind), [DemoEventKind.task, DemoEventKind.decision, DemoEventKind.urgentDisease]);
      expect(events.first.names, ['Cho nước vào ruộng']);
      expect(events.last.names.single, isNotEmpty);
      expect(notif.published, isEmpty);
      expect(widget.updates, isEmpty);
    });

    test('qua provider: thanh tua đọc ngày sự kiện của gói, tua lùi thì kết quả khớp lần tính mới', () async {
      final c = ProviderContainer(overrides: [
        demoModeProvider.overrideWithValue(true),
        demoSourceProvider.overrideWithValue(DemoIndicesSource(pack(), fieldId: 'thua-mau')),
        notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
        widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
      ]);
      addTearDown(c.dispose);
      await startDemoIfEnabled(c);
      final s = await c.read(scrubberProvider.future);
      expect((s.first, s.last, s.day), (_d(11, 6), _d(11, 12), _d(11, 6)));
      expect(s.eventDays, [_d(11, 6), _d(11, 9), _d(11, 11)]);
      expect((s.speed, s.hold), (autoPlayDaysPerTick, eventHold));

      s.seek(_d(11, 12));
      expect((await c.read(todayResultProvider.future)).day, _d(11, 12));
      s.seek(_d(11, 9));
      final back = await c.read(todayResultProvider.future);

      final fresh = await UpdateEngine(
        source: DemoIndicesSource(pack(), fieldId: 'thua-mau'),
        catalog: _catalog(),
        notifications: RecordingNotificationService(),
        widget: RecordingWidgetBridge(),
        choiceStore: MemoryChoiceStore(),
        decisionStore: MemoryDecisionStore(),
        taskLog: MemoryTaskLog(),
      ).compute(_d(11, 9));
      expect(back.day, fresh.day);
      expect(back.indices!.date, fresh.indices!.date);
      expect(back.tasks.map((t) => t.template.id), fresh.tasks.map((t) => t.template.id));
      expect(back.diseaseAlerts.map((a) => a.disease), fresh.diseaseAlerts.map((a) => a.disease));
      expect((back.status, back.decisionPending), (fresh.status, fresh.decisionPending));
    });
  });

  testWidgets('widget làm mới tối đa một lần mỗi 400 ms; lần cuối luôn được gửi', (tester) async {
    final inner = RecordingWidgetBridge();
    final bridge = ThrottledWidgetBridge(inner);
    DayResult r(DateTime d) =>
        DayResult(day: d, indices: null, tasks: const [], diseaseAlerts: const [], status: FieldStatus.noData);

    final days = [for (var i = 0; i < 20; i++) DateTime(2026, 10, 1 + i)];
    for (final d in days) {
      await bridge.update(r(d)); // 20 times in 1 second, like dragging the scrubber
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(inner.updates.length, lessThanOrEqualTo(3));
    expect(inner.updates.first.day, days.first);

    await tester.pump(const Duration(seconds: 1)); // release
    expect(inner.updates.last.day, days.last);
    expect(inner.updates.length, lessThanOrEqualTo(4));
  });
}
