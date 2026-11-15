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
        if (plan.priority case final priority?) _PriorityPanel(priority: priority),
        _ScoreCards(
          plan: plan,
          selected: option.key,
          decided: decided,
          recommended: recommended,
          onTap: (k) => setState(() => _viewing = k),
        ),
        _detail(l, option, catalog, decided, recommended, harvestOn, canChoose, milestone?.opensOn, data),
        if (plan.ranking.isNotEmpty) _RankingCard(plan: plan, catalog: catalog),
        // Tapping the "Code đã kiểm" card expands how it was checked and the 6 rules.
        const _RulesCard(),
        FootNote(l.rollingPlanNote),
      ],
    );
  }

  /// Detail card of the plan picked in the score cards: score ring and confidence, the 4 numbers behind the score,
  /// why, the calendar line, then gains, risks and preparation.
  Widget _detail(
    AppLocalizations l,
    PlanOption option,
    KnowledgeCatalog? catalog,
    String? decided,
    String? recommended,
    DateTime? harvestOn,
    bool canChoose,
    DateTime? opensOn,
    DailyIndices? data,
  ) => GlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _KeyAvatar(option, radius: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(_title(l, option.title, option.titleEn), style: AppText.title.copyWith(fontSize: 24)),
            ),
            if (option.isCurrentPractice)
              Flexible(child: _Pill(l.currentPractice))
            else if (option.key == recommended)
              Flexible(child: _Pill('★ ${l.scoreBest}', lime: true)),
          ],
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ScoreRing(option.score?.total, highlight: option.key == recommended),
                const SizedBox(width: 14),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('/100', style: AppText.title.copyWith(color: AppColors.textSecondary)),
                      Text(l.scoreTotal, style: AppText.body),
                    ],
                  ),
                ),
              ],
            ),
            // Three colored dots; tapping shows how sure the plan is and why.
            ConfidenceMeter(option.confidence),
          ],
        ),
        if (option.score case final score?) ...[
          const SizedBox(height: 18),
          _StatTiles(score: score, restsLand: catalog?.crops[option.crop]?.isFallow ?? false),
        ],
        if (option.evidence.isNotEmpty) ...[
          const SizedBox(height: 20),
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
        if (option.calendar != null && harvestOn != null) ...[
          const SizedBox(height: 16),
          _Timeline(
            harvestOn: harvestOn,
            calendar: option.calendar!,
            restsLand: catalog?.crops[option.crop]?.isFallow ?? false,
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
          Row(
            children: [
              Expanded(child: Text(l.weightsTitle, style: AppText.title.copyWith(fontSize: 22))),
              const SizedBox(width: 12),
              Flexible(child: _AutoButton(on: p.auto, onTap: p.auto ? null : () => _save())),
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

/// Short rounded bar for a 0–100 score; dashed-looking empty track when there is no score.
class _Bar extends StatelessWidget {
  const _Bar(this.score, {this.thin = false});

  final double? score;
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
                  color: const Color(0xB3FFFFFF),
                  borderRadius: BorderRadius.circular(h),
                ),
              ),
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

/// Small outlined label in a card corner ("cách đang làm", "★ Hợp nhất").
class _Pill extends StatelessWidget {
  const _Pill(this.text, {this.lime = false});

  final String text;
  final bool lime;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: lime ? AppColors.lime : AppColors.glassBorder),
    ),
    child: Text(text, style: AppText.caption.copyWith(color: lime ? AppColors.lime : AppColors.text)),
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

/// The 3 plans as score cards side by side: letter, title, score for the sliders. Tapping one shows its detail below;
/// the selected card has a lime border, the recommended score is lime.
class _ScoreCards extends StatelessWidget {
  const _ScoreCards({
    required this.plan,
    required this.selected,
    required this.decided,
    required this.recommended,
    required this.onTap,
  });

  final PlanOptions plan;
  final String selected;
  final String? decided;
  final String? recommended;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final narrow = MediaQuery.sizeOf(context).width < 600;
    Widget card(PlanOption o) {
      final t = o.score?.total;
      final on = o.key == selected;
      return GlassCard(
        onTap: () => onTap(o.key),
        radius: AppRadius.tile,
        padding: EdgeInsets.all(narrow ? 12 : 18),
        color: on ? AppColors.glassTile : AppColors.glass,
        borderColor: on ? AppColors.lime : AppColors.glassBorder,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _KeyAvatar(o, radius: narrow ? 14 : 18),
                if (!narrow) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _title(l, o.title, o.titleEn),
                      style: AppText.label.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            if (narrow) ...[
              const SizedBox(height: 6),
              Text(
                _title(l, o.title, o.titleEn),
                style: AppText.caption.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            // Scores on one line across the 3 cards, whatever the title length.
            const Spacer(),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: t == null ? '—' : '${t.round()}',
                    style: AppText.title.copyWith(
                      fontSize: narrow ? 32 : 48,
                      fontWeight: FontWeight.w700,
                      color: o.key == recommended ? AppColors.lime : AppColors.text,
                    ),
                  ),
                  if (t != null) TextSpan(text: ' /100', style: AppText.caption),
                ],
              ),
            ),
            if (o.key == decided) Text(l.chosen, style: AppText.caption.copyWith(color: AppColors.lime)),
          ],
        ),
      );
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, o) in plan.options.indexed) ...[
            if (i > 0) SizedBox(width: narrow ? 8 : AppSpace.gap),
            Expanded(child: card(o)),
          ],
        ],
      ),
    );
  }
}

/// Score 0–100 in a ring.
class _ScoreRing extends StatelessWidget {
  const _ScoreRing(this.total, {this.highlight = false});

  final double? total;
  final bool highlight;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 92,
    height: 92,
    child: Stack(
      fit: StackFit.expand,
      children: [
        CircularProgressIndicator(
          value: ((total ?? 0) / 100).clamp(0.0, 1.0),
          strokeWidth: 7,
          strokeCap: StrokeCap.round,
          backgroundColor: const Color(0x26FFFFFF),
          color: AppColors.lime,
        ),
        Center(
          child: Text(
            total == null ? '—' : '${total!.round()}',
            style: AppText.title.copyWith(fontSize: 34, fontWeight: FontWeight.w700, color: highlight ? AppColors.lime : AppColors.text),
          ),
        ),
      ],
    ),
  );
}

/// The 4 numbers behind a plan's score (water, salt limit, nitrogen left, profit), each with its bar (the axis score).
/// Tapping a tile names the source. 4 in a row on wide cards, 2 × 2 on phones.
class _StatTiles extends StatelessWidget {
  const _StatTiles({required this.score, required this.restsLand});

  final RotationScore score;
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
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: a?.source == null
            ? null
            : () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l.scoreSources(a!.source!)))),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          decoration: BoxDecoration(color: AppColors.glassTile, borderRadius: BorderRadius.circular(AppRadius.tile)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 24, color: AppColors.text),
              const SizedBox(height: 8),
              Text(label, style: AppText.caption.copyWith(fontWeight: FontWeight.w700, letterSpacing: 0.6)),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  noWater ? l.tileNoIrrigation : (v == null ? '—' : value(v)),
                  style: AppText.title.copyWith(fontSize: noWater ? 20 : 30, fontWeight: FontWeight.w700),
                ),
              ),
              Text(noWater || v == null ? '' : unit, style: AppText.caption),
              const SizedBox(height: 8),
              _Bar(a?.score, thin: true),
            ],
          ),
        ),
      );
    }

    final tiles = [
      tile(ScoreAxisId.water, Icons.water_drop_outlined, l.tileWater, _num, 'm³/ha'),
      tile(ScoreAxisId.salinity, Icons.waves_rounded, l.tileSalt, vnNum, '‰'),
      tile(ScoreAxisId.soil, Icons.spa_outlined, l.tileNitrogen, _num, l.unitNitrogenLeft),
      tile(ScoreAxisId.profit, Icons.payments_outlined, l.tileProfit, (v) => l.approxValue(vnNum(v)), l.unitProfit),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        Widget row(List<Widget> xs) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, t) in xs.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: t),
              ],
            ],
          ),
        );
        if (c.maxWidth >= 560) return row(tiles);
        return Column(children: [row(tiles.sublist(0, 2)), const SizedBox(height: 10), row(tiles.sublist(2))]);
      },
    );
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
