import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/clock.dart';
import '../../data/decision_store.dart';
import '../../data/models.dart';
import '../../domain/decision.dart';
import '../../domain/season_history.dart';
import '../../domain/update_engine.dart';
import '../../knowledge/catalog.dart';
import '../../knowledge/english.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../navigation.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/expand.dart';
import '../widgets/line_icons.dart';
import 'tab_frame.dart';
import 'today_tab.dart' show checkOutcomeText;

/// Season Map tab (§7.5, design doc §8.3): season steps top to bottom, tasks on their dates,
/// the next-season milestone ◆ with its branches. Upcoming tasks only show once they exist (no lookahead).
class FlowTab extends ConsumerWidget {
  const FlowTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final r = ref.watch(todayResultProvider).value;
    final catalog = ref.watch(catalogProvider).value;
    final history = ref.watch(seasonHistoryProvider).value;
    final data = r?.indices;
    final season = data?.season;
    final crop = season == null ? null : catalog?.crops[season.crop];
    final sow = season?.sowDate;
    final milestone = milestoneFor(season, leadDays: catalog?.decisionLeadDays ?? 21);
    if (r == null ||
        data == null ||
        catalog == null ||
        season == null ||
        crop == null ||
        sow == null ||
        milestone == null) {
      return r == null ? const NoDataView() : NoDataView(message: l.flowNoSeason);
    }
    final nodes = _nodes(l, r, data, catalog, crop, sow, milestone, history);
    return TabFrame(
      title: l.tabFlow,
      children: [
        // Tapping the first card expands how to read the map.
        TapToExpand(
          builder: (context, open) => GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CardHeader(
                  leading: const LineIcon(LineIconKind.flow, size: 22),
                  title: Text(season.seasonName == null ? crop.name : dataText(season.seasonName!)),
                  trailing: season.dayInSeason == null || season.expectedLengthDays == null
                      ? null
                      : DotChip(
                          color: AppColors.lime,
                          label: l.dayInSeason(season.dayInSeason!, season.expectedLengthDays!),
                        ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          _Legend(icon: Icons.check_circle_rounded, color: AppColors.lime, text: l.legendDone),
                          _Legend(icon: Icons.radio_button_checked_rounded, color: AppColors.watch, text: l.legendNow),
                          _Legend(
                            icon: Icons.radio_button_unchecked_rounded,
                            color: AppColors.textSecondary,
                            text: l.legendNext,
                          ),
                          _Legend(icon: Icons.diamond_rounded, color: AppColors.lime, text: l.legendDecision),
                        ],
                      ),
                    ),
                    ExpandHint(open),
                  ],
                ),
                if (open) ExpandDetails([l.flowFootnote, l.branchesLegend]),
              ],
            ),
          ),
        ),
        GlassCard(
          child: Column(
            children: [for (final (i, n) in nodes.indexed) _FlowRow(node: n, last: i == nodes.length - 1)],
          ),
        ),
      ],
    );
  }

  List<_Node> _nodes(
    AppLocalizations l,
    DayResult r,
    DailyIndices data,
    KnowledgeCatalog catalog,
    CropInfo crop,
    DateTime sow,
    DecisionMilestone milestone,
    SeasonHistory? history,
  ) {
    final day = r.day;
    DateTime at(int offset) => DateTime(sow.year, sow.month, sow.day + offset);
    final harvest = milestone.harvestOn;
    final out = <_Node>[];
    final stages = crop.stages;
    final risky = [
      for (final d in data.diseaseRisk)
        if (d.level.index >= RiskLevel.theoDoi.index) catalog.diseaseName(d.disease).toLowerCase(),
    ];
    List<String> seasonal(String stageId) => [
          for (final d in catalog.diseases.values)
            if (d.stages.contains(stageId) && d.commonIn(data.season?.seasonName)) d.name.toLowerCase(),
        ];
    for (final (i, st) in stages.indexed) {
      final start = at(st.fromDay);
      final end = i + 1 < stages.length
          ? at(stages[i + 1].fromDay - 1)
          : DateTime(harvest.year, harvest.month, harvest.day - 1);
      final state = _state(start, end, day);
      out.add(
        _Node(
          date: start,
          kind: _Kind.stage,
          state: state,
          title: i == 0 ? l.stageWithSow(st.name) : st.name,
          sub: switch (state) {
            _State.done => l.doneOn(dm(start)),
            // Same day count as the progress card on Today: taken from the indices file, never recounted.
            _State.now => l.hereNow(
              data.season?.dayInSeason ?? daysBetween(sow, day),
              data.season?.expectedLengthDays ?? daysBetween(sow, harvest),
            ),
            _State.next => l.expectedOn(dm(start)),
          },
          tag: switch (state) {
            _State.now when risky.isNotEmpty => l.susceptible(risky.join(', ')),
            // Start-of-season notice (§9.1): upcoming stages list diseases common this season and susceptible at that stage.
            _State.next when seasonal(st.id).isNotEmpty => l.susceptible(seasonal(st.id).join(', ')),
            _ => null,
          },
        ),
      );
    }
    for (final run in history?.runs ?? const <TaskRun>[]) {
      if (run.start.isBefore(at(-7))) continue;
      final ongoing = run.ongoingOn(day);
      final chosenLabel = run.choice == null
          ? null
          : run.template.options.where((o) => o.id == run.choice!.optionId).firstOrNull?.label ?? run.choice!.optionId;
      out.add(
        _Node(
          date: run.start,
          kind: _Kind.task,
          state: run.choice != null || !ongoing ? _State.done : _State.now,
          title: run.template.title,
          sub: chosenLabel == null
              ? (ongoing ? dm(run.start) : l.noOptionChosen(dm(run.start)))
              : l.chosenLine(chosenLabel),
          check: run.check == null ? null : checkOutcomeText(l, run.check!.outcome),
          taskId: ongoing ? run.template.id : null,
          needsChoice: ongoing && run.choice == null,
        ),
      );
    }
    final decState = r.decisionMade != null
        ? _State.done
        : _state(milestone.opensOn, DateTime(harvest.year, harvest.month, harvest.day - 1), day);
    out.add(
      _Node(
        date: milestone.opensOn,
        kind: _Kind.decision,
        state: decState,
        title: l.decisionNode,
        sub: r.decisionMade != null
            ? l.decisionChosen(
                r.decisionMade!.optionKey,
                catalog.crops[r.decisionMade!.crop]?.name ?? r.decisionMade!.crop,
              )
            : decState == _State.now
            ? l.decisionOpenNow
            : l.expectedOn(dm(milestone.opensOn)),
        branches: _Branches(catalog: catalog, data: data, from: crop.id, decided: r.decisionMade),
        openPlan: r.decisionPending,
      ),
    );
    out.add(
      _Node(
        date: harvest,
        kind: _Kind.stage,
        state: _state(harvest, harvest, day),
        title: l.harvest,
        sub: l.expectedOn(dm(harvest)),
      ),
    );
    out.sort((a, b) {
      final c = a.date.compareTo(b.date);
      return c != 0 ? c : a.kind.index.compareTo(b.kind.index);
    });
    return out;
  }

  _State _state(DateTime start, DateTime end, DateTime day) =>
      daysBetween(end, day) > 0 ? _State.done : (daysBetween(start, day) >= 0 ? _State.now : _State.next);
}

enum _Kind { stage, task, decision }

enum _State { done, now, next }

class _Node {
  const _Node({
    required this.date,
    required this.kind,
    required this.state,
    required this.title,
    required this.sub,
    this.tag,
    this.check,
    this.taskId,
    this.needsChoice = false,
    this.branches,
    this.openPlan = false,
  });

  final DateTime date;
  final _Kind kind;
  final _State state;
  final String title;
  final String sub;
  final String? tag;
  final String? check;
  final String? taskId;
  final bool needsChoice;
  final Widget? branches;
  final bool openPlan;
}

class _Legend extends StatelessWidget {
  const _Legend({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 4),
      // Flexible: a long label (large text, English) wraps instead of overflowing.
      Flexible(child: Text(text, style: AppText.caption)),
    ],
  );
}

class _FlowRow extends ConsumerWidget {
  const _FlowRow({required this.node, required this.last});

  final _Node node;
  final bool last;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final n = node;
    final (icon, color) = switch ((n.kind, n.state)) {
      (_Kind.decision, _State.done) => (Icons.check_circle_rounded, AppColors.lime),
      (_Kind.decision, _) => (Icons.diamond_rounded, AppColors.lime),
      (_, _State.done) => (Icons.check_circle_rounded, AppColors.lime),
      (_, _State.now) => (
        n.kind == _Kind.task ? Icons.error_rounded : Icons.radio_button_checked_rounded,
        AppColors.watch,
      ),
      (_, _State.next) => (Icons.radio_button_unchecked_rounded, AppColors.textSecondary),
    };
    final muted = n.state == _State.next;
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          n.title,
          style: AppText.body.copyWith(
            fontWeight: FontWeight.w600,
            color: muted ? AppColors.textSecondary : AppColors.text,
          ),
        ),
        Text(n.sub, style: AppText.caption),
        if (n.tag != null) ...[const SizedBox(height: 6), DotChip(color: AppColors.watch, label: n.tag!)],
        if (n.check != null) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(12)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.satellite_alt_rounded, size: 16, color: AppColors.mintText),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(n.check!, style: AppText.caption.copyWith(color: AppColors.mintText)),
                ),
              ],
            ),
          ),
        ],
        if (n.needsChoice) ...[
          const SizedBox(height: 8),
          LimeButton(
            label: l.chooseHow,
            onTap: () {
              final task = ref
                  .read(todayResultProvider)
                  .value
                  ?.tasks
                  .where((t) => t.template.id == n.taskId)
                  .firstOrNull;
              if (task != null) openTask(context, task);
            },
          ),
        ],
        if (n.openPlan) ...[
          const SizedBox(height: 8),
          LimeButton(icon: Icons.call_split_rounded, label: l.seeThreeWays, onTap: () => openPlan(context)),
        ],
        if (n.branches != null) n.branches!,
      ],
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Icon(icon, color: color, size: n.kind == _Kind.decision ? 22 : 20),
                if (!last)
                  Expanded(
                    child: CustomPaint(
                      painter: _LinePainter(
                        solid: n.state == _State.done,
                        color: n.state == _State.done ? AppColors.lime : AppColors.textMuted,
                      ),
                      child: const SizedBox(width: 2),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: n.state == _State.now && n.kind != _Kind.decision
                  ? Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.glassTile,
                        borderRadius: BorderRadius.circular(AppRadius.tile),
                        border: Border.all(color: AppColors.lime),
                      ),
                      child: body,
                    )
                  : body,
            ),
          ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.solid, required this.color});

  final bool solid;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2;
    final x = size.width / 2;
    if (solid) {
      canvas.drawLine(Offset(x, 2), Offset(x, size.height), p);
    } else {
      for (var y = 4.0; y < size.height; y += 8) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 4), p);
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => old.solid != solid || old.color != color;
}

/// Next-season branches at the decision milestone, evaluated against the transition table (§5.3). Locked branches are faded, with the reason.
/// The bar draws the minimum fallow period (dashed), then the crop's season (length from the middle of the catalog range).
class _Branches extends StatelessWidget {
  const _Branches({required this.catalog, required this.data, required this.from, this.decided});

  final KnowledgeCatalog catalog;
  final DailyIndices data;
  final String from;
  final DecisionRecord? decided;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final branches = checkBranches(catalog, data, from);
    if (branches.isEmpty) return const SizedBox.shrink();
    const span = 160;
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final b in branches) ...[
            Builder(
              builder: (context) {
                final crop = catalog.crops[b.transition.to];
                final name = crop?.name ?? b.transition.to;
                final len = crop == null || crop.minLengthDays == null || crop.maxLengthDays == null
                    ? 90
                    : (crop.minLengthDays! + crop.maxLengthDays!) ~/ 2;
                final fallow = b.transition.minFallowDays.clamp(0, span);
                final grow = len.clamp(1, span - fallow);
                final locked = b.status == BranchStatus.locked;
                final same = b.transition.to == b.transition.from;
                final why = !b.suggested ? null : (same ? b.transition.rotationHintText : b.transition.rotationGain);
                final dim = locked || (decided != null && decided!.crop != b.transition.to);
                final color = AppColors.crop(b.transition.to);
                return Opacity(
                  opacity: dim ? 0.4 : 1,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Crop name then labels; labels wrap in narrow columns.
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              name,
                              style: AppText.label.copyWith(color: AppColors.text, fontWeight: FontWeight.w600),
                            ),
                            // Rotation table (§5.3): "Switch when" holds.
                            if (b.suggested && same) DotChip(color: AppColors.watch, label: l.branchRestCrop(name.toLowerCase())),
                            if (b.suggested && !same) DotChip(color: AppColors.ok, label: l.branchSuggested),
                            if (b.status == BranchStatus.caution)
                              DotChip(color: AppColors.watch, label: l.branchCaution),
                            if (locked) DotChip(color: AppColors.textMuted, label: l.branchLocked),
                          ],
                        ),
                        const SizedBox(height: 4),
                        SizedBox(
                          height: 10,
                          child: Row(
                            children: [
                              if (fallow > 0)
                                Expanded(
                                  flex: fallow,
                                  child: CustomPaint(painter: _LinePainterH(color: AppColors.textSecondary)),
                                ),
                              Expanded(
                                flex: grow,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: locked ? AppColors.textMuted : color,
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                ),
                              ),
                              if (span - fallow - grow > 0) Spacer(flex: span - fallow - grow),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          locked ? b.lockReasons.join('; ') : l.minFallow(b.transition.minFallowDays),
                          style: AppText.caption,
                        ),
                        if (why != null) ...[
                          const SizedBox(height: 2),
                          Text(why, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _LinePainterH extends CustomPainter {
  _LinePainterH({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawLine(Offset(x, y), Offset(x + 3, y), p);
    }
  }

  @override
  bool shouldRepaint(_LinePainterH old) => old.color != color;
}
