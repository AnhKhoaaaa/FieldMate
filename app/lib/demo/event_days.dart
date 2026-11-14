import '../data/choice_store.dart';
import '../data/decision_store.dart';
import '../data/indices_source.dart';
import '../data/models.dart';
import '../data/task_log.dart';
import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';
import '../platform/services.dart';

/// Kinds of days where the scrubber auto-pauses.
enum DemoEventKind {
  /// Next-season decision milestone opens (§6.1).
  decision,

  /// A disease reaches the urgent level.
  urgentDisease,

  /// A new task the farmer needs to do.
  task,
}

/// A day where the scrubber auto-pauses, with the task or disease name to show on the demo bar.
class DemoEvent {
  const DemoEvent(this.day, this.kind, [this.names = const []]);

  final DateTime day;
  final DemoEventKind kind;

  /// New task name ([DemoEventKind.task]) or urgent disease name ([DemoEventKind.urgentDisease]).
  final List<String> names;

  @override
  String toString() => 'DemoEvent(${day.toIso8601String().substring(0, 10)}, ${kind.name}, $names)';
}

/// Precomputes the days where the scrubber auto-pauses (§11.1): the day the next-season decision milestone
/// opens, the day a disease newly turns urgent, and the day a new task appears (compared with the day before).
/// Days that only repeat an old task do not pause. When a day has several, the order above wins.
///
/// Uses a separate engine with the same source and knowledge base, stored in memory, calling only [UpdateEngine.compute]
/// sequentially from the first day, so it posts no notifications, refreshes no widget and writes nothing to app storage.
///
/// The farmer's demo picks cannot be known in advance, so decision milestones only pause on the opening day.
Future<List<DemoEvent>> findDemoEvents({
  required IndicesSource source,
  required KnowledgeCatalog catalog,
  required Iterable<DateTime> days,
  NotificationService? notifications,
  WidgetBridge? widget,
}) async {
  final engine = UpdateEngine(
    source: source,
    catalog: catalog,
    notifications: notifications ?? RecordingNotificationService(),
    widget: widget ?? RecordingWidgetBridge(),
    choiceStore: MemoryChoiceStore(),
    decisionStore: MemoryDecisionStore(),
    taskLog: MemoryTaskLog(),
  );
  var tasksBefore = <String>{};
  var urgentBefore = <String>{};
  var decisionBefore = false;
  final found = <DemoEvent>[];
  for (final d in days) {
    final day = DateTime(d.year, d.month, d.day);
    final result = await engine.compute(day);
    final tasks = {for (final t in result.tasks) t.template.id};
    final urgent = {for (final a in result.diseaseAlerts) if (a.level == RiskLevel.khan) a.disease};
    final decision = result.decision != null;
    final newTasks = [for (final t in result.tasks) if (!tasksBefore.contains(t.template.id)) t.template.title];
    final newUrgent = [for (final id in urgent.difference(urgentBefore)) catalog.diseaseName(id)];
    if (decision && !decisionBefore) {
      found.add(DemoEvent(day, DemoEventKind.decision));
    } else if (newUrgent.isNotEmpty) {
      found.add(DemoEvent(day, DemoEventKind.urgentDisease, newUrgent));
    } else if (newTasks.isNotEmpty) {
      found.add(DemoEvent(day, DemoEventKind.task, newTasks));
    }
    tasksBefore = tasks;
    urgentBefore = urgent;
    decisionBefore = decision;
  }
  return found;
}

/// Only the days of [findDemoEvents]: the per-day snapshot export uses the same days (`web_export.dart`).
Future<List<DateTime>> findEventDays({
  required IndicesSource source,
  required KnowledgeCatalog catalog,
  required AppLocalizations l10n,
  required Iterable<DateTime> days,
  NotificationService? notifications,
  WidgetBridge? widget,
}) async =>
    [
      for (final e in await findDemoEvents(
        source: source,
        catalog: catalog,
        days: days,
        notifications: notifications,
        widget: widget,
      ))
        e.day,
    ];
