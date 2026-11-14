import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';

import 'app/open_request.dart';
import 'app/providers.dart';
import 'l10n/app_localizations.dart';
import 'platform/local_notifications.dart';
import 'platform/push.dart';
import 'platform/widget_actions.dart';
import 'ui/app_shell.dart';
import 'ui/setup/setup_screen.dart';
import 'ui/theme/tokens.dart';
import 'ui/widgets/glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final container = ProviderContainer();
  // Demo mode (--dart-define=DEMO=true): set the clock to the pack's first day before drawing screens.
  // No-op in the real app.
  try {
    await startDemoIfEnabled(container);
  } catch (e) {
    debugPrint('[demo] không đọc được gói demo: $e');
  }
  // Notification permission and widget pinning: requested in step 4 of the first-run setup screen (§7.3).
  runApp(UncontrolledProviderScope(container: container, child: const TroLyMuaVuApp()));
  // Subscribe to the field's push messages. Not awaited, and errors (offline, no Google Play) must not
  // block the app: without push, background work still downloads data every day.
  // Firebase is only configured for Android; iPhone skips push. The demo does not use Firebase:
  // numbers come from the bundled pack, and pushes for the real field must not change the demo day.
  final demo = container.read(demoModeProvider);
  if (container.read(platformServicesProvider) && !demo) {
    // The field id is known after reading the field profile, or after the first field upload: when a new id appears,
    // subscribe to that field's topic and download right away.
    final push = FcmPushService(onDataUpdated: () => syncAndRefresh(container));
    container.listen<String>(fieldIdProvider, (before, id) {
      if (id.isEmpty || id == before) return;
      unawaited(push.subscribe(id).catchError((Object e) => debugPrint('[fcm] không đăng ký được: $e')));
      unawaited(_refresh(container, always: true));
    }, fireImmediately: true);
  }
  if (container.read(platformServicesProvider)) unawaited(_listenOpenRequests(container));
  // Daily background schedule (§7, §14), timed before the bulletin. Not awaited; errors do not block the app.
  unawaited(scheduleBackground(container));
  // Not awaited: screens show the on-device version first and recompute when the download finishes.
  unawaited(_refresh(container));
  // App returns from background: a new day may have started, or FCM downloaded a new version in the background process.
  AppLifecycleListener(onResume: () => unawaited(_refresh(container, always: true)));
}

/// Tapping a notification or widget opens the right screen (§7.1), whether the app is closed or running.
/// Option buttons on the widget run in the background without opening the app (widget_actions.dart).
Future<void> _listenOpenRequests(ProviderContainer container) async {
  void open(OpenTarget? t) => container.read(openRequestProvider.notifier).request(t);
  try {
    await HomeWidget.registerInteractivityCallback(widgetInteraction);
    HomeWidget.widgetClicked.listen((uri) => open(openTargetFromUri(uri)));
    open(openTargetFromUri(await HomeWidget.initiallyLaunchedFromHomeWidget()));
    final notifications = container.read(notificationServiceProvider);
    if (notifications is LocalNotificationService) open(parseOpenTarget(await notifications.launchTarget()));
  } catch (e) {
    debugPrint('[mở màn hình] lỗi: $e');
  }
}

Future<void> _refresh(ProviderContainer container, {bool always = false}) async {
  try {
    await syncAndRefresh(container, always: always);
  } catch (e) {
    debugPrint('[tải] lỗi: $e');
  }
}

class TroLyMuaVuApp extends StatelessWidget {
  const TroLyMuaVuApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        debugShowCheckedModeBanner: false,
        // A single dark style (docs/03-thiet-ke/phong-cach-giao-dien.md, §1).
        theme: buildAppTheme(),
        scrollBehavior: const _AppScrollBehavior(),
        builder: (context, child) => _BigText(child: child!),
        home: const _Root(),
      );
}

/// Large text (N2): when enabled in settings, all app text is 1.25× larger, on top of the device font size.
class _BigText extends ConsumerWidget {
  const _BigText({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final big = ref.watch(fieldProfileProvider).value?.bigText ?? false;
    if (!big) return child;
    final mq = MediaQuery.of(context);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1) * 1.25)),
      child: child,
    );
  }
}

/// Remove the stretch overscroll effect at the top or bottom of lists (Android 12+): it
/// stretches both text and glass cards and looks distorted. Overscrolling just stops the list.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
}

/// Before setup is done, open the first-run setup screen; afterwards, open the 4-tab shell.
/// The demo also opens with setup (opening scene): the field box is pre-placed at the Trà Cú sample field and the
/// satellite guesses the crop from the demo pack's first day. The demo field lives in memory, so every demo launch starts over.
class _Root extends ConsumerWidget {
  const _Root();

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(fieldProfileProvider)) {
        AsyncData(:final value) => value.setupDone ? const AppShell() : const SetupScreen(),
        AsyncError() => const AppShell(),
        _ => const Scaffold(backgroundColor: AppColors.bgBottom, body: AppBackground(child: SizedBox.expand())),
      };
}
