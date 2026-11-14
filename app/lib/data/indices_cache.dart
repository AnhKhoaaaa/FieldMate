import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import 'indices_source.dart';
import 'models.dart';

/// Downloaded indices files, stored on device so the latest one is viewable offline (§7.3).
/// Stores the raw JSON string per date: new contract fields need no table change.
/// Stored per field: switching fields in setup never reads the old field's numbers.
abstract interface class IndicesCache {
  Future<void> put(DailyIndices parsed, String rawJson);

  /// Latest version for field [fieldId] with a computation date not after [day] (no-lookahead rule).
  Future<DailyIndices?> latestAsOf(String fieldId, DateTime day);
}

class MemoryIndicesCache implements IndicesCache {
  final Map<String, Map<String, String>> _raw = {};

  @override
  Future<void> put(DailyIndices parsed, String rawJson) async =>
      (_raw[parsed.fieldId] ??= {})[_key(parsed.date)] = rawJson;

  @override
  Future<DailyIndices?> latestAsOf(String fieldId, DateTime day) async {
    final byDate = _raw[fieldId] ?? const {};
    final keys = byDate.keys.where((k) => k.compareTo(_key(day)) <= 0).toList()..sort();
    return keys.isEmpty ? null : DailyIndices.fromJson(jsonDecode(byDate[keys.last]!) as Map<String, dynamic>);
  }
}

class SqfliteIndicesCache implements IndicesCache {
  /// [dbFactory] and [dbPath] let tests run with an in-memory database.
  SqfliteIndicesCache({this.dbFactory, this.dbPath});

  final DatabaseFactory? dbFactory;
  final String? dbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final factory = dbFactory ?? databaseFactory;
    final path = dbPath ?? '${await factory.getDatabasesPath()}/tro_ly_mua_vu_indices.db';
    return _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) => _createTable(db),
        // Version 1 was keyed by date, not field. It is only a copy of Hosting, so drop it and download again.
        onUpgrade: (db, oldVersion, newVersion) async {
          await db.execute('DROP TABLE IF EXISTS daily_indices');
          await _createTable(db);
        },
      ),
    );
  }

  static Future<void> _createTable(Database db) => db.execute(
        'CREATE TABLE daily_indices(field_id TEXT NOT NULL, date TEXT NOT NULL, raw_json TEXT NOT NULL, '
        'PRIMARY KEY (field_id, date))',
      );

  @override
  Future<void> put(DailyIndices parsed, String rawJson) async {
    final db = await _open();
    await db.insert(
      'daily_indices',
      {'date': _key(parsed.date), 'field_id': parsed.fieldId, 'raw_json': rawJson},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<DailyIndices?> latestAsOf(String fieldId, DateTime day) async {
    final db = await _open();
    final rows = await db.query('daily_indices',
        columns: ['raw_json'],
        where: 'field_id = ? AND date <= ?',
        whereArgs: [fieldId, _key(day)],
        orderBy: 'date DESC',
        limit: 1);
    if (rows.isEmpty) return null;
    return DailyIndices.fromJson(jsonDecode(rows.single['raw_json'] as String) as Map<String, dynamic>);
  }

  Future<void> close() async => _db?.close();
}

/// Indices source for real mode: only reads what is stored on device.
/// Downloading new versions is done by [HostingSyncer], called from background work or on app open.
class CachedIndicesSource implements IndicesSource {
  const CachedIndicesSource(this.cache, this.fieldId);

  final IndicesCache cache;
  final String fieldId;

  @override
  Future<DailyIndices?> latestAsOf(DateTime day) => cache.latestAsOf(fieldId, day);
}

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
