import '../core/clock.dart';
import '../data/models.dart';
import '../domain/rules.dart';
import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';
import '../ui/format.dart';

/// Notification types (§7.2). Each type has a fixed id, so a new notification replaces the old one
/// of the same type instead of stacking (anti-fatigue rule).
enum NotifKind {
  brief(1),
  urgent(2),
  decision(3),
  remind(4),
  pinned(5);

  const NotifKind(this.id);
  final int id;
}

class NotifAction {
  const NotifAction(this.id, this.label);

  /// `chon|<task id>|<option id>` saves the option immediately without opening the app (§8.1).
  final String id;
  final String label;
}

/// Small picture on the right of the notification (style A): task icon, disease photo, or the 3-branch icon
/// of the decision milestone. One glance tells what the message is about.
class NotifPicture {
  const NotifPicture.task(String this.taskIcon) : asset = null, decision = false;
  const NotifPicture.asset(String this.asset) : taskIcon = null, decision = false;
  const NotifPicture.decision() : taskIcon = null, asset = null, decision = true;

  /// Task kind (the task template's `icon` field), drawn with the app's icons.
  final String? taskIcon;

  /// Bundled image, e.g. disease photo `assets/knowledge/benh-bac-la-1.webp`.
  final String? asset;
  final bool decision;
}

class NotifPlan {
  const NotifPlan({
    required this.kind,
    required this.title,
    required this.body,
    this.actions = const [],
    this.at,
    this.payload,
    this.collapsed,
    this.lines = const [],
    this.subText,
    this.picture,
    this.bigPicture = false,
    this.status,
    this.progress,
  });

  final NotifKind kind;
  final String title;

  /// Full content, one point per line.
  final String body;
  final List<NotifAction> actions;

  /// Line shown when the notification is collapsed; null uses [body].
  final String? collapsed;

  /// Lines when expanded (morning bulletin); empty shows [body] as a paragraph.
  final List<String> lines;

  /// Subtext next to the app name, e.g. "Lúa Đông Xuân · ngày 45/95".
  final String? subText;
  final NotifPicture? picture;

  /// When expanded, show [picture] as a big picture (disease alerts).
  final bool bigPicture;

  /// Level used to pick the accent color; null is the default color.
  final FieldStatus? status;

  /// Season progress (day number out of total days).
  final (int, int)? progress;

  /// Scheduled send time; null sends immediately.
  final DateTime? at;

  /// Screen to open when the notification is tapped, e.g. "viec:cho_nuoc" or "moc".
  final String? payload;
}

/// Id of an option button right in the notification or widget. Carries [day], the shared clock's date
/// when tasks were computed: the button may be tapped while the app is closed, when the clock's
/// date is unknown (in demo mode it is the scrubbed day, not the device's real date).
String chooseActionId(String taskId, String optionId, DateTime day) =>
    'chon|$taskId|$optionId|${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

/// Parses a button id; null if it is not an option button. Old ids without a date give a null [day].
({String taskId, String optionId, DateTime? day})? parseChooseAction(String? id) {
  final p = id?.split('|');
  if (p == null || p.length < 3 || p.length > 4 || p[0] != 'chon') return null;
  return (taskId: p[1], optionId: p[2], day: p.length == 4 ? DateTime.tryParse(p[3]) : null);
}

/// Builds the notification list from the day's result (§7.2, §9.1):
/// - Morning bulletin: exactly one per day at a fixed time; tasks and field status; a disease line only when at risk.
/// - Urgent: sent immediately, outside bulletin time.
/// - Decision milestone: when the milestone is open and no plan is picked.
/// - Pinned: when forecast salinity exceeds the knowledge base threshold (N3).
/// "Watch" level sends no notification. [now] is the device's real time, used only for scheduling;
/// tasks and alerts are still computed from the shared clock in [result].
/// [briefMinutes] is the farmer's bulletin time (minutes from midnight); null uses the knowledge base time.
List<NotifPlan> planNotifications(
  DayResult result,
  KnowledgeCatalog catalog,
  AppLocalizations l, {
  required DateTime now,
  int? briefMinutes,
}) {
  final data = result.indices;
  if (data == null) return const [];
  final plans = <NotifPlan>[];

  List<NotifAction> actionsFor(TaskSuggestion t) => result.choices.containsKey(t.template.id)
      ? const []
      : [for (final o in t.template.options.take(3)) NotifAction(chooseActionId(t.template.id, o.id, result.day), o.label)];

  String? chosenLine(TaskSuggestion t) {
    final c = result.choices[t.template.id];
    if (c == null) return null;
    final label = t.template.options.where((o) => o.id == c.optionId).firstOrNull?.label ?? c.optionId;
    return l.notifChosenLine(label);
  }

  // Morning bulletin. Watch-level tasks only show in the app and widget, not in notifications (§7.2).
  final main = result.tasks.where((t) => t.template.level == RiskLevel.chuanBi).firstOrNull;
  final season = data.season;
  final crop = season == null ? null : catalog.crops[season.crop];
  final inSeason = season != null && season.dayInSeason != null && season.expectedLengthDays != null;
  final taskLine = main == null ? l.notifNoTask : l.notifTaskLine(main.template.title.toLowerCase());
  // Task first: it is what the farmer most needs to know at a glance on the lock screen.
  final lines = <String>[
    taskLine,
    if (main != null) if (chosenLine(main) case final cl?) cl,
    if (inSeason)
      l.notifStatusLine(
        (crop?.name ?? season.crop).toLowerCase(),
        (crop?.stageName(season.stage) ?? season.stage ?? '').toLowerCase(),
        season.dayInSeason!,
        season.expectedLengthDays!,
      )
    else
      l.notifFallowLine,
    if (result.diseaseAlerts.isNotEmpty)
      l.notifDiseaseLine(result.diseaseAlerts.map((a) => catalog.diseaseName(a.disease).toLowerCase()).join(', ')),
    if (weatherLine(l, data, result.day) case final wl?) wl,
    // Bulletin prepared from the latest update: states the data date so the farmer knows when numbers are old.
    dataAsOfLine(l, data),
  ];
  final subText = inSeason
      ? l.notifSubText(season.seasonName ?? crop?.name ?? season.crop, season.dayInSeason!, season.expectedLengthDays!)
      : null;
  final progress = inSeason ? (season.dayInSeason!.clamp(0, season.expectedLengthDays!), season.expectedLengthDays!) : null;
  final at = nextBriefTime(now, catalog.notifications.withBrief(briefMinutes));
  // With tasks, level follows the main task; without, it follows overall field status.
  final briefStatus = result.status;
  plans.add(NotifPlan(
    kind: NotifKind.brief,
    title: briefStatus == FieldStatus.noData
        ? l.notifBriefTitle('${at.day}/${at.month}')
        : l.notifWithLevel(l.notifBriefTitle('${at.day}/${at.month}'), _statusWord(l, briefStatus)),
    body: lines.join('\n'),
    collapsed: lines.length > 2 ? l.notifMore(taskLine, lines.length - 2) : taskLine,
    lines: lines,
    subText: subText,
    picture: main == null ? null : NotifPicture.task(main.template.icon ?? ''),
    status: briefStatus,
    progress: progress,
    actions: main == null ? const [] : actionsFor(main),
    at: at,
    payload: main == null ? null : 'viec:${main.template.id}',
  ));

  // Urgent: urgent tasks first, then urgent diseases.
  final urgentTask = result.tasks.where((t) => t.template.level == RiskLevel.khan).firstOrNull;
  final urgentDisease = result.diseaseAlerts.where((a) => a.level == RiskLevel.khan).firstOrNull;
  if (urgentTask != null) {
    plans.add(NotifPlan(
      kind: NotifKind.urgent,
      title: l.notifUrgentTaskTitle(urgentTask.template.title.toLowerCase()),
      body: [plainTerms(urgentTask.reason), if (chosenLine(urgentTask) case final cl?) cl].join('\n'),
      subText: subText,
      picture: NotifPicture.task(urgentTask.template.icon ?? ''),
      status: FieldStatus.act,
      actions: actionsFor(urgentTask),
      payload: 'viec:${urgentTask.template.id}',
    ));
  } else if (urgentDisease != null) {
    final image = catalog.diseases[urgentDisease.disease]?.image;
    plans.add(NotifPlan(
      kind: NotifKind.urgent,
      title: l.notifUrgentDiseaseTitle(catalog.diseaseName(urgentDisease.disease).toLowerCase()),
      body: diseaseReasonLine(l, urgentDisease),
      subText: subText,
      picture: image == null ? null : NotifPicture.asset(image),
      bigPicture: image != null,
      status: FieldStatus.act,
      payload: 'benh:${urgentDisease.disease}',
    ));
  }

  // Decision milestone.
  final m = result.decision;
  if (m != null && result.decisionPending) {
    plans.add(NotifPlan(
      kind: NotifKind.decision,
      title: l.notifDecisionTitle,
      body: l.notifDecisionBody(daysBetween(result.day, m.harvestOn)),
      subText: subText,
      picture: const NotifPicture.decision(),
      actions: [NotifAction('moc', l.notifDecisionAction)],
      payload: 'moc',
    ));
  }

  // Remind an unfinished task, once per run.
  final again = result.remind;
  if (again != null && again.template.level != RiskLevel.theoDoi) {
    plans.add(NotifPlan(
      kind: NotifKind.remind,
      title: l.notifRemindTitle(again.template.title.toLowerCase()),
      body: l.notifRemindBody(result.remindStreak),
      subText: subText,
      picture: NotifPicture.task(again.template.icon ?? ''),
      status: FieldStatus.watch,
      actions: actionsFor(again),
      payload: 'viec:${again.template.id}',
    ));
  }

  // Pinned during the salinity season (N3).
  final threshold = catalog.notifications.pinnedSalinityFrom;
  final salt = data['salinity_forecast_max']?.number;
  if (threshold != null && salt != null && salt >= threshold) {
    plans.add(NotifPlan(
      kind: NotifKind.pinned,
      title: l.notifPinnedTitle(formatValue(salt)),
      body: l.notifPinnedBody,
      subText: subText,
      progress: progress,
    ));
  }
  return plans;
}

/// "Trời: 3 ngày tới mưa khoảng 1 mm, 24–31 °C." from the file's forecast (only days after [day]).
/// Missing rain or temperature means no line; never guessed.
String? weatherLine(AppLocalizations l, DailyIndices data, DateTime day) {
  final days = [...?data.forecast?.days.where((d) => d.date.isAfter(day))].take(3).toList();
  if (days.isEmpty || days.any((d) => d.rainMm == null || d.tMin == null || d.tMax == null)) return null;
  final rain = days.fold<num>(0, (s, d) => s + d.rainMm!);
  final tMin = days.map((d) => d.tMin!).reduce((a, b) => a < b ? a : b);
  final tMax = days.map((d) => d.tMax!).reduce((a, b) => a > b ? a : b);
  return l.notifWeatherLine(days.length, vnNum(rain.round()), vnNum(tMin.round()), vnNum(tMax.round()));
}

/// "Số liệu tính đến: thời tiết 7/10, ảnh vệ tinh 5/10" (top of each tab and end of the morning bulletin).
String dataAsOfLine(AppLocalizations l, DailyIndices data) {
  String dm(DateTime d) => '${d.day}/${d.month}';
  final weather = data.dataAsOf['nasa_power'] ?? data.dataAsOf['gpm_imerg'];
  // Source names written by the pipeline (nasa_hls, nasa_opera_rtc); old names kept for old sample files.
  final sat = data.dataAsOf['nasa_hls'] ?? data.dataAsOf['hls'] ?? data.dataAsOf['nasa_opera_rtc'] ?? data.dataAsOf['sentinel1_rtc'];
  if (weather != null && sat != null) return l.dataAsOfParts(dm(weather), dm(sat));
  if (weather != null) return l.dataAsOfWeather(dm(weather));
  return l.dataAsOf(dm(data.oldestDataDate ?? data.date));
}

/// Dedup key for immediate notifications: same day, same title, same target screen means
/// the same notification. A different day sends again (an ongoing urgent task is reported once a day). Body and
/// buttons are excluded: picking an option changes the body, but must not re-show a dismissed notification.
String sentKey(DateTime day, NotifPlan p) => '${day.year}-${day.month}-${day.day}\n${p.title}\n${p.payload ?? ''}';

/// Next bulletin time: today if not yet reached, otherwise tomorrow morning.
DateTime nextBriefTime(DateTime now, NotificationSettings s) {
  final today = DateTime(now.year, now.month, now.day, s.briefHour, s.briefMinute);
  return now.isBefore(today) ? today : DateTime(now.year, now.month, now.day + 1, s.briefHour, s.briefMinute);
}

String _statusWord(AppLocalizations l, FieldStatus s) => switch (s) {
      FieldStatus.ok => l.statusOk,
      FieldStatus.watch => l.statusWatch,
      FieldStatus.act => l.statusAct,
      FieldStatus.noData => l.statusNoData,
    };
