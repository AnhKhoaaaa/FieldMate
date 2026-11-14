import 'package:sqflite/sqflite.dart';

/// Plan the farmer picked at a decision milestone (§6.3), with next season's calendar.
class DecisionRecord {
  const DecisionRecord({
    required this.harvestOn,
    required this.optionKey,
    required this.crop,
    required this.sow,
    required this.harvest,
    required this.chosenOn,
    required this.source,
  });

  /// Expected harvest date of the current season: each season has exactly one milestone, so it is the key.
  final DateTime harvestOn;

  /// "A", "B" or "C".
  final String optionKey;
  final String crop;
  final DateTime sow;
  final DateTime harvest;

  /// Date from the shared clock.
  final DateTime chosenOn;

  /// Where the plan came from (PlanSource): "engine" since the team decision of 14/11/2026; older records may say "ai", "stored" or "template".
  final String source;
}

abstract interface class DecisionStore {
  Future<void> save(DecisionRecord record);

  /// Pick for the milestone with harvest date [harvestOn], only if picked not after [day]
  /// (no-lookahead rule).
  Future<DecisionRecord?> forMilestone(DateTime harvestOn, DateTime day);

  /// Most recent pick (milestone with the latest harvest date) made not after [day]. Used by the satellite
  /// to re-check the picked crop when the new season starts (idea doc §3.4).
  Future<DecisionRecord?> latest(DateTime day);
}

class MemoryDecisionStore implements DecisionStore {
  final Map<String, DecisionRecord> _items = {};

  @override
  Future<void> save(DecisionRecord record) async => _items[_key(record.harvestOn)] = record;

  @override
  Future<DecisionRecord?> forMilestone(DateTime harvestOn, DateTime day) async {
    final r = _items[_key(harvestOn)];
    return r == null || _key(r.chosenOn).compareTo(_key(day)) > 0 ? null : r;
  }

  @override
  Future<DecisionRecord?> latest(DateTime day) async {
    final ok = _items.values.where((r) => _key(r.chosenOn).compareTo(_key(day)) <= 0).toList()
      ..sort((a, b) => _key(a.harvestOn).compareTo(_key(b.harvestOn)));
    return ok.lastOrNull;
  }
}

class SqfliteDecisionStore implements DecisionStore {
  /// [dbFactory] and [dbPath] let tests run with an in-memory database.
  SqfliteDecisionStore({this.dbFactory, this.dbPath});

  final DatabaseFactory? dbFactory;
  final String? dbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final factory = dbFactory ?? databaseFactory;
    final path = dbPath ?? '${await factory.getDatabasesPath()}/tro_ly_mua_vu_decisions.db';
    return _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE decisions(harvest_on TEXT PRIMARY KEY, option_key TEXT NOT NULL, crop TEXT NOT NULL, '
          'sow TEXT NOT NULL, harvest TEXT NOT NULL, chosen_on TEXT NOT NULL, source TEXT NOT NULL)',
        ),
      ),
    );
  }

  @override
  Future<void> save(DecisionRecord r) async {
    final db = await _open();
    await db.insert(
      'decisions',
      {
        'harvest_on': _key(r.harvestOn),
        'option_key': r.optionKey,
        'crop': r.crop,
        'sow': _key(r.sow),
        'harvest': _key(r.harvest),
        'chosen_on': _key(r.chosenOn),
        'source': r.source,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<DecisionRecord?> forMilestone(DateTime harvestOn, DateTime day) async {
    final db = await _open();
    final rows = await db.query('decisions',
        where: 'harvest_on = ? AND chosen_on <= ?', whereArgs: [_key(harvestOn), _key(day)], limit: 1);
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  @override
  Future<DecisionRecord?> latest(DateTime day) async {
    final db = await _open();
    final rows = await db.query('decisions',
        where: 'chosen_on <= ?', whereArgs: [_key(day)], orderBy: 'harvest_on DESC', limit: 1);
    return rows.isEmpty ? null : _fromRow(rows.single);
  }

  DecisionRecord _fromRow(Map<String, Object?> r) {
    return DecisionRecord(
      harvestOn: DateTime.parse(r['harvest_on'] as String),
      optionKey: r['option_key'] as String,
      crop: r['crop'] as String,
      sow: DateTime.parse(r['sow'] as String),
      harvest: DateTime.parse(r['harvest'] as String),
      chosenOn: DateTime.parse(r['chosen_on'] as String),
      source: r['source'] as String,
    );
  }

  Future<void> close() async => _db?.close();
}

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
