import 'package:app/data/notif_log.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  final logs = <String, NotifLog Function()>{
    'bộ nhớ': MemoryNotifLog.new,
    'SQLite': () => SqfliteNotifLog(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  };
  for (final entry in logs.entries) {
    group('nhật ký thông báo đã gửi (${entry.key})', () {
      late NotifLog log;
      setUp(() => log = entry.value());
      tearDown(() async {
        final l = log;
        if (l is SqfliteNotifLog) await l.close();
      });

      test('chưa gửi thì trống; gửi rồi thì nhớ khóa của lần gần nhất', () async {
        expect(await log.lastSent(2), isNull);
        await log.markSent(2, 'a');
        await log.markSent(2, 'b');
        expect(await log.lastSent(2), 'b');
        expect(await log.lastSent(3), isNull, reason: 'mỗi loại thông báo nhớ riêng');
      });

      test('gỡ loại thông báo thì quên, lần sau có lại sẽ gửi', () async {
        await log.markSent(4, 'a');
        await log.clear(4);
        expect(await log.lastSent(4), isNull);
      });
    });
  }
}
