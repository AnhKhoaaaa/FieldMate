import 'package:sqflite/sqflite.dart';

/// Option the farmer picked for a task (§8.1), with the pick date for satellite self-check.
class Choice {
  const Choice(this.taskId, this.optionId, this.chosenOn);

  final String taskId;
  final String optionId;

  /// Date from the shared clock, not system time.
  final DateTime chosenOn;
}

/// Store for picked options. Kept on device so it survives going offline.
abstract interface class ChoiceStore {
  Future<void> save(Choice choice);

  /// Latest pick per task, counting only picks not after [day]
  /// (no-lookahead rule: scrubbing the demo backwards hides future picks).
  Future<Map<String, Choice>> latestAsOf(DateTime day);

  /// All picks not after [day], ordered by pick date. Used to draw the season history.
  Future<List<Choice>> allAsOf(DateTime day);
}

class MemoryChoiceStore implements ChoiceStore {
  final List<Choice> _items = [];

  @override
  Future<void> save(Choice choice) async {
    _items.removeWhere((c) => c.taskId == choice.taskId && _key(c.chosenOn) == _key(choice.chosenOn));
    _items.add(choice);
  }

  @override
  Future<Map<String, Choice>> latestAsOf(DateTime day) async {
    final limit = _key(day);
    final sorted = _items.where((c) => _key(c.chosenOn).compareTo(limit) <= 0).toList()
      ..sort((a, b) => _key(a.chosenOn).compareTo(_key(b.chosenOn)));
    return {for (final c in sorted) c.taskId: c};
  }

  @override
  Future<List<Choice>> allAsOf(DateTime day) async => [
        for (final c in _items)
          if (_key(c.chosenOn).compareTo(_key(day)) <= 0) c,
      ]..sort((a, b) => _key(a.chosenOn).compareTo(_key(b.chosenOn)));
}

class SqfliteChoiceStore implements ChoiceStore {
  /// [dbFactory] and [dbPath] let tests run with an in-memory database.
  SqfliteChoiceStore({this.dbFactory, this.dbPath});

  final DatabaseFactory? dbFactory;
  final String? dbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final factory = dbFactory ?? databaseFactory;
    final path = dbPath ?? '${await factory.getDatabasesPath()}/tro_ly_mua_vu.db';
    return _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE choices('
          'task_id TEXT NOT NULL, chosen_on TEXT NOT NULL, option_id TEXT NOT NULL, '
          'PRIMARY KEY (task_id, chosen_on))',
        ),
      ),
    );
  }

  @override
  Future<void> save(Choice choice) async {
    final db = await _open();
    await db.insert(
      'choices',
      {'task_id': choice.taskId, 'chosen_on': _key(choice.chosenOn), 'option_id': choice.optionId},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<Map<String, Choice>> latestAsOf(DateTime day) async => {for (final c in await allAsOf(day)) c.taskId: c};

  @override
  Future<List<Choice>> allAsOf(DateTime day) async {
    final db = await _open();
    final rows = await db.query('choices', where: 'chosen_on <= ?', whereArgs: [_key(day)], orderBy: 'chosen_on');
    return [
      for (final r in rows)
        Choice(r['task_id'] as String, r['option_id'] as String, DateTime.parse(r['chosen_on'] as String)),
    ];
  }

  Future<void> close() async => _db?.close();
}

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
