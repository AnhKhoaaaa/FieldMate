import '../core/clock.dart';
import '../data/choice_store.dart';
import '../data/models.dart';
import '../data/task_log.dart';
import '../knowledge/catalog.dart';
import 'self_check.dart';

/// A task run: consecutive days the app proposed the same task (same notion of "run" as
/// update_engine). Used by the Season Map and Crop Condition tabs (§7.5).
class TaskRun {
  const TaskRun({required this.template, required this.start, required this.end, this.choice, this.check});

  final TaskTemplate template;
  final DateTime start;
  final DateTime end;

  /// The farmer's pick in this run, if any.
  final Choice? choice;

  /// Satellite self-check result (§8.3).
  final CheckResult? check;

  /// The run continues through today.
  bool ongoingOn(DateTime day) => daysBetween(end, day) <= 0;
}

class SeasonHistory {
  const SeasonHistory(this.runs);

  final List<TaskRun> runs;

  int get reported => runs.length;
  int get chosen => runs.where((r) => r.choice != null).length;

  /// Task run the satellite has concluded on (done, different from pick, not done).
  int get satelliteChecked => runs.where((r) => r.check != null && _concluded.contains(r.check!.outcome)).length;

  static const _concluded = {
    CheckOutcome.daLamChac,
    CheckOutcome.daLamTheoVeTinh,
    CheckOutcome.khacLuaChon,
    CheckOutcome.khongLamChac,
  };
}

/// Builds the task history from [from] to [day] from the task log and choice store.
/// Uses data up to [day] only (no-lookahead rule): both the log and picks are read "not after [day]".
Future<SeasonHistory> buildSeasonHistory({
  required KnowledgeCatalog catalog,
  required TaskLog log,
  required ChoiceStore choices,
  required DailyIndices data,
  required DateTime from,
  required DateTime day,
}) async {
  final entries = await log.entries(from, day);
  final picks = await choices.allAsOf(day);
  final byTask = <String, List<DateTime>>{};
  for (final (id, d) in entries) {
    (byTask[id] ??= []).add(d);
  }

  final runs = <TaskRun>[];
  for (final MapEntry(key: id, value: days) in byTask.entries) {
    final template = catalog.tasks.where((t) => t.id == id).firstOrNull;
    if (template == null) continue;
    days.sort();
    var start = days.first, end = days.first;
    void close() {
      final choice = picks.where((c) => c.taskId == id && daysBetween(start, c.chosenOn) >= 0 && daysBetween(c.chosenOn, end) >= 0).lastOrNull;
      runs.add(TaskRun(
        template: template,
        start: start,
        end: end,
        choice: choice,
        check: checkChoice(task: template, choice: choice, taskDay: start, data: data, today: day),
      ));
    }

    for (final d in days.skip(1)) {
      if (daysBetween(end, d) == 1) {
        end = d;
      } else {
        close();
        start = d;
        end = d;
      }
    }
    close();
  }
  runs.sort((a, b) => a.start.compareTo(b.start));
  return SeasonHistory(runs);
}
