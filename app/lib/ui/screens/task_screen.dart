import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../domain/self_check.dart';
import '../../l10n/app_localizations.dart';
import '../tabs/today_tab.dart' show checkOutcomeText, checkSignText;
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/task_icon.dart';
import '../widgets/term_text.dart';
import 'screen_frame.dart';

/// Task card and alert card (§7, design doc §8.6): reason, indices used, confidence, plan choice,
/// satellite self-check result. Re-reads the day's result, so the card updates after a pick.
class TaskScreen extends ConsumerWidget {
  const TaskScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(todayResultProvider).value;
    final catalog = ref.watch(catalogProvider).value;
    final task = result?.tasks.where((t) => t.template.id == taskId).firstOrNull;
    final template = task?.template ?? catalog?.tasks.where((t) => t.id == taskId).firstOrNull;
    if (template == null || catalog == null) return ScreenFrame(title: l.taskCard, children: [EmptyCard(l.noDataYet)]);
    final urgent = template.level == RiskLevel.khan;
    final chosen = result?.choices[taskId]?.optionId;
    final check = result?.checks[taskId];
    // Indices used by the conditions: catalog tasks list them in [when]; rule-table tasks in the condition tree (only indices
    // named in the knowledge base, skipping codes like stage or day in season).
    final indices = {
      for (final c in template.when) c.index,
      for (final i in template.rules?.when.indices ?? const <String>[])
        if (catalog.indicators.containsKey(i)) i,
    };
    return ScreenFrame(
      title: urgent ? l.alertCard : l.taskCard,
      bottom: urgent ? GlassBarButton(icon: Icons.call_rounded, label: l.callExtensionNoNumber) : null,
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  TaskIcon(template.icon, size: 44),
                  const SizedBox(width: 10),
                  LevelChip(template.level),
                  const Spacer(),
                  // Confidence dot in the corner; tapping shows how sure and why at the bottom of the screen.
                  if (task != null) ConfidenceDot(task.confidence, size: 16),
                ],
              ),
              const SizedBox(height: 10),
              Text(template.localizedTitle, style: AppText.title.copyWith(fontSize: 24)),
              if (task == null) ...[
                const SizedBox(height: 8),
                Text(l.taskNotToday, style: AppText.label),
              ] else ...[
                FieldLabel(l.reason),
                TermText(task.reason),
                // Rule-table task: what to do, what to check in the field (the table's own wording).
                if (template.action case final a?) ...[FieldLabel(l.whatToDo), Text(a, style: AppText.body)],
                if (template.fieldCheck case final f?) ...[FieldLabel(l.fieldCheckLabel), Text(f, style: AppText.body)],
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final i in indices) IndexTag(catalog.indicatorName(i))]),
              ],
            ],
          ),
        ),
        if (template.options.isNotEmpty && task != null)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.chooseHow, style: AppText.title),
                const SizedBox(height: 4),
                Text(l.chooseHowHint, style: AppText.label),
                const SizedBox(height: 12),
                for (final o in template.options) ...[
                  OptionButton(
                    label: o.localizedLabel,
                    sub: checkSignText(l, o) == null ? null : l.satelliteChecks(checkSignText(l, o)!),
                    selected: chosen == o.id,
                    trailing: chosen == o.id ? l.chosen : null,
                    onTap: () => ref.read(choicesProvider.notifier).choose(taskId, o.id),
                  ),
                  const SizedBox(height: 8),
                ],
                if (check != null) _CheckTile(check),
              ],
            ),
          ),
      ],
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile(this.check);

  final CheckResult check;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final good = check.outcome == CheckOutcome.daLamChac || check.outcome == CheckOutcome.daLamTheoVeTinh;
    final differ = check.outcome == CheckOutcome.khacLuaChon || check.outcome == CheckOutcome.chuaKhop;
    final (bg, fg) = good
        ? (AppColors.mint, AppColors.mintText)
        : differ
        ? (const Color(0xFFF3E1B0), const Color(0xFF6B4A10))
        : (const Color(0x26FFFFFF), AppColors.text);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.tile)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(good ? Icons.satellite_alt_rounded : Icons.schedule_rounded, color: fg, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(checkOutcomeText(l, check.outcome), style: AppText.body.copyWith(color: fg)),
          ),
        ],
      ),
    );
  }
}
