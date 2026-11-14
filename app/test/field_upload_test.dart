import 'package:app/app/providers.dart';
import 'package:app/data/field_profile.dart';
import 'package:app/platform/field_upload.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _field = FieldProfile(
  name: 'Ruộng nhà mình',
  corners: [(10.0, 105.0), (10.0, 105.001), (9.999, 105.001), (9.999, 105.0)],
  areaM2: 1200,
  cropConfirmed: true,
);

void main() {
  late RecordingFieldUploader uploads;
  late ProviderContainer c;

  setUp(() {
    uploads = RecordingFieldUploader();
    c = ProviderContainer(
      overrides: [
        fieldProfileStoreProvider.overrideWithValue(MemoryFieldProfileStore(const FieldProfile())),
        fieldUploaderProvider.overrideWithValue(uploads),
      ],
    );
    addTearDown(c.dispose);
  });

  Future<void> save(FieldProfile p) async {
    await c.read(fieldProfileProvider.future);
    await c.read(fieldProfileProvider.notifier).save(p);
    await Future<void>.delayed(Duration.zero);
  }

  test('chưa xong cài đặt thì chưa gửi; xong cài đặt thì gửi file thửa', () async {
    await save(_field);
    expect(uploads.uploads, isEmpty);
    await save(_field.copyWith(setupDone: true));
    expect(uploads.uploads, hasLength(1));
  });

  test('đổi chữ to hay giờ bản tin thì không gửi lại; sửa ruộng hay ưu tiên thì gửi', () async {
    await save(_field.copyWith(setupDone: true));
    await save(_field.copyWith(setupDone: true, bigText: true));
    await save(_field.copyWith(setupDone: true, bigText: true, briefMinutes: 360));
    expect(uploads.uploads, hasLength(1));
    await save(_field.copyWith(setupDone: true, priority: 'loi_nhieu'));
    expect(uploads.uploads, hasLength(2));
    await save(_field.copyWith(setupDone: true, priority: 'loi_nhieu', corners: const [(1.0, 2.0), (1.0, 2.1), (1.1, 2.1)]));
    expect(uploads.uploads, hasLength(3));
  });

  test('tài liệu trên Firestore là file thửa theo hợp đồng, thêm mã máy chủ', () {
    final d = fieldDocument(_field, fieldId: 'thua-mau', guessedCrop: 'lua', ownerUid: 'may-1');
    expect(d['owner_uid'], 'may-1');
    expect(d['field_id'], 'thua-mau');
    expect(d['schema_version'], '0.1.1');
    expect((d['farmer_reported'] as Map)['crop_confirmed'], 'lua');
  });

  group('mã thửa riêng của máy (13/11)', () {
    ProviderContainer withRemote(String? id, {bool demo = false}) {
      final c = ProviderContainer(overrides: [
        demoModeProvider.overrideWithValue(demo),
        fieldProfileStoreProvider.overrideWithValue(MemoryFieldProfileStore(const FieldProfile())),
        fieldUploaderProvider.overrideWithValue(RecordingFieldUploader(remoteId: id)),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    test('chưa gửi thửa thì chưa có mã, không tải gì; gửi xong thì lưu mã máy và dùng mã đó', () async {
      final c = withRemote('may-abc');
      await c.read(fieldProfileProvider.future);
      expect(c.read(fieldIdProvider), '');
      expect(c.read(hostingSyncerProvider), isNull);
      await c.read(fieldProfileProvider.notifier).save(_field.copyWith(setupDone: true));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(fieldProfileProvider).value?.fieldId, 'may-abc');
      expect(c.read(fieldIdProvider), 'may-abc');
      // The id is saved in the on-device profile and survives an app restart.
      expect((await c.read(fieldProfileStoreProvider).load()).fieldId, 'may-abc');
    });

    test('gửi lại (sửa ruộng) với cùng mã thì không ghi lại hồ sơ; demo luôn dùng thửa mẫu', () async {
      final c = withRemote('may-abc');
      await c.read(fieldProfileProvider.future);
      await c.read(fieldProfileProvider.notifier).save(_field.copyWith(setupDone: true));
      await Future<void>.delayed(Duration.zero);
      await c.read(fieldProfileProvider.notifier).save(c.read(fieldProfileProvider).value!.copyWith(priority: 'loi_nhieu'));
      await Future<void>.delayed(Duration.zero);
      expect(c.read(fieldProfileProvider).value?.fieldId, 'may-abc');
      expect(c.read(fieldProfileProvider).value?.priority, 'loi_nhieu');

      final demo = withRemote('may-abc', demo: true);
      expect(demo.read(fieldIdProvider), demoFieldId);
    });

    test('hồ sơ thửa đọc, ghi mã thửa', () {
      final p = FieldProfile.fromJson(const FieldProfile(fieldId: 'may-1', setupDone: true).toJson());
      expect(p.fieldId, 'may-1');
      expect(FieldProfile.fromJson(const {}).fieldId, isNull);
    });
  });
}
