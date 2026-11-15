import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../ai/plan_composer.dart';
import '../ai/plan_options.dart';
import '../core/clock.dart';
import '../data/choice_store.dart';
import '../data/decision_store.dart';
import '../data/field_profile.dart';
import '../data/hosting_syncer.dart';
import '../data/indices_cache.dart';
import '../data/indices_source.dart';
import '../data/task_log.dart';
import '../demo/demo_source.dart';
import '../demo/event_days.dart';
import '../demo/scrubber.dart';
import '../domain/decision.dart';
import '../domain/rotation_engine.dart';
import '../domain/season_history.dart';
import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../knowledge/english.dart';
import '../knowledge/rotation_scoring.dart';
import '../domain/rules.dart' show currentAppLocale;
import 'package:flutter/widgets.dart' show Locale;
import '../platform/latest_only_notifications.dart';
import '../platform/background.dart';
import 'open_request.dart';
import '../platform/home_widget_bridge.dart';
import '../platform/local_notifications.dart';
import '../platform/services.dart';
import '../platform/throttled_widget_bridge.dart';

// Each part can be replaced with an override: switching the data source (sample file → Firebase Hosting →
// demo pack) or the clock (today → scrubber) needs no screen changes.

/// 365-day demo mode, enabled at build time: --dart-define=DEMO=true. The web build always runs it: the web
/// version is the judges' entry point and has no device field or background work. This is the only place that reads
/// the flag (hard rule 6: the two modes differ only in data source, clock and storage). Read through a
/// provider so the background container follows it too, and tests can enable it with an override.
final demoModeProvider = Provider<bool>((ref) => kIsWeb || const bool.fromEnvironment('DEMO'));

/// Locale notifier supporting switching between Vietnamese and English.
/// In web demo mode, supports ?lang=en URL query parameter.
class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() {
    if (kIsWeb) {
      try {
        final lang = Uri.base.queryParameters['lang']?.toLowerCase();
        if (lang == 'en') {
          currentAppLocale = 'en';
          return const Locale('en');
        }
      } catch (_) {}
    }
    currentAppLocale = 'vi';
    return const Locale('vi');
  }

  void setLocale(Locale next) {
    currentAppLocale = next.languageCode;
    state = next;
  }

  void toggle() {
    final next = state.languageCode == 'en' ? const Locale('vi') : const Locale('en');
    setLocale(next);
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

/// Day selected on the demo scrubber. Null until it is set to the pack's first day.
class DemoDayNotifier extends Notifier<DateTime?> {
  @override
  DateTime? build() => null;

  void set(DateTime day) => state = DateTime(day.year, day.month, day.day);
}

final demoDayProvider = NotifierProvider<DemoDayNotifier, DateTime?>(DemoDayNotifier.new);

/// Before a demo day is set, the clock returns a day before every pack, so the result is "no data yet".
final _beforeAnyPack = DateTime(1970);

final clockProvider = Provider<AppClock>((ref) =>
    ref.watch(demoModeProvider) ? FixedClock(ref.watch(demoDayProvider) ?? _beforeAnyPack) : const SystemClock());

/// Firebase Hosting base URL, passed at build time: --dart-define=HOSTING_BASE_URL=...
/// Leave empty to use the bundled sample file (contracts/README.md).
const hostingBaseUrl = String.fromEnvironment('HOSTING_BASE_URL');

/// Field id of the Trà Cú sample field in the demo pack (manifest `field_id`).
const demoFieldId = 'thua-mau';

/// Show the indices file of a fixed field instead of this device's field, passed at build time: --dart-define=FIELD_ID=thua-mau
/// (e.g. to present real pipeline numbers for the Trà Cú sample field). Leave empty to use the device's field.
const fieldIdOverride = String.fromEnvironment('FIELD_ID');

/// Field id: the demo uses the pack's sample field; the real app uses the device id (uid) obtained after the first
/// field upload (one field per device), which is the folder name the pipeline writes on Hosting. Empty
/// until then: nothing is downloaded and screens show "waiting for data".
final fieldIdProvider = Provider<String>((ref) {
  if (ref.watch(demoModeProvider)) return demoFieldId;
  if (fieldIdOverride.isNotEmpty) return fieldIdOverride;
  return ref.watch(fieldProfileProvider).value?.fieldId ?? '';
});

final indicesCacheProvider = Provider<IndicesCache>((ref) => SqfliteIndicesCache());

/// True when the app is using the bundled sample file (no Hosting address): screens must say so.
/// The demo uses the real Trà Cú pack, not the sample file.
final usingSampleDataProvider = Provider<bool>((ref) => hostingBaseUrl.isEmpty && !ref.watch(demoModeProvider));

/// Null when there is no Hosting address, and in demo mode (the demo downloads nothing, even if .env has an address).
final hostingSyncerProvider = Provider<HostingSyncer?>((ref) => hostingBaseUrl.isEmpty || ref.watch(demoModeProvider) || ref.watch(fieldIdProvider).isEmpty
    ? null
    : HostingSyncer(baseUrl: hostingBaseUrl, fieldId: ref.watch(fieldIdProvider), cache: ref.watch(indicesCacheProvider)));

/// Demo pack bundled in `assets/demo/` (contracts/demo-manifest.schema.json).
final demoSourceProvider = Provider<DemoIndicesSource>((ref) => DemoIndicesSource(rootBundle, fieldId: ref.watch(fieldIdProvider)));

final indicesSourceProvider = Provider<IndicesSource>((ref) {
  if (ref.watch(demoModeProvider)) return ref.watch(demoSourceProvider);
  return hostingBaseUrl.isEmpty ? AssetIndicesSource(rootBundle) : CachedIndicesSource(ref.watch(indicesCacheProvider), ref.watch(fieldIdProvider));
});

/// When the app opens in demo mode, set the clock to the pack's first day. No-op in the real app.
Future<void> startDemoIfEnabled(ProviderContainer container) async {
  if (!container.read(demoModeProvider)) return;
  final m = await container.read(demoSourceProvider).manifest();
  container.read(demoDayProvider.notifier).set(m.start);
}

/// Days where the scrubber auto-pauses (next-season decision milestone, urgent disease, new task), computed once
/// for the whole demo pack without posting anything (`event_days.dart`).
final demoEventsProvider = FutureProvider<List<DemoEvent>>((ref) async {
  final source = ref.watch(demoSourceProvider);
  return findDemoEvents(
    source: source,
    catalog: await ref.watch(catalogProvider.future),
    days: (await source.manifest()).days,
  );
});

final eventDaysProvider =
    FutureProvider<List<DateTime>>((ref) async => [for (final e in await ref.watch(demoEventsProvider.future)) e.day]);

/// Demo-mode scrubber: plays the whole year in about 20 seconds and pauses for [eventHold] on each
/// event day. The day changes only by setting [demoDayProvider], so every change goes through
/// the same shared update function as the real app (§11.1, hard rule 6). UI: `ui/demo_bar.dart`.
final scrubberProvider = FutureProvider<Scrubber>((ref) async {
  final m = await ref.watch(demoSourceProvider).manifest();
  final scrubber = Scrubber(
    first: m.start,
    last: m.end,
    day: ref.read(demoDayProvider) ?? m.start,
    eventDays: await ref.watch(eventDaysProvider.future),
    ticker: PeriodicTicker(autoPlayInterval),
    hold: eventHold,
    onDay: ref.read(demoDayProvider.notifier).set,
  )..speed = autoPlayDaysPerTick;
  ref.onDispose(scrubber.dispose);
  return scrubber;
});

/// Knowledge base in the app language: in English every sentence is replaced from translations_en.json, and the
/// same English is used for the indices-file text ([dataText]). Switching language reloads it.
final catalogProvider = FutureProvider<KnowledgeCatalog>((ref) async {
  final english = ref.watch(localeProvider).languageCode == 'en' ? await EnglishText.load(rootBundle) : null;
  activeEnglish = english;
  return KnowledgeCatalog.load(rootBundle, english: english);
});

/// Notifications, widget and background work are implemented for Android only.
/// Other platforms (web, iPhone) get no-op versions so the UI and data still work.
final platformServicesProvider = Provider<bool>((ref) => defaultTargetPlatform == TargetPlatform.android);

final notificationServiceProvider = Provider<NotificationService>((ref) => !ref.watch(platformServicesProvider)
    ? RecordingNotificationService()
    : LocalNotificationService(
      ref.watch(catalogProvider.future),
      // Option button tapped while the app is open: the screen and widget must update immediately.
      onChoiceSaved: () {
        ref.invalidate(choicesProvider);
        ref.read(dataVersionProvider.notifier).bump();
      },
      // Notification tapped while the app is running: open the right screen (§7.1).
      onOpen: (target) => ref.read(openRequestProvider.notifier).request(parseOpenTarget(target)),
      // Bulletin time the farmer picked in quick settings; re-read on every post, including in the background.
      briefMinutes: () async => (await ref.read(fieldProfileProvider.future)).briefMinutes,
      // Option button while the app is open: saved to the same store as the app (demo: in memory, demo date).
      saveChoice: (c) => ref.read(choiceStoreProvider).save(c),
      // Demo: notifications follow the scrubber day; that day's bulletin shows immediately (§11.1).
      simulatedDay: ref.watch(demoModeProvider) ? () => ref.read(clockProvider).today() : null,
    ));

/// Real widget, refreshed at most once every 400 ms in both modes (§11.1).
final widgetBridgeProvider = Provider<WidgetBridge>((ref) => ref.watch(platformServicesProvider)
    ? ThrottledWidgetBridge(HomeWidgetBridge(ref.watch(catalogProvider.future)))
    : RecordingWidgetBridge());

/// The demo has no background work: the scrubber triggers the shared update function (§11.1), and the
/// real-app schedule must not overwrite the widget with the real date while recording the demo.
final backgroundSchedulerProvider = Provider<BackgroundScheduler>((ref) => !ref.watch(platformServicesProvider)
    ? const NoopBackgroundScheduler()
    : ref.watch(demoModeProvider)
        ? const WorkmanagerCanceller()
        : const WorkmanagerScheduler());

final engineProvider = FutureProvider<UpdateEngine>((ref) async => UpdateEngine(
      source: ref.watch(indicesSourceProvider),
      catalog: await ref.watch(catalogProvider.future),
      // Only send the latest one while a send is in flight (the demo scrubber changes days faster than one send).
      notifications: LatestOnlyNotificationService(ref.watch(notificationServiceProvider)),
      widget: ref.watch(widgetBridgeProvider),
      choiceStore: ref.watch(choiceStoreProvider),
      decisionStore: ref.watch(decisionStoreProvider),
      taskLog: ref.watch(taskLogProvider),
    ));

/// Incremented whenever the on-device index store gets a new version, so screens recompute.
class DataVersion extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final dataVersionProvider = NotifierProvider<DataVersion, int>(DataVersion.new);

/// Result for the current day per the shared clock.
///
/// Screens get the result as soon as it is computed; notifications and the widget are posted afterwards without
/// waiting. Calls into Android are slower than the demo scrubber's tick; waiting on them would keep screens loading forever.
final todayResultProvider = FutureProvider<DayResult>((ref) async {
  ref.watch(dataVersionProvider);
  final engine = await ref.watch(engineProvider.future);
  final result = await engine.compute(ref.watch(clockProvider).today());
  unawaited(engine.publish(result).catchError((Object e) => debugPrint('[thông báo, widget] lỗi: $e')));
  return result;
});

/// Download a new version while the app is open, then let screens recompute. Needed because background work runs
/// in a separate process: when it finishes, the open screen does not know (bug seen on the emulator).
/// Offline or no Hosting: screens keep the current version, unless [always]: used when the app
/// returns from background, since a new day may have started or background work ran in its own process.
Future<SyncResult?> syncAndRefresh(ProviderContainer container, {bool always = false}) async {
  final result = await container.read(hostingSyncerProvider)?.sync();
  if (always || result?.status == SyncStatus.updated) container.read(dataVersionProvider.notifier).bump();
  return result;
}

// The demo stores in memory: demo-year dates are always before the real today, so sharing the SQLite
// file would leak demo choices into the real app. Lost when the app closes, which is fine for recording video.
final choiceStoreProvider =
    Provider<ChoiceStore>((ref) => ref.watch(demoModeProvider) ? MemoryChoiceStore() : SqfliteChoiceStore());

final decisionStoreProvider =
    Provider<DecisionStore>((ref) => ref.watch(demoModeProvider) ? MemoryDecisionStore() : SqfliteDecisionStore());

final taskLogProvider = Provider<TaskLog>((ref) => ref.watch(demoModeProvider) ? MemoryTaskLog() : SqfliteTaskLog());

/// Option the farmer picked for each task (§8.1), up to the shared clock's date.
/// Stored on device with the pick date so the satellite can self-check (§8.2).
class ChoicesNotifier extends AsyncNotifier<Map<String, Choice>> {
  @override
  Future<Map<String, Choice>> build() =>
      ref.watch(choiceStoreProvider).latestAsOf(ref.watch(clockProvider).today());

  Future<void> choose(String taskId, String optionId) async {
    final choice = Choice(taskId, optionId, ref.read(clockProvider).today());
    await ref.read(choiceStoreProvider).save(choice);
    state = AsyncData({...?state.value, taskId: choice});
    // Recompute the day so the widget and notifications drop this task's option buttons.
    ref.read(dataVersionProvider.notifier).bump();
  }
}

final choicesProvider = AsyncNotifierProvider<ChoicesNotifier, Map<String, Choice>>(ChoicesNotifier.new);

/// The demo keeps the field in memory, like choices and the task log: every demo launch starts from setup
/// (opening scene at the Trà Cú sample field), and the demo field never leaks into the real app.
final fieldProfileStoreProvider = Provider<FieldProfileStore>(
    (ref) => ref.watch(demoModeProvider) ? MemoryFieldProfileStore() : SqfliteFieldProfileStore());

/// Records the field file instead of uploading it: the app has no backend (team decision: client-only build),
/// so the field stays on the device. The interface is kept so an upload target can be added back later.
final fieldUploaderProvider = Provider<FieldUploader>((ref) => RecordingFieldUploader());

/// Field the farmer picked during setup. Until setup is done, the app opens the setup screen.
class FieldProfileNotifier extends AsyncNotifier<FieldProfile> {
  @override
  Future<FieldProfile> build() => ref.watch(fieldProfileStoreProvider).load();

  Future<void> save(FieldProfile profile) async {
    final before = state.value;
    await ref.read(fieldProfileStoreProvider).save(profile);
    state = AsyncData(profile);
    // After setup, or when field info is edited later, upload the field file for the pipeline. Changing large text
    // or bulletin time does not upload. Not awaited: going offline or errors must not block the screen.
    if (profile.setupDone && (before?.setupDone != true || fieldChanged(before, profile))) {
      unawaited(_upload(profile));
    }
  }

  /// Upload the field; the first time a server field id comes back, store it (the app downloads indices by this id).
  Future<void> _upload(FieldProfile profile) async {
    try {
      final id = await ref.read(fieldUploaderProvider).upload(profile);
      final now = state.value ?? profile;
      if (id != null && id.isNotEmpty && id != now.fieldId) {
        final withId = now.copyWith(fieldId: id);
        await ref.read(fieldProfileStoreProvider).save(withId);
        state = AsyncData(withId);
      }
    } catch (e) {
      debugPrint('[thửa] chưa gửi được: $e');
    }
  }
}

final fieldProfileProvider = AsyncNotifierProvider<FieldProfileNotifier, FieldProfile>(FieldProfileNotifier.new);

/// Task history of the season on screen, for the Season Map and Crop Condition tabs (§7.5).
final seasonHistoryProvider = FutureProvider<SeasonHistory?>((ref) async {
  final result = await ref.watch(todayResultProvider.future);
  final data = result.indices;
  if (data == null) return null;
  final sow = data.season?.sowDate;
  return buildSeasonHistory(
    catalog: await ref.watch(catalogProvider.future),
    log: ref.watch(taskLogProvider),
    choices: ref.watch(choiceStoreProvider),
    data: data,
    // From land preparation (a few days before sowing); if the sowing date is unknown, take the last 4 months.
    from: sow == null ? DateTime(result.day.year, result.day.month - 4, result.day.day) : DateTime(sow.year, sow.month, sow.day - 7),
    day: result.day,
  );
});

/// 3 plans for the next season, computed by code every day of the year (domain/rotation_engine.dart). Inside the
/// decision milestone they are the real choice; before it they are a preview from the data up to today, marked
/// [PlanOptions.isSimulationPreview]. Moving one of the 4 sliders, or "Tự chỉnh theo ruộng" on a new day, ranks again at
/// once. Null when the indices file has no crop yet, or the knowledge base has no strategy for it.
final planProvider = FutureProvider.autoDispose<ComposeResult?>((ref) async {
  final result = await ref.watch(todayResultProvider.future);
  final data = result.indices;
  if (data == null) return null;
  final catalog = await ref.watch(catalogProvider.future);
  final profile = await ref.watch(fieldProfileProvider.future);
  // A resting field plans from its last season's crop, with the next season starting now.
  final crop = data.season?.crop ?? data.seasonHistory.lastOrNull?.crop;
  if (crop == null || !catalog.crops.containsKey(crop)) return null;
  final harvestOn =
      result.decision?.harvestOn ?? milestoneFor(data.season, leadDays: catalog.decisionLeadDays)?.harvestOn ?? result.day;
  final plan = composeRotationPlan(
    catalog: catalog,
    data: data,
    currentCrop: crop,
    today: result.day,
    harvestOn: harvestOn,
    priority: priorityFor(catalog, data, levels: levelsOf(profile.weights)),
    preview: result.decision == null,
  );
  return ComposeResult(plan: plan);
});

/// The farmer's saved slider levels keyed by axis; null means "Tự chỉnh theo ruộng".
Map<ScoreAxisId, int>? levelsOf(Map<String, int>? weights) =>
    weights == null ? null : RotationScoring.levelsFromJson(weights);

/// Reschedule background work for the bulletin time (on app open and when the farmer changes it).
Future<void> scheduleBackground(ProviderContainer container, {int? previousBriefMinutes}) async {
  try {
    final catalog = await container.read(catalogProvider.future);
    final profile = await container.read(fieldProfileProvider.future);
    await container
        .read(backgroundSchedulerProvider)
        .scheduleDaily(
          briefMinutes: profile.briefMinutes ?? catalog.notifications.briefMinutes,
          timezone: catalog.notifications.timezone,
          previousBriefMinutes: previousBriefMinutes,
        );
  } catch (e) {
    debugPrint('[nền] không đặt được lịch: $e');
  }
}

/// Store the plan the farmer picked at the decision milestone, then recompute the day (§6.3).
Future<void> saveDecision(WidgetRef ref, DecisionRecord record) async {
  await ref.read(decisionStoreProvider).save(record);
  ref.read(dataVersionProvider.notifier).bump();
}
