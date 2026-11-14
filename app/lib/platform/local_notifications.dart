import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/clock.dart';
import '../data/choice_store.dart';
import '../data/notif_log.dart';
import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';
import 'notif_bitmaps.dart';
import 'notification_plan.dart';
import 'services.dart';

/// Small notification icon: `android/app/src/main/res/drawable/ic_stat_tro_ly.xml`.
const notifIcon = 'ic_stat_tro_ly';

/// Notification accent color by level (small icon, app name). Notifications may sit on Android's light
/// background, so use darker colors than in-app for visibility. Color always comes with the level word in the title.
Color notifColor(FieldStatus? status) => switch (status) {
      FieldStatus.act => const Color(0xFFD2553A),
      FieldStatus.watch => const Color(0xFFC98A1E),
      _ => const Color(0xFF5E8C3A),
    };

/// Expanded bulletin lines: the word before the colon is bold ("**Bệnh:** dễ bị …").
String notifHtmlLine(String line) {
  String esc(String t) => t.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');
  final i = line.indexOf(': ');
  if (i <= 0 || i > 24) return esc(line);
  return '<b>${esc(line.substring(0, i + 1))}</b>${esc(line.substring(i + 1))}';
}

/// Posts real notifications with flutter_local_notifications (§7.2).
class LocalNotificationService implements NotificationService {
  LocalNotificationService(
    this._catalog, {
    NotifLog? sentLog,
    this.onChoiceSaved,
    this.onOpen,
    this.briefMinutes,
    this.saveChoice,
    this.simulatedDay,
  }) : _sent = sentLog ?? SqfliteNotifLog();

  /// Saves the option the farmer picked via a notification button while the app is open, through the app's own store
  /// (the demo stores in memory). Null saves to SQLite as when the app is closed.
  final Future<void> Function(Choice choice)? saveChoice;

  /// Demo mode: the scrubber day. Notification scheduling uses this day instead of device time, and that day's
  /// bulletin shows immediately (scrubbing to day D shows day D's bulletin; §11.1). Null in the real app.
  final DateTime Function()? simulatedDay;

  /// Bulletin time picked by the farmer (minutes from midnight), re-read on every post; null is the default.
  final Future<int?> Function()? briefMinutes;

  final Future<KnowledgeCatalog> _catalog;
  final NotifLog _sent;

  /// Called after the farmer taps an option button while the app is open, so screens recompute.
  final void Function()? onChoiceSaved;

  /// Called when the farmer taps the notification body or an open-screen button (e.g. "Xem 3 cách") while the app is running,
  /// with the screen name to open (`viec:<code>`, `benh:<code>`, `moc`).
  final void Function(String target)? onOpen;
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init(KnowledgeCatalog catalog) async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation(catalog.notifications.timezone));
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings(notifIcon)),
      onDidReceiveNotificationResponse: (r) async {
        if (await handleNotificationResponse(r, save: saveChoice)) {
          onChoiceSaved?.call();
          return;
        }
        final target = openTargetOf(r.actionId, r.payload);
        if (target != null) onOpen?.call(target);
      },
      onDidReceiveBackgroundNotificationResponse: handleNotificationResponse,
    );
    _ready = true;
  }

  /// Screen to open if the app was just launched by tapping a notification while closed.
  Future<String?> launchTarget() async {
    await _init(await _catalog);
    final details = await _plugin.getNotificationAppLaunchDetails();
    final r = details?.notificationResponse;
    if (details?.didNotificationLaunchApp != true || r == null) return null;
    // Option buttons do not open the app; if present, it was already saved by the background handler.
    if (parseChooseAction(r.actionId) != null) return null;
    return openTargetOf(r.actionId, r.payload);
  }

  /// Requests notification permission (required from Android 13). Called by the setup screen (§7.3).
  Future<bool> requestPermission() async {
    await _init(await _catalog);
    return await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission() ??
        false;
  }

  @override
  Future<void> publish(DayResult result) async {
    final catalog = await _catalog;
    await _init(catalog);
    final l = lookupAppLocalizations(const Locale('vi'));
    // Bulletin time is Vietnam time (knowledge base), not the device time zone: emulators often use UTC,
    // where 5:30 device time is 12:30 p.m. in Vietnam. [now] and the scheduled time are both wall-clock in that zone.
    final local = tz.TZDateTime.now(tz.local);
    final sim = simulatedDay?.call();
    final now = sim != null
        ? DateTime(sim.year, sim.month, sim.day)
        : DateTime(local.year, local.month, local.day, local.hour, local.minute, local.second);
    final plans = planNotifications(result, catalog, l, now: now, briefMinutes: await briefMinutes?.call());

    // Remove old notifications of types gone today (e.g. no longer urgent, plan already picked at the milestone).
    final kinds = {for (final p in plans) p.kind};
    for (final k in NotifKind.values.where((k) => !kinds.contains(k))) {
      await _plugin.cancel(id: k.id);
      await _sent.clear(k.id);
    }
    for (final p in plans) {
      final at = p.at;
      // The shared update function runs several times a day; the same notification is sent only once.
      final key = sentKey(result.day, p);
      final showNow = deliverNow(p, simulated: sim != null);
      if (showNow && await _sent.lastSent(p.kind.id) == key) continue;
      final picture = p.picture == null ? null : await notifPictureBytes(p.picture!);
      final details = NotificationDetails(android: notifAndroidDetails(p, l, picture));
      final body = p.collapsed ?? p.body;
      if (showNow || at == null) {
        await _plugin.show(id: p.kind.id, title: p.title, body: body, notificationDetails: details, payload: p.payload);
        await _sent.markSent(p.kind.id, key);
      } else {
        // Do not cancel before scheduling: that would also remove this morning's bulletin already on the device.
        // Rescheduling with the same id replaces the old schedule, and replaces the old bulletin when it fires.
        await _plugin.zonedSchedule(
          id: p.kind.id,
          scheduledDate: tz.TZDateTime(tz.local, at.year, at.month, at.day, at.hour, at.minute),
          notificationDetails: details,
          // No exact alarm permission needed; Android may shift it a few minutes to save battery.
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          title: p.title,
          body: body,
          payload: p.payload,
        );
      }
    }
  }

}

/// How Android renders a notification (style A): the system's standard style, no custom frame.
/// The small picture on the right is [picture] (task icon or disease photo); the expanded bulletin is line by line;
/// disease alerts expand to a big picture; the subtext shows season and day in season; with a season progress bar.
AndroidNotificationDetails notifAndroidDetails(NotifPlan p, AppLocalizations l, Uint8List? picture) {
  final (channel, name, importance) = switch (p.kind) {
    NotifKind.brief => ('ban_tin', l.channelBrief, Importance.defaultImportance),
    NotifKind.urgent => ('khan', l.channelUrgent, Importance.max),
    NotifKind.decision => ('moc', l.channelDecision, Importance.high),
    NotifKind.remind => ('nhac_lai', l.channelRemind, Importance.defaultImportance),
    NotifKind.pinned => ('ghim', l.channelPinned, Importance.low),
  };
  final bitmap = picture == null ? null : ByteArrayAndroidBitmap(picture);
  final StyleInformation style;
  if (p.bigPicture && bitmap != null) {
    style = BigPictureStyleInformation(bitmap, contentTitle: p.title, summaryText: p.body, hideExpandedLargeIcon: true);
  } else if (p.lines.isNotEmpty) {
    style = InboxStyleInformation(
      [for (final line in p.lines) notifHtmlLine(line)],
      htmlFormatLines: true,
      contentTitle: p.title,
    );
  } else {
    style = BigTextStyleInformation(p.body);
  }
  final progress = p.progress;
  return AndroidNotificationDetails(
    channel,
    name,
    importance: importance,
    priority: p.kind == NotifKind.urgent ? Priority.max : Priority.defaultPriority,
    // Monochrome leaf icon; accent color by level (§8.11).
    icon: notifIcon,
    color: notifColor(p.status),
    largeIcon: bitmap,
    subText: p.subText,
    showProgress: progress != null,
    maxProgress: progress?.$2 ?? 0,
    progress: progress?.$1 ?? 0,
    // Updating the text of a visible notification (e.g. after picking an option) does not alert again.
    onlyAlertOnce: true,
    ongoing: p.kind == NotifKind.pinned,
    autoCancel: p.kind != NotifKind.pinned,
    styleInformation: style,
    actions: [
      for (final a in p.actions) AndroidNotificationAction(a.id, a.label, showsUserInterface: a.id == 'moc'),
    ],
  );
}

/// Show now instead of scheduling: notifications with no time, or the morning bulletin while simulating a day (demo).
bool deliverNow(NotifPlan p, {required bool simulated}) => p.at == null || (simulated && p.kind == NotifKind.brief);

/// The farmer tapped a notification button, even while the app is closed. Option buttons save immediately
/// with the date encoded in the button id (§8.1); tapping the notification body opens the app.
/// [save]: the open app's store (the demo stores in memory). When the app is closed, save to SQLite, except in the demo:
/// demo picks live only in memory and must never leak into real data (2019–2020 dates).
/// Returns true if an option was saved.
@pragma('vm:entry-point')
Future<bool> handleNotificationResponse(NotificationResponse response, {Future<void> Function(Choice choice)? save}) async {
  final choice = parseChooseAction(response.actionId);
  if (choice == null) return false;
  // The pick date is the shared clock's date when tasks were computed (encoded in the button id), not device time.
  final c = Choice(choice.taskId, choice.optionId, choice.day ?? const SystemClock().today());
  if (save != null) {
    await save(c);
  } else if (!const bool.fromEnvironment('DEMO')) {
    await SqfliteChoiceStore().save(c);
  } else {
    return false;
  }
  debugPrint('[thông báo] đã lưu phương án ${c.optionId} cho việc ${c.taskId}, ngày ${c.chosenOn}');
  return true;
}

/// Screen to open from a notification tap: the "Xem 3 cách" button opens the 3-plans screen,
/// tapping the body opens the screen in the payload. Option buttons open nothing.
String? openTargetOf(String? actionId, String? payload) {
  if (actionId == 'moc') return 'moc';
  if (actionId != null && actionId.isNotEmpty) return null;
  return payload == null || payload.isEmpty ? null : payload;
}
