import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import 'package:workmanager/workmanager.dart';

import '../app/providers.dart';
import '../core/clock.dart';
import '../data/hosting_syncer.dart';
import '../domain/update_engine.dart';
import 'services.dart';

const dailyTaskName = 'cap-nhat-hang-ngay';
const _periodicId = 'tro-ly-mua-vu.dinh-ky';

/// Run background work this long before the bulletin, to fetch new numbers in time if FCM does not arrive.
/// Android may postpone background work, so leave an hour of slack.
const runBeforeBrief = Duration(hours: 1);

/// Time until the next background run: [runBeforeBrief] before the bulletin time, today if not yet
/// passed, otherwise tomorrow. [now] is the wall-clock time in the bulletin's time zone.
Duration delayToNextRun(DateTime now, int briefMinutes) {
  final runMinutes = briefMinutes - runBeforeBrief.inMinutes;
  var at = DateTime(now.year, now.month, now.day).add(Duration(minutes: runMinutes));
  if (!at.isAfter(now)) at = DateTime(at.year, at.month, at.day + 1, at.hour, at.minute);
  return at.difference(now);
}

/// Schedule name follows the bulletin time: a new time is a new schedule, and the old one is removed.
String periodicIdFor(int briefMinutes) => '$_periodicId.$briefMinutes';

/// Data only changes daily (§2.1), so a few runs a day is enough. Android postpones runs
/// to save battery, so run twice a day to avoid missing a whole day [unverified: reasonable interval].
const dailyFrequency = Duration(hours: 12);

/// One background run: download a new version (if Hosting is set) then call the shared update function (§11.1).
/// Offline still recomputes from the on-device version, and returns false so WorkManager retries the download later.
Future<bool> runDailyJob({required UpdateEngine engine, required AppClock clock, HostingSyncer? syncer}) async {
  final sync = await syncer?.sync();
  final result = await engine.runDay(clock.today());
  debugPrint('[nền] ${clock.today()}: tải ${sync?.status.name ?? 'không dùng Hosting'}, '
      '${result.tasks.length} việc, trạng thái ${result.status.name}');
  return sync == null || sync.status != SyncStatus.offline;
}

/// WorkManager entry point, running in a separate isolate while the app is closed.
/// Rebuilds the app's own providers, so background and in-app runs share one engine.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    WidgetsFlutterBinding.ensureInitialized();
    final container = ProviderContainer();
    // The demo build has no background work. Leftover schedules (from before installing the demo) skip this run.
    if (container.read(demoModeProvider)) {
      container.dispose();
      return true;
    }
    try {
      // The field id is in the field profile (SQLite): read it first to know which field's file to download.
      await container.read(fieldProfileProvider.future);
      return await runDailyJob(
        engine: await container.read(engineProvider.future),
        clock: container.read(clockProvider),
        syncer: container.read(hostingSyncerProvider),
      );
    } catch (e, st) {
      debugPrint('[nền] lỗi: $e\n$st');
      return false;
    } finally {
      container.dispose();
    }
  });
}

/// Schedules background work with Android WorkManager.
class WorkmanagerScheduler implements BackgroundScheduler {
  const WorkmanagerScheduler();

  @override
  Future<void> scheduleDaily({required int briefMinutes, required String timezone, int? previousBriefMinutes}) async {
    await Workmanager().initialize(callbackDispatcher);
    // Remove the schedule for the old bulletin time (and the older one not keyed by bulletin time).
    await Workmanager().cancelByUniqueName(_periodicId);
    if (previousBriefMinutes != null && previousBriefMinutes != briefMinutes) {
      await Workmanager().cancelByUniqueName(periodicIdFor(previousBriefMinutes));
    }
    tzdata.initializeTimeZones();
    final local = tz.TZDateTime.now(tz.getLocation(timezone));
    final now = DateTime(local.year, local.month, local.day, local.hour, local.minute, local.second);
    final network = Constraints(networkType: NetworkType.connected);
    // Keep the existing schedule if the bulletin time is the same: opening the app many times does not shift the run time.
    await Workmanager().registerPeriodicTask(
      periodicIdFor(briefMinutes),
      dailyTaskName,
      frequency: dailyFrequency,
      initialDelay: delayToNextRun(now, briefMinutes),
      constraints: network,
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
    // No need to add an immediate run: WorkManager runs the first period as soon as network conditions are met
    // (tested on the emulator; adding one sent the bulletin twice).
  }
}

/// Demo mode: cancel the real app's background schedule. It is set with `ExistingPeriodicWorkPolicy.keep`
/// so it survives installing the demo build over it. The schedule name follows the bulletin time ([periodicIdFor]) and
/// the demo does not know the old time, so cancel everything: the demo has no other background work.
class WorkmanagerCanceller implements BackgroundScheduler {
  const WorkmanagerCanceller();

  @override
  Future<void> scheduleDaily({required int briefMinutes, required String timezone, int? previousBriefMinutes}) async {
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().cancelAll();
  }
}
