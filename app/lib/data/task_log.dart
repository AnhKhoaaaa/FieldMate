import 'package:sqflite/sqflite.dart';

/// Log of the days the app proposed each task, to know how many days in a row a task was shown
/// ("remind unfinished task" notification, §7.2).
abstract interface class TaskLog {
  /// Records that task [taskId] was proposed on [day]. Recording the same day again changes nothing.
  Future<void> record(String taskId, DateTime day);

  /// Consecutive days up to [day] (inclusive) on which the task was proposed. Reads only days not after [day].
  Future<int> streak(String taskId, DateTime day);

  /// All records from [from] to [to] (inclusive), ordered by date. Used to draw the season history.
  Future<List<(String taskId, DateTime day)>> entries(DateTime from, DateTime to);
}

class MemoryTaskLog implements TaskLog {
  final Set<String> _rows = {};

  @override
  Future<void> record(String taskId, DateTime day) async => _rows.add('$taskId|${_key(day)}');

  @override
  Future<List<(String, DateTime)>> entries(DateTime from, DateTime to) async {
    final out = [
      for (final r in _rows)
        if (r.split('|') case [final id, final d] when d.compareTo(_key(from)) >= 0 && d.compareTo(_key(to)) <= 0)
          (id, DateTime.parse(d)),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    return out;
  }

  @override
  Future<int> streak(String taskId, DateTime day) async {
    var n = 0;
    while (_rows.contains('$taskId|${_key(DateTime(day.year, day.month, day.day - n))}')) {
      n++;
    }
    return n;
  }
}

class SqfliteTaskLog implements TaskLog {
  /// [dbFactory] and [dbPath] let tests run with an in-memory database.
  SqfliteTaskLog({this.dbFactory, this.dbPath});

  final DatabaseFactory? dbFactory;
  final String? dbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final factory = dbFactory ?? databaseFactory;
    final path = dbPath ?? '${await factory.getDatabasesPath()}/tro_ly_mua_vu_task_log.db';
    return _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) =>
            db.execute('CREATE TABLE task_log(task_id TEXT NOT NULL, day TEXT NOT NULL, PRIMARY KEY (task_id, day))'),
      ),
    );
  }

  @override
  Future<void> record(String taskId, DateTime day) async {
    final db = await _open();
    await db.insert('task_log', {'task_id': taskId, 'day': _key(day)}, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  @override
  Future<int> streak(String taskId, DateTime day) async {
    final db = await _open();
    final rows = await db.query('task_log',
        columns: ['day'], where: 'task_id = ? AND day <= ?', whereArgs: [taskId, _key(day)], orderBy: 'day DESC', limit: 60);
    final days = {for (final r in rows) r['day'] as String};
    var n = 0;
    while (days.contains(_key(DateTime(day.year, day.month, day.day - n)))) {
      n++;
    }
    return n;
  }

  @override
  Future<List<(String, DateTime)>> entries(DateTime from, DateTime to) async {
    final db = await _open();
    final rows = await db.query('task_log',
        where: 'day >= ? AND day <= ?', whereArgs: [_key(from), _key(to)], orderBy: 'day, task_id');
    return [for (final r in rows) (r['task_id'] as String, DateTime.parse(r['day'] as String))];
  }

  Future<void> close() async => _db?.close();
}

String _key(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
