import 'package:flutter/foundation.dart';

import '../data/field_profile.dart';
import '../domain/update_engine.dart';

// OS-specific parts live behind these interfaces. Android is implemented first;
// iOS can be added later without touching the core (app/README.md).

/// Posts local notifications: morning bulletin, urgent alert, decision milestone, reminder (§7.2).
abstract interface class NotificationService {
  Future<void> publish(DayResult result);
}

/// Pushes data to the home screen widget and tells it to refresh (§7.3).
abstract interface class WidgetBridge {
  Future<void> update(DayResult result);
}

/// Daily background schedule calling the shared update function (WorkManager on Android).
/// [briefMinutes] is the morning bulletin time (minutes from midnight) in [timezone]: the schedule
/// aims to fetch new numbers before it. [previousBriefMinutes]: the old time when the farmer just changed it, to remove the old schedule.
abstract interface class BackgroundScheduler {
  Future<void> scheduleDaily({required int briefMinutes, required String timezone, int? previousBriefMinutes});
}

/// Receives FCM pushes: "new data" calls the shared update function, urgent shows immediately.
abstract interface class PushService {
  Future<void> subscribe(String fieldId);
}

/// Uploads the field file (boundary, farmer-reported part) where the pipeline can read it (Firestore on Android).
abstract interface class FieldUploader {
  /// Uploads the field, returns the server field id (folder name the pipeline writes on Hosting). Null when nothing was really sent.
  Future<String?> upload(FieldProfile profile);
}

/// Records instead of really sending: used on platforms not implemented yet (iPhone) and in tests.
class RecordingFieldUploader implements FieldUploader {
  RecordingFieldUploader({this.remoteId});

  /// Fake field id to return (tests the device field id path).
  final String? remoteId;
  final List<FieldProfile> uploads = [];

  @override
  Future<String?> upload(FieldProfile profile) async {
    uploads.add(profile);
    return remoteId;
  }
}

/// Recording stand-in for real notifications, used when the package is not set up and in tests.
class RecordingNotificationService implements NotificationService {
  final List<DayResult> published = [];

  @override
  Future<void> publish(DayResult result) async {
    published.add(result);
    debugPrint('[thông báo] ${result.day}: ${result.tasks.length} việc, ${result.diseaseAlerts.length} bệnh');
  }
}

class RecordingWidgetBridge implements WidgetBridge {
  final List<DayResult> updates = [];

  @override
  Future<void> update(DayResult result) async => updates.add(result);
}

class NoopBackgroundScheduler implements BackgroundScheduler {
  const NoopBackgroundScheduler();

  @override
  Future<void> scheduleDaily({required int briefMinutes, required String timezone, int? previousBriefMinutes}) async {}
}

class NoopPushService implements PushService {
  const NoopPushService();

  @override
  Future<void> subscribe(String fieldId) async {}
}
