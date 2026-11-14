import '../core/clock.dart';
import '../data/choice_store.dart';
import '../data/decision_store.dart';
import '../data/indices_source.dart';
import '../data/task_log.dart';
import '../data/models.dart';
import '../knowledge/catalog.dart';
import '../platform/services.dart';
import 'decision.dart';
import 'rules.dart';
import 'self_check.dart';
import 'plan_check.dart';

/// Field status, always shown with a label: OK / Keep an eye / Act now (§7.1).
enum FieldStatus { ok, watch, act, noData }

class DayResult {
  const DayResult({
    required this.day,
    required this.indices,
    required this.tasks,
    required this.diseaseAlerts,
    required this.status,
    this.decision,
    this.decisionMade,
    this.choices = const {},
    this.checks = const {},
    this.remind,
    this.remindStreak = 0,
    this.planCheck,
  });

  final DateTime day;
  final DailyIndices? indices;
  final List<TaskSuggestion> tasks;

  /// Only diseases at risk level "prepare" or higher. On days with no risk
  /// the list is empty and the bulletin does not mention diseases (§9.1).
  final List<DiseaseRisk> diseaseAlerts;
  final FieldStatus status;

  /// Decision milestone, present only when this day is inside the open milestone window (§6.1).
  final DecisionMilestone? decision;

  /// Plan the farmer picked at the open milestone. Once picked, the milestone is no longer reminded.
  final DecisionRecord? decisionMade;

  /// Options picked for today's tasks, counting only picks in the current task run.
  /// Screens should read this instead of the choice store directly (the store remembers picks from old runs).
  final Map<String, Choice> choices;

  /// Satellite self-check results of tasks with recently picked options (§8.3).
  final Map<String, CheckResult> checks;

  /// Tasks to remind today (§7.2): shown exactly [remindStreak] days in a row, no pick,
  /// no sign from the satellite. Exactly equal, so each run is reminded only once.
  final TaskSuggestion? remind;
  final int remindStreak;

  /// Satellite re-check of the crop picked at the previous decision milestone, once the new season starts (§3.4).
  final PlanCheck? planCheck;

  /// Milestone open and no plan picked: only now is the "decision milestone" notification sent.
  bool get decisionPending => decision != null && decisionMade == null;
}

/// Only self-check picks within this window; older ones were concluded earlier.
const _checkLookbackDays = 30;

/// Shared update function (§11.1): WorkManager, app open and the demo scrubber
/// all call [runDay]. No separate code path for the demo (hard rule 6).
class UpdateEngine {
  UpdateEngine({
    required this.source,
    required this.catalog,
    required this.notifications,
    required this.widget,
    this.choiceStore,
    this.decisionStore,
    this.taskLog,
  });

  final IndicesSource source;
  final KnowledgeCatalog catalog;
  final NotificationService notifications;
  final WidgetBridge widget;

  /// Null skips picks and self-check (e.g. in some tests).
  final ChoiceStore? choiceStore;
  final DecisionStore? decisionStore;
  final TaskLog? taskLog;

  /// Computes tasks and alerts for [day] without posting anything. Only writes the task log
  /// (writing the same day again changes nothing, so repeated calls give the same result).
  Future<DayResult> compute(DateTime day) async {
    final data = await source.latestAsOf(day);
    if (data == null) {
      return DayResult(day: day, indices: null, tasks: const [], diseaseAlerts: const [], status: FieldStatus.noData);
    }
    final tasks = evaluateTasks(catalog, data);
    final alerts = [
      for (final r in data.diseaseRisk)
        if (r.level == RiskLevel.chuanBi || r.level == RiskLevel.khan) r,
    ]..sort((a, b) => b.level.index.compareTo(a.level.index));
    final milestone = milestoneFor(data.season, leadDays: catalog.decisionLeadDays);
    final decision = milestone != null && milestone.isOpen(day) ? milestone : null;
    final decisionMade = decision == null ? null : await decisionStore?.forMilestone(decision.harvestOn, day);
    final allChoices = await choiceStore?.latestAsOf(day) ?? const <String, Choice>{};
    final checks = <String, CheckResult>{
      for (final c in allChoices.values)
        if (daysBetween(c.chosenOn, day) <= _checkLookbackDays)
          if (catalog.tasks.where((t) => t.id == c.taskId).firstOrNull case final task?)
            c.taskId: checkChoice(task: task, choice: c, taskDay: c.chosenOn, data: data, today: day),
    };
    final log = taskLog;
    final streaks = <String, int>{};
    if (log != null) {
      for (final t in tasks) {
        await log.record(t.template.id, day);
        streaks[t.template.id] = await log.streak(t.template.id, day);
      }
    }
    // A pick only applies to the task run it was made in. A task that turns off and on again (next season, or a few
    // weeks later) is a new run: show the option buttons again, remind and self-check as a new task.
    final choices = <String, Choice>{
      for (final t in tasks)
        if (allChoices[t.template.id] case final c? when _inCurrentRun(c, streaks[t.template.id], day)) t.template.id: c,
    };
    TaskSuggestion? remind;
    var remindStreak = 0;
    if (log != null) {
      final after = catalog.notifications.remindAfterDays;
      for (final t in tasks) {
        if (choices.containsKey(t.template.id)) continue;
        final n = streaks[t.template.id]!;
        if (n != after) continue;
        final start = DateTime(day.year, day.month, day.day - (n - 1));
        final seen = checkChoice(task: t.template, choice: null, taskDay: start, data: data, today: day);
        if (seen.outcome == CheckOutcome.daLamTheoVeTinh) continue;
        remind = t;
        remindStreak = n;
        break;
      }
    }
    final urgent = tasks.any((t) => t.template.level == RiskLevel.khan) || alerts.any((a) => a.level == RiskLevel.khan);
    final status = urgent
        ? FieldStatus.act
        : (tasks.isNotEmpty || alerts.isNotEmpty || (decision != null && decisionMade == null))
            ? FieldStatus.watch
            : FieldStatus.ok;
    return DayResult(
      day: day,
      indices: data,
      tasks: tasks,
      // Mention only the 1–2 highest-risk diseases each time (§9.1).
      diseaseAlerts: alerts.take(2).toList(),
      status: status,
      decision: decision,
      decisionMade: decisionMade,
      choices: choices,
      checks: checks,
      remind: remind,
      remindStreak: remindStreak,
      planCheck: checkPlannedCrop(
        await decisionStore?.latest(day),
        data,
        day,
        earlyDays: catalog.planCheckEarlyDays,
        lateDays: catalog.planCheckLateDays,
      ),
    );
  }

  /// Pick [c] belongs to the current task run: made on or after the first day of the consecutive days with this task.
  /// Without a task log (some tests) the run is assumed to be at most [_checkLookbackDays] days long.
  static bool _inCurrentRun(Choice c, int? streak, DateTime day) {
    final runDays = streak ?? _checkLookbackDays + 1;
    final ago = daysBetween(c.chosenOn, day);
    return ago >= 0 && ago < runDays;
  }

  /// Computes, then posts notifications and refreshes the widget.
  Future<DayResult> runDay(DateTime day) async {
    final result = await compute(day);
    await publish(result);
    return result;
  }

  /// Posts notifications and refreshes the widget for an already computed result.
  Future<void> publish(DayResult result) async {
    await notifications.publish(result);
    await widget.update(result);
  }
}
