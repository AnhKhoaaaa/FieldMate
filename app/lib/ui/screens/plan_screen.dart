import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/plan_composer.dart';
import '../../ai/plan_options.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/decision_store.dart';
import '../../data/models.dart';
import '../../domain/decision.dart';
import '../../knowledge/catalog.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/responsive.dart';
import '../widgets/term_text.dart';
import 'screen_frame.dart';

String _planTitle(PlanOption o, AppLocalizations l, KnowledgeCatalog? catalog) {
  if (l.localeName == 'en') {
    return switch (o.key) {
      'A' => 'Rice as usual',
      'B' => 'Rest the field, straw mulch',
      'C' => 'Mung bean, then back to rice',
      _ => catalog?.cropName(o.crop) ?? o.title,
    };
  }
  return o.title;
}

/// 3-plans screen at the decision milestone (§4, design doc §8.7). While the AI drafts, show the waiting screen
/// (design doc §8.9). If the AI fails or is wrong 3 times, the composer falls back to prewritten templates (§4.4).
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // The plans are computed by code in a few milliseconds; loading only covers reading the day's data. Moving a slider
    // recomputes them: keep showing the current plans meanwhile instead of flashing the loading cards.
    return ref
        .watch(planProvider)
        .when(
          skipLoadingOnReload: true,
          loading: () => ScreenFrame(title: l.planTitle, children: const [ShimmerCard(height: 220), ShimmerCard(height: 320)]),
          error: (e, _) => ScreenFrame(
            title: l.planTitle,
            children: [EmptyCard(l.planFailed, icon: Icons.error_outline_rounded)],
          ),
          data: (r) => r?.plan == null
              ? ScreenFrame(
                  title: l.planTitle,
                  children: [EmptyCard(l.planNotReady, icon: Icons.event_busy_rounded)],
                )
              : _PlanView(result: r!),
        );
  }
}

/// Which plan in [plan] the farmer picked. Matched by crop and sowing date, not by letter A/B/C:
/// after the app restarts the AI redrafts, and the order of the 3 plans may differ from when it was picked.
String? chosenKeyIn(PlanOptions plan, DecisionRecord? record) {
  if (record == null) return null;
  final sameCrop = plan.options.where((o) => o.crop == record.crop).toList();
  final exact = sameCrop.where((o) => o.calendar?.sow == record.sow).firstOrNull;
  return (exact ?? (sameCrop.length == 1 ? sameCrop.first : null))?.key;
}

class _PlanView extends ConsumerStatefulWidget {
  const _PlanView({required this.result});

  final ComposeResult result;

  @override
  ConsumerState<_PlanView> createState() => _PlanViewState();
}

class _PlanViewState extends ConsumerState<_PlanView> {
  String? _viewing;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final plan = widget.result.plan!;
    final catalog = ref.watch(catalogProvider).value;
    final day = ref.watch(todayResultProvider).value;
    final decided = chosenKeyIn(plan, day?.decisionMade);
    final key = _viewing ?? decided ?? 'A';
    final option = plan.options.where((o) => o.key == key).firstOrNull ?? plan.options.first;
    final data = day?.indices;
    // Before the milestone opens the plans are a preview: same engine, data up to today, but the choice waits.
    final milestone =
        day?.decision ?? (data == null || catalog == null ? null : milestoneFor(data.season, leadDays: catalog.decisionLeadDays));
    final harvestOn = milestone?.harvestOn;
    final canChoose = day?.decision != null;
    final wide = MediaQuery.sizeOf(context).width >= AppWidth.planColumns;
    return ScreenFrame(
      title: [l.planTitle, if (plan.nextSeasonName != null) plan.nextSeasonName!].join(' · '),
      maxWidth: wide ? AppWidth.plans : AppWidth.content,
      children: [
        if (plan.isSimulationPreview)
          DotChip(
            color: AppColors.info,
            label: milestone == null ? l.planPreviewChipNoDate : l.planPreviewChip(dm(milestone.opensOn)),
          )
        else
          DotChip(color: AppColors.lime, label: l.planOfficialChip),
        if (plan.priority case final priority?)
          if (wide)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: 360, child: _PriorityPanel(priority: priority)),
                  const SizedBox(width: AppSpace.gap),
                  Expanded(child: _ScoreTable(plan: plan, catalog: catalog)),
                ],
              ),
            )
          else ...[
            _PriorityPanel(priority: priority),
            _ScoreTable(plan: plan, catalog: catalog),
          ]
        else
          _ScoreTable(plan: plan, catalog: catalog),
        if (plan.ranking.isNotEmpty) _RankingCard(plan: plan, catalog: catalog),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, o) in plan.options.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpace.gap),
                Expanded(child: _detail(l, o, catalog, decided, harvestOn, canChoose, milestone?.opensOn, data)),
              ],
            ],
          )
        else ...[
          Row(
            children: [
              for (final (i, o) in plan.options.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _OptionTab(
                    option: o,
                    cropName: _planTitle(o, l, catalog),
                    selected: o.key == option.key,
                    chosen: o.key == decided,
                    onTap: () => setState(() => _viewing = o.key),
                  ),
                ),
              ],
            ],
          ),
          _detail(l, option, catalog, decided, harvestOn, canChoose, milestone?.opensOn, data),
        ],
        // Tapping the "Code đã kiểm" card expands how it was checked and the 6 rules.
        const _RulesCard(),
        FootNote(l.rollingPlanNote),
      ],
    );
  }

  /// Detail card of one plan. Phones show one card with tabs above; wide screens show all 3 side by side.
  Widget _detail(
    AppLocalizations l,
    PlanOption option,
    KnowledgeCatalog? catalog,
    String? decided,
    DateTime? harvestOn,
    bool canChoose,
    DateTime? opensOn,
    DailyIndices? data,
  ) => GlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.optionTitle(option.key, _planTitle(option, l, catalog)), style: AppText.title.copyWith(fontSize: 22)),
        if (option.calendar != null && harvestOn != null) ...[
          const SizedBox(height: 14),
          _CalendarBar(
            harvestOn: harvestOn,
            calendar: option.calendar!,
            restsLand: catalog?.crops[option.crop]?.isFallow ?? false,
          ),
        ],
        FieldLabel(l.whyThis),
        for (final e in option.evidence)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TermText(e.text),
                const SizedBox(height: 4),
                IndexTag(
                  [
                    catalog?.indicatorName(e.index) ?? e.index,
                    if (sourceLabel(l, data?[e.index]?.sources ?? const []) case final src?) src,
                  ].join(' · '),
                ),
              ],
            ),
          ),
        if (option.benefits.isNotEmpty) ...[FieldLabel(l.gains), _TermBullets(option.benefits)],
        if (option.soilBenefit.isNotEmpty) ...[
          FieldLabel(l.soilGain),
          TermText(option.soilBenefit),
          const SizedBox(height: 4),
          IndexTag(l.tabSoil),
        ],
        if (option.risks.isNotEmpty) ...[FieldLabel(l.risks), _TermBullets(option.risks)],
        if (option.prep.isNotEmpty) ...[FieldLabel(l.prep), _TermBullets(option.prep)],
        if (option.infoGaps.isNotEmpty) ...[FieldLabel(l.infoGaps), _TermBullets(option.infoGaps)],
        if (option.calendar != null) ...[
          FieldLabel(l.fallowTitle),
          Text(
            harvestOn == null
                ? l.fallowDaysOnly(option.calendar!.fallowDays)
                : l.fallowDays(option.calendar!.fallowDays, dm(harvestOn), dm(option.calendar!.sow)),
            style: AppText.body,
          ),
        ],
        FieldLabel(l.howSure),
        Text(
          l.confidenceLine(confidenceWord(l, option.confidence.level), option.confidence.reason),
          style: AppText.body,
        ),
        const SizedBox(height: 18),
        if (option.key == decided)
          DotChip(color: AppColors.lime, label: l.optionChosen)
        else if (!canChoose)
          DotChip(
            color: AppColors.info,
            label: opensOn == null ? l.planPreviewChipNoDate : l.choosePreviewLocked(dm(opensOn)),
          )
        else
          LimeButton(
            expand: true,
            icon: Icons.check_rounded,
            label: l.chooseOption(option.key),
            onTap: harvestOn == null ? null : () => _choose(option, harvestOn),
          ),
      ],
    ),
  );

  Future<void> _choose(PlanOption option, DateTime harvestOn) async {
    final record = option.toDecisionRecord(
      harvestOn: harvestOn,
      chosenOn: ref.read(clockProvider).today(),
      source: widget.result.source.name,
    );
    if (record == null) return;
    await saveDecision(ref, record);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    final catalog = ref.read(catalogProvider).value;
    final rests = catalog?.crops[option.crop]?.isFallow ?? false;
    final msg = rests && option.calendar != null
        ? (l.localeName == 'en'
            ? 'Plan ${option.key} saved. Your field rests until ${dm(option.calendar!.harvest)}.'
            : 'Đã lưu cách ${option.key}. Ruộng nghỉ tới ${dm(option.calendar!.harvest)}.')
        : l.optionSaved(option.key);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _OptionTab extends StatelessWidget {
  const _OptionTab({
    required this.option,
    required this.cropName,
    required this.selected,
    required this.chosen,
    required this.onTap,
  });

  final PlanOption option;
  final String cropName;
  final bool selected;
  final bool chosen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GlassCard(
      onTap: onTap,
      radius: AppRadius.tile,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      color: selected ? AppColors.glassTile : AppColors.glass,
      borderColor: selected ? AppColors.lime : AppColors.glassBorder,
      child: Column(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: selected ? AppColors.lime : const Color(0x33FFFFFF),
            child: Text(
              option.key,
              style: AppText.title.copyWith(
                color: selected ? AppColors.onLime : AppColors.text,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            cropName,
            style: AppText.label.copyWith(color: AppColors.text, fontWeight: FontWeight.w500),
            textAlign: TextAlign.center,
            maxLines: 2,
          ),
          if (option.isCurrentPractice) Text(l.currentPractice, style: AppText.caption, textAlign: TextAlign.center),
          if (chosen)
            Text(
              l.chosen,
              style: AppText.caption.copyWith(color: AppColors.lime),
              textAlign: TextAlign.center,
            ),
        ],
      ),
    );
  }
}

class _TermBullets extends StatelessWidget {
  const _TermBullets(this.items);

  final List<String> items;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final s in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 9, right: 10),
                child: CircleAvatar(radius: 3, backgroundColor: AppColors.lime),
              ),
              Expanded(child: TermText(s)),
            ],
          ),
        ),
    ],
  );
}

/// Small calendar bar [added from the reference]: harvest this season → fallow → sow → harvest next season.
class _CalendarBar extends StatelessWidget {
  const _CalendarBar({required this.harvestOn, required this.calendar, this.restsLand = false});

  final DateTime harvestOn;
  final PlanCalendar calendar;

  /// The plan rests the land: the bar reads "nghỉ … làm lại …" instead of "gieo … gặt …".
  final bool restsLand;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final fallow = daysBetween(harvestOn, calendar.sow).clamp(0, 400);
    final grow = daysBetween(calendar.sow, calendar.harvest).clamp(1, 400);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 14,
          child: Row(
            children: [
              if (fallow > 0)
                Expanded(
                  flex: fallow,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.horizontal(left: Radius.circular(7)),
                      border: Border.all(color: AppColors.textMuted),
                    ),
                  ),
                ),
              Expanded(
                flex: grow,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.ok, AppColors.lime]),
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(fallow > 0 ? 0 : 7),
                      right: const Radius.circular(7),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(child: Text(l.harvestShort(dm(harvestOn)), style: AppText.caption)),
            Expanded(
              child: Text(
                (restsLand ? l.restFromShort : l.sowShort)(dm(calendar.sow)),
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Text(
                (restsLand ? l.restToShort : l.harvestShort)(dm(calendar.harvest)),
                style: AppText.caption,
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Code đã kiểm 6/6 luật · Đạt": tap to see the 6 rules (§4.4).
class _RulesCard extends StatefulWidget {
  const _RulesCard();

  @override
  State<_RulesCard> createState() => _RulesCardState();
}

class _RulesCardState extends State<_RulesCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return GlassCard(
      onTap: () => setState(() => _open = !_open),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.rulesChecked, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
              ),
              DotChip(color: AppColors.ok, label: l.rulesPassed),
            ],
          ),
          const SizedBox(height: 6),
          Text(_open ? l.rulesExplain : l.rulesTapToSee, style: AppText.label),
          if (_open) ...[
            const SizedBox(height: 8),
            for (final r in [l.rule1, l.rule2, l.rule3, l.rule4, l.rule5, l.rule6])
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.check_rounded, size: 18, color: AppColors.lime),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(r, style: AppText.label.copyWith(color: AppColors.text)),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// AI drafting wait screen (design doc §8.9), modeled on the reference's leaf analysis screen.

/// Comparison of the 3 plans: the score for the farmer's priority as a big number with a bar, then one short bar per
/// criterion that has data, the best cell of each row in lime. Criteria with no number for any plan collapse into one
/// "waiting for numbers" line instead of rows of "Chưa có số". The note says the score is computed, not measured.
class _ScoreTable extends StatelessWidget {
  const _ScoreTable({required this.plan, required this.catalog});

  final PlanOptions plan;
  final KnowledgeCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = plan.options;
    final names = {
      ScoreAxisId.water: l.scoreWater,
      ScoreAxisId.salinity: l.scoreSalt,
      ScoreAxisId.soil: l.scoreSoil,
      ScoreAxisId.profit: l.scoreProfit,
    };
    double? axisScore(PlanOption o, ScoreAxisId id) => o.score?.axis(id)?.score;
    final shown = [for (final id in ScoreAxisId.values) if (options.any((o) => axisScore(o, id) != null)) id];
    final waiting = [for (final id in ScoreAxisId.values) if (!shown.contains(id)) names[id]!];

    double? best(Iterable<double?> xs) {
      final known = xs.whereType<double>();
      return known.isEmpty ? null : known.reduce((a, b) => a > b ? a : b);
    }

    final bestTotal = best(options.map((o) => o.score?.total));
    // The engine already ranks B first among the alternatives; mark it when it has the top score (ties stay unmarked
    // on C so the eye goes to one plan).
    final recommended = options.where((o) => !o.isCurrentPractice && o.score?.total != null && o.score!.total == bestTotal).firstOrNull;
    // Number under a bar: the sourced value with its unit when there is one (water m³/ha, salinity ‰…), else the score.
    String detail(PlanOption o, ScoreAxisId id) {
      final a = o.score?.axis(id);
      if (a?.score == null) return '—';
      final v = a!.value;
      return v == null ? '${a.score!.round()}/100' : '${vnNum(v)} ${a.unit ?? ''}'.trim();
    }

    Widget header(PlanOption o) {
      final top = o == recommended;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: top ? AppColors.lime : const Color(0x33FFFFFF),
                child: Text(
                  o.key,
                  style: AppText.caption.copyWith(color: top ? AppColors.onLime : AppColors.text, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            _planTitle(o, l, catalog),
            style: AppText.body.copyWith(fontWeight: FontWeight.w600),
            maxLines: 2,
          ),
          // Third line: "cách đang làm" under A, "★ Hợp nhất" under the recommended plan.
          Text(
            top ? '★ ${l.scoreBest}' : (o.isCurrentPractice ? l.currentPractice : ''),
            style: AppText.caption.copyWith(color: top ? AppColors.lime : null),
          ),
        ],
      );
    }

    Widget totalCell(PlanOption o) {
      final t = o.score?.total;
      final isBest = t != null && t == bestTotal;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: t == null ? '—' : '${t.round()}',
                  style: AppText.title.copyWith(fontSize: 26, color: isBest ? AppColors.lime : AppColors.text),
                ),
                if (t != null) TextSpan(text: ' /100', style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(height: 4),
          _Bar(t, highlight: isBest),
        ],
      );
    }

    Widget axisCell(PlanOption o, ScoreAxisId id, double? rowBest) {
      final sc = axisScore(o, id);
      final isBest = sc != null && sc == rowBest;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Bar(sc, highlight: isBest, thin: true),
          const SizedBox(height: 4),
          Text(detail(o, id), style: AppText.caption.copyWith(color: isBest ? AppColors.lime : AppColors.textSecondary)),
        ],
      );
    }

    Widget row(String label, List<Widget> cells, {bool first = false}) => Padding(
      padding: EdgeInsets.only(top: first ? 0 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, c) in cells.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: c),
              ],
            ],
          ),
        ],
      ),
    );

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.scoreTitle, style: AppText.title.copyWith(fontSize: 18)),
          if (plan.priority case final p?)
            Text(p.auto ? l.weightsAutoOn : l.weightsManual, style: AppText.caption.copyWith(color: AppColors.lime)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, o) in options.indexed) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: header(o)),
              ],
            ],
          ),
          const Divider(color: AppColors.glassBorder, height: 20),
          row(l.scoreTotal, [for (final o in options) totalCell(o)], first: true),
          for (final id in shown)
            row(names[id]!, [
              for (final o in options) axisCell(o, id, best(options.map((x) => axisScore(x, id)))),
            ]),
          if (waiting.isNotEmpty) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.hourglass_empty_rounded, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l.scoreWaiting(waiting.join(', ')),
                    style: AppText.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Text(l.scoreNote, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }
}

/// Names of the 4 criteria, shared by the sliders, the table and the ranking.
Map<ScoreAxisId, String> _axisNames(AppLocalizations l) => {
      ScoreAxisId.salinity: l.scoreSalt,
      ScoreAxisId.water: l.scoreWater,
      ScoreAxisId.soil: l.scoreSoil,
      ScoreAxisId.profit: l.scoreProfit,
    };

/// The 4 priority sliders, 0–10 each, highest first. Dragging one saves the farmer's levels (the app stops adjusting
/// them); "Tự chỉnh theo ruộng" hands them back to the app, which sets them from the day's indices and says why.
/// The plans are ranked again at once (domain/rotation_engine.dart).
class _PriorityPanel extends ConsumerStatefulWidget {
  const _PriorityPanel({required this.priority});

  final PriorityWeights priority;

  @override
  ConsumerState<_PriorityPanel> createState() => _PriorityPanelState();
}

class _PriorityPanelState extends ConsumerState<_PriorityPanel> {
  /// Levels while a thumb is being dragged, before they are saved.
  Map<ScoreAxisId, int>? _dragging;

  Future<void> _save({Map<ScoreAxisId, int>? levels}) async {
    final profile = ref.read(fieldProfileProvider).value;
    if (profile == null) return;
    await ref
        .read(fieldProfileProvider.notifier)
        .save(profile.copyWith(weights: levels?.map((a, v) => MapEntry(a.name, v)), autoWeights: levels == null));
  }

  @override
  void didUpdateWidget(_PriorityPanel old) {
    super.didUpdateWidget(old);
    // The dragged levels stay on screen until the plans ranked with them arrive, so the thumb does not jump back.
    if (_dragging != null && widget.priority != old.priority) _dragging = null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = widget.priority;
    final names = _axisNames(l);
    final levels = _dragging ?? p.levels;
    // Highest slider first, by the saved levels so a row does not jump while its thumb is held.
    final order = [...names.keys]..sort((a, b) => p.level(b).compareTo(p.level(a)));

    Widget slider(ScoreAxisId id) {
      final level = levels[id] ?? 0;
      final rank = p.rankOf(id);
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: rank == 1 ? AppColors.lime : const Color(0x26FFFFFF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    l.weightsRank(rank.toString()),
                    style: AppText.caption.copyWith(
                      color: rank == 1 ? AppColors.onLime : AppColors.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(names[id]!, style: AppText.label)),
                Text(
                  l.weightsLevel(level.toString(), p.maxLevel.toString()),
                  style: AppText.caption.copyWith(color: AppColors.lime),
                ),
              ],
            ),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.lime,
                inactiveTrackColor: const Color(0x33FFFFFF),
                thumbColor: AppColors.lime,
                overlayColor: const Color(0x33D4F26E),
                activeTickMarkColor: AppColors.onLime,
                inactiveTickMarkColor: AppColors.textSecondary,
                trackHeight: 4,
              ),
              child: Slider(
                value: level.toDouble(),
                max: p.maxLevel.toDouble(),
                divisions: p.maxLevel,
                label: '$level',
                semanticFormatterCallback: (v) => '${names[id]} ${v.round()}/${p.maxLevel}',
                onChanged: (v) => setState(() => _dragging = {...levels, id: v.round()}),
                onChangeEnd: (v) => _save(levels: {...levels, id: v.round()}),
              ),
            ),
          ],
        ),
      );
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.weightsTitle, style: AppText.title.copyWith(fontSize: 18)),
          const SizedBox(height: 2),
          Text(l.weightsHint, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
          for (final id in order) slider(id),
          const SizedBox(height: 12),
          if (p.auto) ...[
            DotChip(color: AppColors.lime, label: l.weightsAutoOn),
            const SizedBox(height: 8),
            for (final r in p.reasons.isEmpty ? [l.weightsAutoNothing] : p.reasons)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.lime),
                    ),
                    const SizedBox(width: 6),
                    Expanded(child: Text(r, style: AppText.caption)),
                  ],
                ),
              ),
          ] else
            GlassBarButton(icon: Icons.auto_awesome_rounded, label: l.weightsAutoButton, onTap: () => _save()),
        ],
      ),
    );
  }
}

/// Every strategy of the rotation table, best first for the current sliders: the 3 plans marked A/B/C, the others
/// with their score, the ones that must wait for their planting window, and the locked ones with the reason.
class _RankingCard extends StatelessWidget {
  const _RankingCard({required this.plan, required this.catalog});

  final PlanOptions plan;
  final KnowledgeCatalog? catalog;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final names = _axisNames(l);
    var place = 0;
    Widget row(RankedStrategy r) {
      final open = r.placed;
      if (open) place++;
      final notes = [
        if (r.locked) l.rankingLocked(r.lockReasons.join(' ')),
        if (r.waitUntil case final d?) l.rankingWait(dm(d)),
        if (!r.locked && r.missingAxes.isNotEmpty) l.rankingMissing(r.missingAxes.map((a) => names[a]!).join(', ')),
        if (r.sameNumbersAsCurrent) l.rankingSameAsCurrent,
      ];
      final inPlan = r.planKey != null;
      return Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 26,
              child: Text(
                open ? '$place' : '–',
                style: AppText.label.copyWith(color: inPlan ? AppColors.lime : AppColors.textSecondary),
              ),
            ),
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsets.only(top: 5, right: 8),
              decoration: BoxDecoration(color: AppColors.crop(r.crop), shape: BoxShape.circle),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    style: AppText.body.copyWith(
                      fontWeight: inPlan ? FontWeight.w600 : null,
                      color: open ? AppColors.text : AppColors.textMuted,
                    ),
                  ),
                  for (final n in notes) Text(n, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // A total over fewer axes is not comparable with the others: shown as a dash with "Thiếu số".
                Text(
                  r.total == null || r.missingAxes.isNotEmpty ? '—' : '${r.total!.round()}',
                  style: AppText.label.copyWith(color: inPlan ? AppColors.lime : AppColors.text),
                ),
                if (r.planKey case final k?) Text(l.rankingPlan(k), style: AppText.caption.copyWith(color: AppColors.lime)),
              ],
            ),
          ],
        ),
      );
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.rankingTitle, style: AppText.title.copyWith(fontSize: 18)),
          const SizedBox(height: 2),
          Text(l.rankingHint, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
          // Strategies that can be sown this season, by score; then the ones that miss their window or are locked.
          for (final r in plan.ranking.where((r) => r.placed)) row(r),
          for (final r in plan.ranking.where((r) => !r.placed)) row(r),
        ],
      ),
    );
  }
}

/// Short rounded bar for a 0–100 score; dashed-looking empty track when there is no score.
class _Bar extends StatelessWidget {
  const _Bar(this.score, {this.highlight = false, this.thin = false});

  final double? score;
  final bool highlight;
  final bool thin;

  @override
  Widget build(BuildContext context) {
    final h = thin ? 6.0 : 8.0;
    return Container(
      height: h,
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: score == null ? const Color(0x14FFFFFF) : const Color(0x26FFFFFF),
        borderRadius: BorderRadius.circular(h),
      ),
      child: score == null
          ? null
          : FractionallySizedBox(
              widthFactor: (score! / 100).clamp(0.02, 1.0),
              child: Container(
                height: h,
                decoration: BoxDecoration(
                  color: highlight ? AppColors.lime : const Color(0xB3FFFFFF),
                  borderRadius: BorderRadius.circular(h),
                ),
              ),
            ),
    );
  }
}

