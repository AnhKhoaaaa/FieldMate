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

/// Plan title in the app language: the knowledge base's English title when English is on.
String _title(AppLocalizations l, String vi, String? en) => l.localeName == 'en' && en != null ? en : vi;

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
    // The plan to point at: the best-scored alternative to the current practice (ties: none, so the eye goes to one).
    final best = plan.options.map((o) => o.score?.total).whereType<double>().fold<double?>(null, (a, b) => a == null || b > a ? b : a);
    final recommended = plan.options.where((o) => !o.isCurrentPractice && best != null && o.score?.total == best).firstOrNull?.key;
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
        if (plan.priority case final priority?) _PriorityPanel(priority: priority, plan: plan, catalog: catalog),
        _ScoreCards(
          detail: _detail(l, option, catalog, recommended, harvestOn, data),
          plan: plan,
          catalog: catalog,
          selected: option.key,
          decided: decided,
          recommended: recommended,
          onTap: (k) => setState(() => _viewing = k),
          action: (o) => o.key == decided
              ? _CardNote(color: AppColors.lime, label: l.optionChosen)
              : !canChoose
                  ? _CardNote(
                      color: AppColors.info,
                      label: milestone == null ? l.planPreviewChipNoDate : l.choosePreviewLocked(dm(milestone.opensOn)),
                    )
                  : LimeButton(
                      expand: true,
                      icon: Icons.check_rounded,
                      label: l.chooseOption(o.key),
                      onTap: harvestOn == null ? null : () => _choose(o, harvestOn),
                    ),
        ),
        // Tapping the "Code đã kiểm" card expands how it was checked and the 6 rules.
        const _RulesCard(),
        FootNote(l.rollingPlanNote),
      ],
    );
  }

  /// Full detail of the plan picked in the score cards (its 4 numbers stay in the card): the calendar line, why, then
  /// gains, risks and preparation.
  Widget _detail(
    AppLocalizations l,
    PlanOption option,
    KnowledgeCatalog? catalog,
    String? recommended,
    DateTime? harvestOn,
    DailyIndices? data,
  ) => GlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _KeyAvatar(option, radius: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(_title(l, option.title, option.titleEn), style: AppText.title.copyWith(fontSize: 22)),
            ),
          ],
        ),
        if (option.calendar != null && harvestOn != null) ...[
          const SizedBox(height: 16),
          _Timeline(
            harvestOn: harvestOn,
            calendar: option.calendar!,
            restsLand: catalog?.crops[option.crop]?.isFallow ?? false,
          ),
        ],
        if (option.evidence.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            l.planWhy.toUpperCase(),
            style: AppText.title.copyWith(fontSize: 26, color: AppColors.lime, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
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
        ],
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
        ? l.optionSavedRest(option.key, dm(option.calendar!.harvest))
        : l.optionSaved(option.key);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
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
  const _PriorityPanel({required this.priority, required this.plan, required this.catalog});

  final PriorityWeights priority;

  /// For the full ranking, opened from the panel: it is what the sliders change.
  final PlanOptions plan;
  final KnowledgeCatalog? catalog;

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
          Row(
            children: [
              Expanded(child: Text(l.weightsTitle, style: AppText.title.copyWith(fontSize: 22))),
              const SizedBox(width: 12),
              // Right corner of the header; wraps its label on a narrow phone.
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: _AutoButton(on: p.auto, onTap: p.auto ? null : () => _save()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(l.weightsHint, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
          for (final id in order) slider(id),
          if (p.auto) ...[
            const SizedBox(height: 12),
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
          ],
          if (widget.plan.ranking.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => _showRanking(context),
                icon: const Icon(Icons.leaderboard_rounded, size: 18, color: AppColors.lime),
                label: Text(l.rankingOpen, style: AppText.label.copyWith(color: AppColors.lime, fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Full ranking in a sheet from the bottom.
  void _showRanking(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => SingleChildScrollView(
        controller: controller,
        padding: const EdgeInsets.all(12),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppWidth.content),
            child: _RankingCard(plan: widget.plan, catalog: widget.catalog),
          ),
        ),
      ),
    ),
  );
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
                    _title(l, r.title, r.titleEn),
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

/// Letter of a plan on its crop's color.
class _KeyAvatar extends StatelessWidget {
  const _KeyAvatar(this.option, {this.radius = 18});

  final PlanOption option;
  final double radius;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: AppColors.crop(option.crop),
    child: Text(
      option.key,
      style: AppText.title.copyWith(color: AppColors.textOnLight, fontWeight: FontWeight.w700, fontSize: radius * 0.95),
    ),
  );
}

/// "Tự chỉnh theo ruộng" in the sliders' header: an outlined button while the farmer sets the sliders by hand, a lit
/// label while the app sets them.
class _AutoButton extends StatelessWidget {
  const _AutoButton({required this.on, this.onTap});

  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Material(
      color: on ? AppColors.lime : Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: AppColors.lime, width: on ? 0 : 1.5)),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18, color: on ? AppColors.onLime : AppColors.lime),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  on ? l.weightsAutoOn : l.weightsAutoButton,
                  style: AppText.label.copyWith(color: on ? AppColors.onLime : AppColors.text, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 3 plans as cards: letter, title, "cách đang làm" or a star and "Hợp nhất", the score ring, the 4 numbers behind it
/// (the best value of each row has a lime border) and the confidence dot in the corner. The card being viewed has the
/// lime border and glow, shows its full detail below and carries the choose button.
class _ScoreCards extends StatelessWidget {
  const _ScoreCards({
    required this.plan,
    required this.catalog,
    required this.selected,
    required this.decided,
    required this.recommended,
    required this.onTap,
    required this.action,
    required this.detail,
  });

  /// Full detail of the card being viewed: under the row of cards on wide screens, right under that card on phones.
  final Widget detail;
  final PlanOptions plan;
  final KnowledgeCatalog? catalog;
  final String selected;
  final String? decided;
  final String? recommended;
  final ValueChanged<String> onTap;
  final Widget Function(PlanOption) action;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final options = plan.options;
    final totals = [for (final o in options) o.score?.total ?? -1];
    int rank(PlanOption o) => 1 + totals.where((t) => t > (o.score?.total ?? -1)).length;
    // Best value per axis among the 3 plans: the axis score, higher is better.
    final best = {
      for (final id in ScoreAxisId.values)
        id: options
            .map((o) => o.score?.axis(id)?.score)
            .whereType<double>()
            .fold<double?>(null, (a, b) => a == null || b > a ? b : a),
    };
    final row = MediaQuery.sizeOf(context).width >= 900;

    Widget card(PlanOption o) {
      final r = rank(o);
      final on = o.key == selected;
      final top = o.key == recommended;
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.card),
          boxShadow: on ? const [BoxShadow(color: Color(0x55D4F26E), blurRadius: 24)] : null,
        ),
        child: GlassCard(
          onTap: () => onTap(o.key),
          color: on ? AppColors.glassTile : AppColors.glass,
          borderColor: on ? AppColors.lime : AppColors.glassBorder,
          borderWidth: on ? 2.5 : 1,
          // The 3 cards share the tallest card's height (IntrinsicHeight). A non-scrolling box around the content keeps a
          // 1 px rounding gap between that measure and the real layout on the web from showing as an overflow.
          child: SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _KeyAvatar(o, radius: 18),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _title(l, o.title, o.titleEn),
                        style: AppText.title.copyWith(fontSize: 19, fontWeight: FontWeight.w600),
                      ),
                    ),
                    // Confidence dot in the corner; tapping shows how sure and why at the bottom of the screen.
                    ConfidenceDot(o.confidence, size: 14),
                  ],
                ),
                const SizedBox(height: 4),
                // The star is an icon, not the "★" character: the app font has no such glyph, and on the web the
                // fallback font loads late and changes the line height after the 3 cards were sized alike (1 px overflow).
                Row(
                  children: [
                    if (top) ...[
                      const Icon(Icons.star_rounded, size: 18, color: AppColors.lime),
                      const SizedBox(width: 4),
                    ],
                    Flexible(
                      child: Text(
                        top ? l.scoreBest : (o.isCurrentPractice ? l.currentPractice : ''),
                        style: AppText.label.copyWith(
                          color: top ? AppColors.lime : AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Center(child: _ScoreRing(o.score?.total, rank: r)),
                const SizedBox(height: 16),
                if (o.score case final score?)
                  _StatTiles(score: score, best: best, restsLand: catalog?.crops[o.crop]?.isFallow ?? false),
                if (on) ...[
                  const SizedBox(height: 16),
                  action(o),
                ] else if (o.key == decided) ...[
                  const SizedBox(height: 16),
                  _CardNote(color: AppColors.lime, label: l.optionChosen),
                ],
              ],
            ),
          ),
        ),
      );
    }

    if (!row) {
      return Column(
        children: [
          for (final (i, o) in options.indexed) ...[
            if (i > 0) const SizedBox(height: AppSpace.gap),
            card(o),
            if (o.key == selected) ...[const SizedBox(height: AppSpace.gap), detail],
          ],
        ],
      );
    }
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, o) in options.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpace.gap),
                Expanded(child: card(o)),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpace.gap),
        detail,
      ],
    );
  }
}

/// Score 0–100 in a ring; lime for the best of the 3.
class _ScoreRing extends StatelessWidget {
  const _ScoreRing(this.total, {required this.rank});

  final double? total;
  final int rank;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 120,
    height: 120,
    child: Stack(
      fit: StackFit.expand,
      children: [
        CircularProgressIndicator(
          value: ((total ?? 0) / 100).clamp(0.0, 1.0),
          strokeWidth: 8,
          strokeCap: StrokeCap.round,
          backgroundColor: const Color(0x26FFFFFF),
          color: rank == 1 ? AppColors.lime : const Color(0xCCD4F26E),
        ),
        Center(
          child: Text(
            total == null ? '—' : '${total!.round()}',
            style: AppText.title.copyWith(fontSize: 44, fontWeight: FontWeight.w700, color: rank == 1 ? AppColors.lime : AppColors.text),
          ),
        ),
      ],
    ),
  );
}

/// The 4 numbers behind a plan's score in a 2 × 2 grid: water, salt limit, nitrogen left, profit. The best value of
/// each among the 3 plans has a lime border. Tapping a tile names the source.
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.score, required this.best, required this.restsLand});

  final RotationScore score;
  final Map<ScoreAxisId, double?> best;
  final bool restsLand;

  /// "5.500": Vietnamese thousands separator.
  static String _num(num v) {
    final s = vnNum(v);
    if (v.abs() < 1000 || s.contains(',')) return s;
    return s.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget tile(ScoreAxisId id, IconData icon, String label, String Function(num v) value, String unit) {
      final a = score.axis(id);
      final v = a?.value;
      final noWater = id == ScoreAxisId.salinity && restsLand;
      final isBest = a?.score != null && a!.score == best[id];
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: a?.source == null
            ? null
            : () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l.scoreSources(a!.source!)))),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          decoration: BoxDecoration(
            color: AppColors.glassTile,
            borderRadius: BorderRadius.circular(AppRadius.tile),
            border: Border.all(color: isBest ? AppColors.lime : Colors.transparent, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, size: 16, color: isBest ? AppColors.lime : AppColors.text),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: AppText.caption.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: noWater ? l.tileNoIrrigation : (v == null ? '—' : value(v)),
                        style: AppText.title.copyWith(fontSize: 22, fontWeight: FontWeight.w700),
                      ),
                      if (!noWater && v != null) TextSpan(text: ' $unit', style: AppText.caption),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final tiles = [
      tile(ScoreAxisId.water, Icons.water_drop_outlined, l.tileWater, _num, 'm³/ha'),
      tile(ScoreAxisId.salinity, Icons.waves_rounded, l.tileSalt, vnNum, '‰'),
      tile(ScoreAxisId.soil, Icons.spa_outlined, l.tileNitrogen, (v) => v > 0 ? '+${_num(v)}' : _num(v), l.unitNitrogenLeft),
      tile(ScoreAxisId.profit, Icons.payments_outlined, l.tileProfit, (v) => v == 0 ? '0' : l.approxValue(vnNum(v)), l.unitProfit),
    ];
    Widget pair(List<Widget> xs) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Expanded(child: xs[0]), const SizedBox(width: 10), Expanded(child: xs[1])],
      ),
    );
    return Column(children: [pair(tiles.sublist(0, 2)), const SizedBox(height: 10), pair(tiles.sublist(2))]);
  }
}

/// Calendar line: harvest this season → rest N days → sow → harvest next season (for resting the land: rest from →
/// back to work).
class _Timeline extends StatelessWidget {
  const _Timeline({required this.harvestOn, required this.calendar, this.restsLand = false});

  final DateTime harvestOn;
  final PlanCalendar calendar;
  final bool restsLand;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rest = daysBetween(harvestOn, calendar.sow).clamp(0, 400);
    final stops = [
      l.harvestShort(dm(harvestOn)),
      l.timelineRest('$rest'),
      (restsLand ? l.restFromShort : l.sowShort)(dm(calendar.sow)),
      (restsLand ? l.restToShort : l.harvestShort)(dm(calendar.harvest)),
    ];
    return Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          top: 6,
          child: Container(height: 2, color: AppColors.glassBorder),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, s) in stops.indexed)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: i == 1 ? AppColors.glassTile : AppColors.lime,
                        shape: BoxShape.circle,
                        border: i == 1 ? Border.all(color: AppColors.lime, width: 2) : null,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(s, style: AppText.caption, textAlign: TextAlign.center),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Dot and text at the bottom of a plan card ("Đã chọn cách này", "Chọn được từ …"). A Row, not DotChip's Wrap: the
/// cards are sized to the tallest with IntrinsicHeight, and a Wrap under-reports its height there, so the text would
/// overflow the card.
class _CardNote extends StatelessWidget {
  const _CardNote({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(color: AppColors.chip, borderRadius: BorderRadius.circular(AppRadius.tile)),
    child: Row(
      children: [
        Container(width: 9, height: 9, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: AppText.caption.copyWith(color: AppColors.text))),
      ],
    ),
  );
}
