import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/models.dart';
import '../../domain/decision.dart';
import '../../domain/rules.dart';
import '../../domain/self_check.dart';
import '../../domain/update_engine.dart';
import '../../domain/plan_check.dart';
import '../../knowledge/catalog.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../navigation.dart';
import '../theme/tokens.dart';
import '../widgets/expand.dart';
import '../widgets/glass.dart';
import '../widgets/task_icon.dart';
import '../widgets/term_text.dart';
import 'tab_frame.dart';

/// Today tab (design doc §8.2): season progress → weather → decision milestone → tasks → diseases → latest satellite check.
class TodayTab extends ConsumerWidget {
  const TodayTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(todayResultProvider);
    final catalog = ref.watch(catalogProvider).value;
    // When the day changes (demo scrubber, new day), keep the previous day's numbers while computing; no loading flicker.
    return result.when(
      skipLoadingOnReload: true,
      loading: () => const TabFrame(children: [_LoadingCard()]),
      error: (e, _) => NoDataView(message: l.loadError('$e')),
      data: (r) {
        final data = r.indices;
        if (data == null || catalog == null) return const NoDataView();
        final urgentTasks = r.tasks.where((t) => t.template.level == RiskLevel.khan);
        final urgentDiseases = r.diseaseAlerts.where((d) => d.level == RiskLevel.khan);
        final watched = data.diseaseRisk.where((d) => d.level == RiskLevel.theoDoi).toList();
        return TabFrame(
          children: [
            // Urgent tasks go on top, before the progress card.
            for (final t in urgentTasks)
              TaskAlertPill(
                title: t.template.localizedTitle,
                body: plainTerms(t.reason),
                onOpen: () => openTask(context, t),
              ),
            for (final d in urgentDiseases)
              AlertPill(
                urgent: true,
                title: l.diseaseLikely(catalog.diseaseName(d.disease).toLowerCase()),
                body: diseaseReasonLine(l, d),
                onTap: () => openDisease(context, d),
              ),
            SeasonCard(data: data, catalog: catalog, day: r.day),
            WeatherSection(data: data, day: r.day),
            if (r.decisionPending) _DecisionPill(milestone: r.decision!, day: r.day),
            SectionTitle(l.todayTasks),
            if (r.tasks.isEmpty) EmptyCard(l.noTasksLong),
            for (final t in r.tasks) TaskCard(task: t, chosen: r.choices[t.template.id]?.optionId),
            // Sections with nothing today still show, stating there is nothing.
            SectionTitle(l.diseaseTitle),
            for (final d in r.diseaseAlerts.where((d) => d.level != RiskLevel.khan))
              AlertPill(
                title: l.diseaseLikely(catalog.diseaseName(d.disease).toLowerCase()),
                body: diseaseReasonLine(l, d),
                onTap: () => openDisease(context, d),
              ),
            // Only say "không có" when there is no disease at all, including watch level; otherwise the two cards contradict each other.
            if (r.diseaseAlerts.isEmpty && watched.isEmpty) EmptyCard(l.noDiseaseRisk, icon: Icons.eco_rounded),
            // Watch-level diseases: tap the card to list each; tap a disease name to open its card.
            if (watched.isNotEmpty) _WatchedDiseases(watched: watched, catalog: catalog),
            ..._satelliteSection(l, r, data, catalog),
            // Legend for the dots next to the numbers above (color never stands alone).
            const ConfidenceLegend(),
          ],
        );
      },
    );
  }

  List<Widget> _satelliteSection(AppLocalizations l, DayResult r, DailyIndices data, KnowledgeCatalog catalog) {
    final rows = <(DateTime, String, String)>[];
    for (final e in r.checks.entries) {
      final task = catalog.tasks.where((t) => t.id == e.key).firstOrNull;
      final choice = r.choices[e.key];
      if (task == null) continue;
      rows.add((
        e.value.evidence?.date ?? choice?.chosenOn ?? r.day,
        l.checkOfTask(task.title.toLowerCase()),
        checkOutcomeText(l, e.value.outcome),
      ));
    }
    // Satellite re-check of the crop picked at the decision milestone (§3.4). Nothing shown while waiting for the sowing date.
    if (r.planCheck case final c? when c.state != PlanState.waiting) {
      final crop = (catalog.crops[c.plan.crop]?.name ?? c.plan.crop).toLowerCase();
      rows.add((c.seenOn ?? r.day, l.planCheckTitle(crop), planCheckText(l, c)));
    }
    for (final e in data.seasonEvents) {
      final ago = daysBetween(e.date, r.day);
      final text = seasonEventText(l, e.type);
      if (ago >= 0 && ago <= 14 && text != null) rows.add((e.date, text, e.confidence.reason));
    }
    if (rows.isEmpty) {
      return [SectionTitle(l.satelliteChecked), EmptyCard(l.noSatelliteNews, icon: Icons.satellite_alt_rounded)];
    }
    rows.sort((a, b) => b.$1.compareTo(a.$1));
    return [
      SectionTitle(l.satelliteChecked),
      GlassCard(
        child: Column(
          children: [
            for (final (i, row) in rows.take(4).indexed) ...[
              if (i > 0) const Divider(height: 20, color: AppColors.divider),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 52, child: Text(dm(row.$1), style: AppText.caption)),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(row.$2, style: AppText.body.copyWith(fontWeight: FontWeight.w500)),
                        if (row.$3.isNotEmpty) Text(row.$3, style: AppText.label),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

/// First sentence of a reason paragraph, so the card keeps one short line.
String firstSentence(String s) {
  final i = s.indexOf('. ');
  return i < 0 ? s : s.substring(0, i + 1);
}


String checkOutcomeText(AppLocalizations l, CheckOutcome o) => switch (o) {
  CheckOutcome.daLamChac => l.checkDoneSure,
  CheckOutcome.daLamTheoVeTinh => l.checkDoneBySatellite,
  CheckOutcome.khacLuaChon => l.checkOtherOption,
  CheckOutcome.chuaKhop => l.checkNotMatched,
  CheckOutcome.khongLamChac => l.checkSkipSure,
  CheckOutcome.chuaRo => l.checkUnclear,
  CheckOutcome.chuaKiem => l.checkPending,
  CheckOutcome.khongKiemDuoc => l.checkUncheckable,
};

String planCheckText(AppLocalizations l, PlanCheck c) => switch (c.state) {
  PlanState.matches => c.plannedRice ? l.planMatchesRice : l.planMatchesUpland,
  PlanState.differs => c.plannedRice ? l.planDiffersRice : l.planDiffersUpland,
  PlanState.notSeen => l.planNotSeen(dm(c.plan.sow)),
  PlanState.waiting => '',
};

String? seasonEventText(AppLocalizations l, String type) => switch (type) {
  'flooded' => l.eventFlooded,
  'green_up' => l.eventGreenUp,
  'water_up' => l.eventWaterUp,
  'water_down' => l.eventWaterDown,
  'harvested' => l.eventHarvested,
  _ => null,
};

/// Satellite sign checked for an option ("vệ tinh kiểm: mặt nước tăng").
String? checkSignText(AppLocalizations l, TaskOption o) => switch (o.checkEvent) {
  'water_up' => l.signWaterUp,
  'water_down' => l.signWaterDown,
  null => null,
  _ => l.signOther,
};

/// First load: glass cards with a sweeping shimmer where the progress card and stat row go.
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      ShimmerCard(height: 200),
      SizedBox(height: AppSpace.gap),
      ShimmerCard(height: 110),
    ],
  );
}

/// Season progress card, in place of the reference's Weather card: big day count, stage names above the bar, dates below.
class SeasonCard extends StatelessWidget {
  const SeasonCard({super.key, required this.data, required this.catalog, required this.day});

  final DailyIndices data;
  final KnowledgeCatalog catalog;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = data.season;
    final n = s?.dayInSeason, len = s?.expectedLengthDays;
    if (s == null || n == null || len == null || len <= 0) {
      return GlassCard(
        child: CardHeader(icon: Icons.landscape_rounded, title: Text(l.fallowNow)),
      );
    }
    final crop = catalog.crops[s.crop];
    final stages = crop?.stages ?? const <StageInfo>[];
    final p = (n / len).clamp(0.0, 1.0);
    final sow = s.sowDate;
    // The decision milestone is gone after the expected harvest date: then compute harvest from sowing date plus season length.
    final harvest = milestoneFor(s, leadDays: catalog.decisionLeadDays)?.harvestOn ??
        (sow == null ? null : DateTime(sow.year, sow.month, sow.day + len));
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            icon: Icons.grass_rounded,
            title: Text([crop?.name ?? s.crop, crop?.stageName(s.stage)].whereType<String>().join(' · ')),
            trailing: _SmallChip(l.dayInSeason(n, len)),
          ),
          const SizedBox(height: 14),
          _DayNumber(
            progress: p,
            number: TextSpan(
              children: [
                TextSpan(text: '$n', style: AppText.display),
                TextSpan(text: ' ${l.dayUnit}', style: AppText.label),
              ],
            ),
            // The free side shows days left until harvest (same harvest date as under the bar); past the expected harvest
            // with no harvest seen by the satellite, it shows how many days overdue.
            aside: harvest == null
                ? null
                : daysBetween(day, harvest) >= 0
                    ? l.harvestInDays(daysBetween(day, harvest))
                    : l.pastHarvestDays(-daysBetween(day, harvest)),
          ),
          const SizedBox(height: 10),
          if (stages.isNotEmpty)
            Row(
              children: [
                for (final st in stages)
                  Expanded(
                    // 5 stages across a phone width: wrap to 2 lines ("làm / đòng") instead of overlapping text.
                    child: Text(
                      st.name.toLowerCase(),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: AppText.caption.copyWith(
                        height: 1.15,
                        color: st.id == s.stage ? AppColors.text : AppColors.textMuted,
                        fontWeight: st.id == s.stage ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          const SizedBox(height: 8),
          ProgressGradient(progress: p),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: sow == null ? const SizedBox() : Text(l.sowOn(dm(sow)), style: AppText.caption)),
              if (harvest != null)
                Expanded(
                  child: Text(l.harvestAround(dm(harvest)), style: AppText.caption, textAlign: TextAlign.end),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The big day count is centered right above the bar's "today" marker (like the reference's 22°), never overflowing the card.
/// The [aside] line goes on whichever side has more room, so the card is not half empty.
class _DayNumber extends StatelessWidget {
  const _DayNumber({required this.progress, required this.number, this.aside});

  final double progress;
  final TextSpan number;
  final String? aside;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth;
      final tp = TextPainter(
        text: number,
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final left = (w * progress - tp.width / 2).clamp(0.0, math.max(0.0, w - tp.width)).toDouble();
      final spaceLeft = left - 12, spaceRight = w - left - tp.width - 12;
      final onLeft = spaceLeft >= spaceRight;
      final room = onLeft ? spaceLeft : spaceRight;
      // Long numbers (day 100+) leave no room beside them: move the text below the number instead of hiding it.
      if (aside != null && room < 90) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: tp.height, child: Stack(children: [Positioned(left: left, top: 0, child: Text.rich(number))])),
            Text(aside!.replaceAll('\n', ' '), textAlign: TextAlign.end, style: AppText.label),
          ],
        );
      }
      return SizedBox(
        height: tp.height,
        child: Stack(
          children: [
            Positioned(left: left, top: 0, child: Text.rich(number)),
            if (aside != null && room >= 90)
              Positioned(
                left: onLeft ? 0 : null,
                right: onLeft ? null : 0,
                width: room,
                bottom: 6,
                child: Text(
                  aside!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: onLeft ? TextAlign.start : TextAlign.end,
                  style: AppText.label,
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _SmallChip extends StatelessWidget {
  const _SmallChip(this.text, {this.onTap});

  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0x1FFFFFFF),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: AppColors.glassBorder),
    ),
    child: Text(text, style: AppText.caption.copyWith(color: AppColors.text)),
    ),
  );
}

/// Urgent task alert pill: collapsed shows title only, expands on tap, collapses when clicking outside.
class TaskAlertPill extends StatefulWidget {
  const TaskAlertPill({super.key, required this.title, required this.body, required this.onOpen});

  final String title;
  final String body;
  final VoidCallback onOpen;

  @override
  State<TaskAlertPill> createState() => _TaskAlertPillState();
}

class _TaskAlertPillState extends State<TaskAlertPill> {
  bool _open = false;

  void _close() {
    if (_open && mounted) setState(() => _open = false);
  }

  @override
  Widget build(BuildContext context) {
    return TapRegion(
      onTapOutside: (_) => _close(),
      child: FrostedGlass(
        radius: _open ? AppRadius.card : 99,
        child: Material(
          shape: _open
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  side: const BorderSide(color: AppColors.glassBorder),
                )
              : const StadiumBorder(side: BorderSide(color: AppColors.glassBorder)),
          clipBehavior: Clip.antiAlias,
          color: Colors.transparent,
          child: Ink(
            decoration: const BoxDecoration(gradient: LinearGradient(colors: AppColors.alertAct)),
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(color: AppColors.act, shape: BoxShape.circle),
                          child: const Icon(Icons.warning_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            widget.title,
                            style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                            maxLines: _open ? null : 1,
                            overflow: _open ? null : TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const LevelChip(RiskLevel.khan),
                        const SizedBox(width: 4),
                        ExpandHint(_open),
                      ],
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: _open
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8, left: 46),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(widget.body, style: AppText.label.copyWith(color: AppColors.text.withValues(alpha: 0.9))),
                                  const SizedBox(height: 8),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: widget.onOpen,
                                      icon: const Icon(Icons.arrow_forward_rounded, size: 16, color: AppColors.lime),
                                      label: const Text('Xem việc', style: TextStyle(color: AppColors.lime, fontWeight: FontWeight.w600)),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Weather and 10-day rain section: collapsed shows compact weather & rain logos;
/// expands on tap to show full 3-day forecast and quick stats; collapses when clicking outside.
class WeatherSection extends ConsumerStatefulWidget {
  const WeatherSection({super.key, required this.data, required this.day});

  final DailyIndices data;
  final DateTime day;

  @override
  ConsumerState<WeatherSection> createState() => _WeatherSectionState();
}

class _WeatherSectionState extends ConsumerState<WeatherSection> {
  bool _open = false;

  void _close() {
    if (_open && mounted) setState(() => _open = false);
  }

  void _toggle() {
    setState(() => _open = !_open);
  }

  IconData _weatherIcon(num? rain) => rain == null
      ? Icons.cloud_queue_rounded
      : rain >= 20
      ? Icons.thunderstorm_rounded
      : rain >= 3
      ? Icons.water_drop_rounded
      : rain > 0
      ? Icons.cloud_rounded
      : Icons.wb_sunny_rounded;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final data = widget.data;
    final day = widget.day;
    final forecast = data.forecast;
    final days = [...?forecast?.days.where((d) => !d.date.isBefore(DateTime(day.year, day.month, day.day))).take(3)];
    final todayForecast = days.isNotEmpty ? days.first : null;

    String statValue(String key, String Function(String) unit) {
      final v = data[key]?.number;
      return v == null ? l.noNumber : unit(vnNum(v));
    }

    String? statNormal(String key, String Function(String) unit) {
      final v = data[key]?.normal;
      return v == null ? null : l.normalValue(unit(vnNum(v)));
    }

    Confidence? conf(String key) => data[key]?.number == null ? null : data[key]!.confidence;
    String? src(String key) => sourceLabel(l, data[key]?.sources ?? const []);

    final rain10d = data['rain_10d']?.number;

    return TapRegion(
      onTapOutside: (_) => _close(),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _toggle,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: AppColors.lime.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(_weatherIcon(todayForecast?.rainMm), color: AppColors.lime, size: 20),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        l.weatherNextDays,
                        style: AppText.body.copyWith(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (rain10d != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF38BDF8).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.water_drop_rounded, color: Color(0xFF38BDF8), size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '${vnNum(rain10d)} mm',
                              style: AppText.caption.copyWith(color: const Color(0xFF38BDF8), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    if (todayForecast?.tMax != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBBF24).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.wb_sunny_rounded, color: Color(0xFFFBBF24), size: 14),
                            const SizedBox(width: 4),
                            Text(
                              '${vnNum(todayForecast!.tMax!, decimals: 0)}°C',
                              style: AppText.caption.copyWith(color: const Color(0xFFFBBF24), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                    ],
                    ExpandHint(_open),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _open
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        if (forecast?.issued != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: _SmallChip(
                              l.forecastIssued(dm(forecast!.issued!)),
                              onTap: forecast.simulated || forecast.source != null
                                  ? () => ScaffoldMessenger.of(context)
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(SnackBar(content: Text(forecast.simulated ? l.forecastSimulated : l.forecastSource(forecast.source!))))
                                  : null,
                            ),
                          ),
                        if (days.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Text(l.noForecast, style: AppText.label),
                          )
                        else ...[
                          const SizedBox(height: 8),
                          IntrinsicHeight(
                            child: Row(
                              children: [
                                for (final (i, d) in days.indexed) ...[
                                  if (i > 0) const VerticalDivider(width: 1, color: AppColors.divider),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        Text(d.date == day ? l.today : dm(d.date), style: AppText.caption),
                                        const SizedBox(height: 6),
                                        Icon(_weatherIcon(d.rainMm), color: AppColors.text, size: 28),
                                        const SizedBox(height: 6),
                                        if (d.rainMm != null)
                                          Text(l.rainMm(vnNum(d.rainMm!)), style: AppText.title.copyWith(fontWeight: FontWeight.w600)),
                                        if (d.rhMax != null) Text(l.humidityMax(vnNum(d.rhMax!, decimals: 0)), style: AppText.caption),
                                        if (d.tMin != null || d.tMax != null)
                                          Text(
                                            d.tMax == null
                                                ? l.nightLow(vnNum(d.tMin!, decimals: 0))
                                                : l.tempRange(vnNum(d.tMin ?? d.tMax!, decimals: 0), vnNum(d.tMax!, decimals: 0)),
                                            style: AppText.caption,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        const Divider(height: 1, color: AppColors.divider),
                        const SizedBox(height: 10),
                        StatRow(
                          onTap: () => ref.read(shellTabProvider.notifier).go(ShellTab.status),
                          columns: [
                            StatColumn(
                              icon: Icons.water_drop_rounded,
                              label: l.rain10d,
                              value: statValue('rain_10d', l.mm),
                              sub: statNormal('rain_10d', l.mm),
                              confidence: conf('rain_10d'),
                              source: src('rain_10d'),
                            ),
                            StatColumn(
                              icon: Icons.opacity_rounded,
                              label: l.waterDeficit7d,
                              value: statValue('water_deficit_7d', l.mm),
                              confidence: conf('water_deficit_7d'),
                              source: src('water_deficit_7d'),
                            ),
                            StatColumn(
                              icon: Icons.wb_sunny_rounded,
                              label: l.hotDays35,
                              value: statValue('heat_days_35c', l.daysN),
                              sub: statNormal('heat_days_35c', l.daysN),
                              confidence: conf('heat_days_35c'),
                              source: src('heat_days_35c'),
                            ),
                          ],
                        ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

class _DecisionPill extends StatelessWidget {
  const _DecisionPill({required this.milestone, required this.day});

  final DecisionMilestone milestone;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: AppColors.lime,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => openPlan(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 10, 20, 10),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(color: AppColors.onLime, shape: BoxShape.circle),
                child: const Icon(Icons.call_split_rounded, color: AppColors.lime),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.notifDecisionTitle,
                      style: AppText.body.copyWith(color: AppColors.onLime, fontWeight: FontWeight.w600, height: 1.25),
                    ),
                    Text(
                      l.notifDecisionBody(daysBetween(day, milestone.harvestOn)),
                      style: AppText.label.copyWith(color: AppColors.onLime),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.onLime),
            ],
          ),
        ),
      ),
    );
  }
}

/// Task card in Today: collapsed shows title only; expands on tap to show full reason,
/// indices used, confidence and option buttons; collapses when clicking outside.
class TaskCard extends ConsumerStatefulWidget {
  const TaskCard({super.key, required this.task, required this.chosen});

  final TaskSuggestion task;
  final String? chosen;

  @override
  ConsumerState<TaskCard> createState() => _TaskCardState();
}

class _TaskCardState extends ConsumerState<TaskCard> {
  bool _open = false;

  void _close() {
    if (_open && mounted) setState(() => _open = false);
  }

  void _toggle() {
    setState(() => _open = !_open);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final catalog = ref.watch(catalogProvider).value;
    final task = widget.task;
    final chosen = widget.chosen;
    final indices = {for (final c in task.template.when) c.index};

    return TapRegion(
      onTapOutside: (_) => _close(),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _toggle,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    TaskIcon(task.template.icon),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        task.template.localizedTitle,
                        style: AppText.title.copyWith(fontSize: 16),
                        maxLines: _open ? null : 1,
                        overflow: _open ? null : TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    LevelChip(task.template.level),
                    const SizedBox(width: 4),
                    ExpandHint(_open),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _open
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 10),
                        TermText(task.reason, style: AppText.label.copyWith(color: AppColors.text)),
                        if (catalog != null && indices.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [for (final i in indices) IndexTag(catalog.indicatorName(i))],
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          l.confidenceLine(confidenceWord(l, task.confidence.level), task.confidence.reason),
                          style: AppText.caption,
                        ),
                        if (task.template.options.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(l.chooseBeforeStart, style: AppText.caption),
                          const SizedBox(height: 8),
                          for (final o in task.template.options) ...[
                            OptionButton(
                              label: o.localizedLabel,
                              selected: chosen == o.id,
                              trailing: chosen == o.id ? l.chosen : null,
                              onTap: () => ref.read(choicesProvider.notifier).choose(task.template.id, o.id),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Đang theo dõi" (watching) card (watch-level diseases, no notification). Collapsed: disease names. Expanded: one line per
/// disease, days of favorable weather and how to recognize it; tapping a line opens the disease card.
class _WatchedDiseases extends StatelessWidget {
  const _WatchedDiseases({required this.watched, required this.catalog});

  final List<DiseaseRisk> watched;
  final KnowledgeCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return TapToExpand(
      builder: (context, open) => GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.pad, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const LevelChip(RiskLevel.theoDoi),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    l.diseaseWatching(watched.map((d) => catalog.diseaseName(d.disease).toLowerCase()).join(', ')),
                    style: AppText.label.copyWith(color: AppColors.text),
                  ),
                ),
                ExpandHint(open),
              ],
            ),
            if (open)
              for (final d in watched)
                InkWell(
                  onTap: () => openDisease(context, d),
                  borderRadius: BorderRadius.circular(AppRadius.tile),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(catalog.diseaseName(d.disease), style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
                              Text(diseaseReasonLine(l, d), style: AppText.label),
                              if (catalog.diseases[d.disease]?.look case final look?) Text(look, style: AppText.caption),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
