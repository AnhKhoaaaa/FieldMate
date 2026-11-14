import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../firebase_options.dart';
import 'background.dart';
import 'services.dart';

// FCM message per contracts/README.md ("FCM push" section). The message is only a "new data" signal:
// the app downloads the file then calls the shared update function, same path as background work (hard rule 6).
// Urgent alerts are posted by the shared update function; push has no separate path.

/// Topic for one field. The pipeline sends to exactly this name.
String topicFor(String fieldId) => 'field-$fieldId';

/// "New data" message for exactly this field. A message without field_id counts for every field.
bool isDataUpdate(Map<String, dynamic> data, String fieldId) =>
    data['type'] == 'data_updated' && (data['field_id'] == null || data['field_id'] == fieldId);

/// Handles one message. Returns true if it made the app reload data.
Future<bool> handlePush(Map<String, dynamic> data, {required String fieldId, required Future<void> Function() onDataUpdated}) async {
  if (!isDataUpdate(data, fieldId)) return false;
  await onDataUpdated();
  return true;
}

/// Message arrives while the app is closed or in background: runs in a separate process, rebuilds the app's
/// providers and performs exactly one background run (download, compute, post notifications, refresh widget).
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final container = ProviderContainer();
  try {
    await container.read(fieldProfileProvider.future);
    final handled = await handlePush(
      message.data,
      fieldId: container.read(fieldIdProvider),
      onDataUpdated: () async => runDailyJob(
        engine: await container.read(engineProvider.future),
        clock: container.read(clockProvider),
        syncer: container.read(hostingSyncerProvider),
      ),
    );
    debugPrint('[fcm] tin tới lúc app ở nền, ${handled ? 'đã tải lại' : 'bỏ qua, data: ${message.data}'}');
  } catch (e) {
    debugPrint('[fcm] lỗi khi xử lý tin ở nền: $e');
  } finally {
    container.dispose();
  }
}

/// Receives push messages with Firebase Cloud Messaging.
class FcmPushService implements PushService {
  FcmPushService({required this.onDataUpdated});

  /// Called when a message arrives while the app is open: download the new version then let screens recompute.
  final Future<void> Function() onDataUpdated;
  StreamSubscription<RemoteMessage>? _sub;

  @override
  Future<void> subscribe(String fieldId) async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
    await _sub?.cancel();
    _sub = FirebaseMessaging.onMessage.listen((m) {
      unawaited(handlePush(m.data, fieldId: fieldId, onDataUpdated: onDataUpdated)
          .then((handled) => debugPrint('[fcm] tin tới lúc app mở, ${handled ? 'đã tải lại' : 'bỏ qua, data: ${m.data}'}')));
    });
    await FirebaseMessaging.instance.subscribeToTopic(topicFor(fieldId));
    debugPrint('[fcm] đã đăng ký nhận tin của ${topicFor(fieldId)}');
  }
}
