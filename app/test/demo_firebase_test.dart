// Demo mode: no Firebase, the real pack is not treated as sample data, background schedule is cancelled;
// the real Android app still keeps Firestore and the background schedule.
import 'package:app/app/providers.dart';
import 'package:app/platform/background.dart';
import 'package:app/platform/field_upload.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer _container({required bool demo, required bool android}) => ProviderContainer(overrides: [
      demoModeProvider.overrideWithValue(demo),
      platformServicesProvider.overrideWithValue(android),
    ]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('demo trên Android: không gửi thửa lên Firestore, không tải từ Hosting, hủy lịch chạy nền', () {
    final c = _container(demo: true, android: true);
    addTearDown(c.dispose);
    expect(c.read(fieldUploaderProvider), isA<RecordingFieldUploader>());
    expect(c.read(hostingSyncerProvider), isNull);
    expect(c.read(backgroundSchedulerProvider), isA<WorkmanagerCanceller>());
  });

  test('demo dùng gói thật Trà Cú nên không ghi "số liệu mẫu"', () {
    final c = _container(demo: true, android: true);
    addTearDown(c.dispose);
    expect(c.read(usingSampleDataProvider), isFalse);
  });

  test('bản thật trên Android giữ Firestore và lịch chạy nền', () {
    final c = _container(demo: false, android: true);
    addTearDown(c.dispose);
    expect(c.read(fieldUploaderProvider), isA<FirestoreFieldUploader>());
    expect(c.read(backgroundSchedulerProvider), isA<WorkmanagerScheduler>());
  });

  test('máy khác Android: không làm gì ở cả hai chế độ', () {
    for (final demo in [true, false]) {
      final c = _container(demo: demo, android: false);
      addTearDown(c.dispose);
      expect(c.read(fieldUploaderProvider), isA<RecordingFieldUploader>());
      expect(c.read(backgroundSchedulerProvider), isA<NoopBackgroundScheduler>());
    }
  });
}
