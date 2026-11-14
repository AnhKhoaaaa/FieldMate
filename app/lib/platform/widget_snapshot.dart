import '../core/clock.dart';
import '../data/models.dart';
import '../domain/rules.dart';
import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';
import 'notification_plan.dart';
import '../ui/format.dart';

/// Data keys the widget reads (via home_widget). The widget only draws, never computes (app/README.md):
/// FE can change the widget UI freely as long as it reads these keys.
abstract final class WidgetKeys {
  static const title = 'title';
  static const progress = 'progress';
  static const progressText = 'progress_text';
  static const status = 'status';
  static const statusText = 'status_text';
  static const task = 'task';
  static const taskHint = 'task_hint';
  static const actionId = 'action_id';
  static const actionLabel = 'action_label';
  static const open = 'open';

  /// Disease alert line (prepare, urgent level) and the screen opened when it is tapped.
  static const alert = 'alert';
  static const alertOpen = 'alert_open';
  static const alertUrgent = 'alert_urgent';
  static const updated = 'updated';

  // For the field-photo widget style (4×3 size, progress ring at 2×2).
  /// Season name, e.g. "Lúa Đông Xuân".
  static const season = 'season';

  /// Icon kind of the main task (the task template's `icon` field); `moc` at the decision milestone.
  static const taskIcon = 'task_icon';

  /// Both ends of the progress bar: "Gieo 6/1", "Gặt ~10/4".
  static const progressStart = 'progress_start';
  static const progressEnd = 'progress_end';

  /// Forecast for the coming days, one cell per day "21/2 25–30°", separated by "|".
  static const weather = 'weather';

  /// Second and third option buttons (4×3 size); the first is [actionId], [actionLabel].
  static const action2Id = 'action2_id';
  static const action2Label = 'action2_label';
  static const action3Id = 'action3_id';
  static const action3Label = 'action3_label';

  /// Bundled disease photo for the disease alert line, e.g. `assets/knowledge/benh-bac-la-1.webp`.
  static const alertImage = 'alert_image';

  /// Short day count inside the progress ring: "45/95".
  static const dayShort = 'day_short';

  /// Open-screen button (not an option button), e.g. "Xem 3 cách" at the decision milestone; opens [open].
  static const openLabel = 'open_label';
}

/// Keys read by the web fallback (contracts/web-snapshot.schema.json). Keys added later for the Android widget
/// are left out of the web version so its contract does not change.
const webWidgetKeys = {
  WidgetKeys.title, WidgetKeys.progress, WidgetKeys.progressText, WidgetKeys.status, WidgetKeys.statusText,
  WidgetKeys.task, WidgetKeys.taskHint, WidgetKeys.actionId, WidgetKeys.actionLabel, WidgetKeys.open,
  WidgetKeys.alert, WidgetKeys.alertOpen, WidgetKeys.alertUrgent, WidgetKeys.updated,
};

/// Data older than this makes the widget and the top of each tab show "chưa cập nhật được" (could not update) (§7.3).
const staleAfter = Duration(days: 2);

/// The latest on-device indices file is older than [staleAfter] relative to the viewed day.
bool isStale(DateTime day, DailyIndices data) => day.difference(data.date) > staleAfter;

/// Builds widget data from the day's result (§7.3). [now] is the device's real time,
/// used only for "Cập nhật lúc ..." (updated at).
Map<String, Object> widgetSnapshot(DayResult r, KnowledgeCatalog catalog, AppLocalizations l, {required DateTime now}) {
  final data = r.indices;
  final season = data?.season;
  final crop = season == null ? null : catalog.crops[season.crop];
  final day = season?.dayInSeason, length = season?.expectedLengthDays;
  final task = r.tasks.firstOrNull;

  final String taskText;
  String hint = '';
  String open = '';
  String taskIcon = '';
  // At most 3 option buttons; the medium widget draws only the first, 4×3 draws all 3.
  final actions = <(String, String)>[];
  if (r.decisionPending) {
    taskText = l.widgetDecision;
    final m = r.decision;
    if (m != null) hint = l.notifDecisionBody(daysBetween(r.day, m.harvestOn));
    open = 'moc';
    taskIcon = 'moc';
  } else if (task != null) {
    taskText = task.template.title;
    final reason = plainTerms(task.reason);
    hint = reason.length > 90 ? '${reason.substring(0, 88)}…' : reason;
    open = 'viec:${task.template.id}';
    taskIcon = task.template.icon ?? '';
    if (!r.choices.containsKey(task.template.id)) {
      for (final o in task.template.options.take(3)) {
        actions.add((chooseActionId(task.template.id, o.id, r.day), o.shortLabel));
      }
    }
  } else {
    taskText = data == null ? l.statusNoData : l.noTasks;
  }

  // Most severe disease today; watch level is not shown on the widget as an alert.
  final disease = ([...r.diseaseAlerts]..sort((a, b) => b.level.index.compareTo(a.level.index))).firstOrNull;

  final stale = data == null || isStale(r.day, data);
  final sow = season?.sowDate;
  (String, String) action(int i) => i < actions.length ? actions[i] : ('', '');
  return {
    WidgetKeys.title: season == null
        ? l.widgetFallow
        : [crop?.name ?? season.crop, crop?.stageName(season.stage) ?? season.stage].whereType<String>().join(' · '),
    WidgetKeys.progress: day != null && length != null && length > 0 ? (day * 100 ~/ length).clamp(0, 100) : 0,
    WidgetKeys.progressText: day != null && length != null ? l.dayInSeason(day, length) : '',
    WidgetKeys.status: r.status.name,
    WidgetKeys.statusText: switch (r.status) {
      FieldStatus.ok => l.statusOk,
      FieldStatus.watch => l.statusWatch,
      FieldStatus.act => l.statusAct,
      FieldStatus.noData => l.statusNoData,
    },
    WidgetKeys.task: taskText,
    WidgetKeys.taskHint: hint,
    WidgetKeys.actionId: action(0).$1,
    WidgetKeys.actionLabel: action(0).$2,
    WidgetKeys.action2Id: action(1).$1,
    WidgetKeys.action2Label: action(1).$2,
    WidgetKeys.action3Id: action(2).$1,
    WidgetKeys.action3Label: action(2).$2,
    // Only a real season name (e.g. "Lúa Đông Xuân"); without one the widget shows crop · stage.
    WidgetKeys.season: season?.seasonName ?? '',
    WidgetKeys.openLabel: r.decisionPending ? l.notifDecisionAction : '',
    WidgetKeys.taskIcon: taskIcon,
    WidgetKeys.dayShort: day != null && length != null ? '$day/$length' : '',
    WidgetKeys.progressStart: sow == null ? '' : l.widgetSowOn(dm(sow)),
    WidgetKeys.progressEnd: sow == null || length == null
        ? ''
        : l.widgetHarvestAbout(dm(DateTime(sow.year, sow.month, sow.day + length))),
    WidgetKeys.weather: data == null ? '' : _weatherCells(l, data, r.day),
    WidgetKeys.alertImage: disease == null ? '' : catalog.diseases[disease.disease]?.image ?? '',
    WidgetKeys.open: open,
    WidgetKeys.alert: disease == null ? '' : l.diseaseLikely(catalog.diseaseName(disease.disease).toLowerCase()),
    WidgetKeys.alertOpen: disease == null ? '' : 'benh:${disease.disease}',
    WidgetKeys.alertUrgent: disease?.level == RiskLevel.khan,
    WidgetKeys.updated: stale
        ? l.widgetStale
        : l.widgetUpdatedAt('${now.hour}:${now.minute.toString().padLeft(2, '0')}'),
  };
}

/// Forecast cells for days after [day] (at most 3): "21/2 25–30°". Days missing temperature are skipped, never guessed.
String _weatherCells(AppLocalizations l, DailyIndices data, DateTime day) => [
      for (final d in [...?data.forecast?.days.where((d) => d.date.isAfter(day))].take(3))
        if (d.tMin != null && d.tMax != null) l.widgetWeatherCell(dm(d.date), vnNum(d.tMin!.round()), vnNum(d.tMax!.round())),
    ].join('|');
