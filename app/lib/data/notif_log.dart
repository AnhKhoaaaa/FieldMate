import 'package:sqflite/sqflite.dart';

/// Which immediate notifications were already sent, so the shared update function running several times a day
/// (app open, background work, FCM) does not resend the same one (anti-fatigue rule, §7.2).
/// Each notification type keeps one key: the last send.
abstract interface class NotifLog {
  Future<String?> lastSent(int kind);

  Future<void> markSent(int kind, String key);

  /// This notification type is gone today (removed): send again next time it reappears.
  Future<void> clear(int kind);
}

class MemoryNotifLog implements NotifLog {
  final Map<int, String> _sent = {};

  @override
  Future<String?> lastSent(int kind) async => _sent[kind];

  @override
  Future<void> markSent(int kind, String key) async => _sent[kind] = key;

  @override
  Future<void> clear(int kind) async => _sent.remove(kind);
}

class SqfliteNotifLog implements NotifLog {
  /// [dbFactory] and [dbPath] let tests run with an in-memory database.
  SqfliteNotifLog({this.dbFactory, this.dbPath});

  final DatabaseFactory? dbFactory;
  final String? dbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final factory = dbFactory ?? databaseFactory;
    final path = dbPath ?? '${await factory.getDatabasesPath()}/tro_ly_mua_vu_notif_log.db';
    return _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('CREATE TABLE notif_log(kind INTEGER PRIMARY KEY, sent_key TEXT NOT NULL)'),
      ),
    );
  }

  @override
  Future<String?> lastSent(int kind) async {
    final db = await _open();
    final rows = await db.query('notif_log', columns: ['sent_key'], where: 'kind = ?', whereArgs: [kind], limit: 1);
    return rows.isEmpty ? null : rows.single['sent_key'] as String;
  }

  @override
  Future<void> markSent(int kind, String key) async {
    final db = await _open();
    await db.insert('notif_log', {'kind': kind, 'sent_key': key}, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> clear(int kind) async {
    final db = await _open();
    await db.delete('notif_log', where: 'kind = ?', whereArgs: [kind]);
  }

  Future<void> close() async => _db?.close();
}
