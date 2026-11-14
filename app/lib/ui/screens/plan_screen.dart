import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/plan_composer.dart';
import '../../ai/plan_options.dart';
import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/decision_store.dart';
import '../../knowledge/catalog.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/responsive.dart';
import '../widgets/term_text.dart';
import 'screen_frame.dart';

/// 3-plans screen at the decision milestone (§4, design doc §8.7). While the AI drafts, show the waiting screen
/// (design doc §8.9). If the AI fails or is wrong 3 times, the composer falls back to prewritten templates (§4.4).
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return ref
        .watch(planProvider)
        .when(
          loading: () => const _Composing(),
          error: (e, _) => ScreenFrame(
            title: l.planTitle,
            children: [EmptyCard(l.planFailed, icon: Icons.error_outline_rounded)],
          ),
          data: (r) => r?.plan == null
              ? ScreenFrame(
                  title: l.planTitle,
                  children: [
                    EmptyCard(r == null ? l.planNotOpen : l.planFailed, icon: Icons.event_busy_rounded),
                    if (r == null && ref.watch(demoModeProvider)) ...[
                      const SizedBox(height: 16),
                      GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Trải nghiệm mốc quyết định luân canh (Demo)',
                              style: AppText.title.copyWith(fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Hệ thống mở 3 chiến lược luân canh trước ngày gặt 21 ngày dựa trên dữ liệu viễn thám NASA (POWER, HLS, OPERA, SMAP). Bạn có thể nhảy nhanh tới mốc vụ Đông Xuân 2019-2020 để kiểm tra đối chiếu.',
                              style: AppText.body.copyWith(color: AppColors.textMuted),
                            ),
                            const SizedBox(height: 12),
                            LimeButton(
                              icon: Icons.fast_forward_rounded,
                              label: 'Tới mốc luân canh (16/12/2019)',
                              onTap: () {
                                ref.read(demoDayProvider.notifier).set(DateTime(2019, 12, 16));
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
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
    final priority = ref.watch(fieldProfileProvider).value?.priority ?? 'an_toan';
    final key = _viewing ?? decided ?? 'A';
    final option = plan.options.where((o) => o.key == key).firstOrNull ?? plan.options.first;
    final harvestOn = day?.decision?.harvestOn;
    final wide = MediaQuery.sizeOf(context).width >= AppWidth.planColumns;
    return ScreenFrame(
      title: [l.planTitle, if (plan.nextSeasonName != null) plan.nextSeasonName!].join(' · '),
      maxWidth: wide ? AppWidth.plans : AppWidth.content,
      children: [
        Text(l.planRankedBy(priority == 'loi_nhieu' ? l.priorityProfit : l.prioritySafe), style: AppText.label),
        if (widget.result.source != PlanSource.ai) DotChip(color: AppColors.info, label: l.planFromTemplate),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, o) in plan.options.indexed) ...[
                if (i > 0) const SizedBox(width: AppSpace.gap),
                Expanded(child: _detail(l, o, catalog, decided, harvestOn)),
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
                    cropName: catalog?.crops[o.crop]?.name ?? o.crop,
                    selected: o.key == option.key,
                    chosen: o.key == decided,
                    onTap: () => setState(() => _viewing = o.key),
                  ),
                ),
              ],
            ],
          ),
          _detail(l, option, catalog, decided, harvestOn),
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
  ) => GlassCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.optionTitle(option.key, option.title), style: AppText.title.copyWith(fontSize: 22)),
        if (option.calendar != null && harvestOn != null) ...[
          const SizedBox(height: 14),
          _CalendarBar(harvestOn: harvestOn, calendar: option.calendar!),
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
                IndexTag(catalog?.indicatorName(e.index) ?? e.index),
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
      source: (widget.result.source ?? PlanSource.template).name,
    );
    if (record == null) return;
    await saveDecision(ref, record);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.optionSaved(option.key))));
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
  const _CalendarBar({required this.harvestOn, required this.calendar});

  final DateTime harvestOn;
  final PlanCalendar calendar;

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
              child: Text(l.sowShort(dm(calendar.sow)), style: AppText.caption, textAlign: TextAlign.center),
            ),
            Expanded(
              child: Text(l.harvestShort(dm(calendar.harvest)), style: AppText.caption, textAlign: TextAlign.end),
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
class _Composing extends StatefulWidget {
  const _Composing();

  @override
  State<_Composing> createState() => _ComposingState();
}

class _ComposingState extends State<_Composing> {
  static const _ticks = 10;
  int _filled = 1;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => setState(() => _filled = _filled % _ticks + 1));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      backgroundColor: AppColors.bgBottom,
      body: AppBackground(
        asset: 'assets/images/nen-ngang.webp',
        blur: 22,
        child: Padding(
          padding: EdgeInsets.fromLTRB(AppSpace.gutter, pad.top + 8, AppSpace.gutter, pad.bottom + 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: l.back,
                  onTap: () => Navigator.of(context).maybePop(),
                ),
              ),
              const Spacer(),
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  color: const Color(0x26FFFFFF),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: const Icon(Icons.agriculture_rounded, size: 84, color: AppColors.lime),
              ),
              const SizedBox(height: 22),
              SegmentTicks(count: _ticks, filled: _filled),
              const SizedBox(height: 16),
              LimeButton(soft: true, icon: Icons.auto_awesome_rounded, label: l.composing, onTap: () {}),
              const SizedBox(height: 10),
              Text(l.composingHint, style: AppText.label, textAlign: TextAlign.center),
              const Spacer(),
              GlassBarButton(label: l.later, onTap: () => Navigator.of(context).maybePop()),
            ],
          ),
        ),
      ),
    );
  }
}
