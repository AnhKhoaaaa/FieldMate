import 'package:app/data/choice_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  // One test suite for both implementations, so the in-memory one (used in tests) and the SQLite one
  // (used on device) behave the same.
  final stores = <String, ChoiceStore Function()>{
    'bộ nhớ': MemoryChoiceStore.new,
    'SQLite': () => SqfliteChoiceStore(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  };

  for (final entry in stores.entries) {
    group('kho lựa chọn (${entry.key})', () {
      late ChoiceStore store;
      setUp(() => store = entry.value());
      tearDown(() async {
        final s = store;
        if (s is SqfliteChoiceStore) await s.close();
      });

      test('lưu rồi đọc lại', () async {
        await store.save(Choice('cho_nuoc', 'bom', DateTime(2026, 10, 1)));
        final got = await store.latestAsOf(DateTime(2026, 10, 1));
        expect(got['cho_nuoc']?.optionId, 'bom');
        expect(got['cho_nuoc']?.chosenOn, DateTime(2026, 10, 1));
      });

      test('không nhìn trước: lựa chọn sau ngày đang xét không hiện', () async {
        await store.save(Choice('cho_nuoc', 'bom', DateTime(2026, 10, 5)));
        expect(await store.latestAsOf(DateTime(2026, 10, 4)), isEmpty);
      });

      test('chọn lại cùng ngày thì ghi đè', () async {
        await store.save(Choice('cho_nuoc', 'bom', DateTime(2026, 10, 1)));
        await store.save(Choice('cho_nuoc', 'khong', DateTime(2026, 10, 1)));
        expect((await store.latestAsOf(DateTime(2026, 10, 1)))['cho_nuoc']?.optionId, 'khong');
      });

      test('mỗi việc lấy lựa chọn mới nhất không sau ngày đang xét', () async {
        await store.save(Choice('cho_nuoc', 'bom', DateTime(2026, 10, 1)));
        await store.save(Choice('cho_nuoc', 'cong', DateTime(2026, 10, 8)));
        await store.save(Choice('tru_nuoc_ngot', 'dong_cong', DateTime(2026, 10, 3)));
        final mid = await store.latestAsOf(DateTime(2026, 10, 5));
        expect(mid['cho_nuoc']?.optionId, 'bom');
        expect(mid['tru_nuoc_ngot']?.optionId, 'dong_cong');
        expect((await store.latestAsOf(DateTime(2026, 10, 9)))['cho_nuoc']?.optionId, 'cong');
      });
    });
  }
}
