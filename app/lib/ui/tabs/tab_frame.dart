import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/update_engine.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../theme/tokens.dart';
import '../../data/field_profile.dart';
import '../../platform/notification_plan.dart' show dataAsOfLine;
import '../../platform/widget_snapshot.dart' show isStale;
import '../widgets/expand.dart';
import '../widgets/glass.dart';
import '../widgets/info_sheet.dart';
import '../widgets/language_toggle.dart';

/// Shared frame of the 4 tabs: header (design doc §8.1), scrolling list, pull to refresh.
class TabFrame extends ConsumerWidget {
  const TabFrame({super.key, required this.children, this.title});

  final List<Widget> children;

  /// Tab name, shown small under the field chip.
  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final container = ProviderScope.containerOf(context);
    return RefreshIndicator(
      color: AppColors.onLime,
      backgroundColor: AppColors.lime,
      onRefresh: () async {
        try {
          await syncAndRefresh(container, always: true);
        } catch (_) {
          // Offline: keep the current version, as on app launch.
        }
      },
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          AppSpace.gutter,
          MediaQuery.paddingOf(context).top + 8,
          AppSpace.gutter,
          AppSpace.navClearance,
        ),
        children: [
          TabHeader(title: title),
          const SizedBox(height: 14),
          for (final (i, c) in children.indexed) ...[if (i > 0) const SizedBox(height: AppSpace.gap), c],
        ],
      ),
    );
  }
}

/// Field chip on the left (like "Yorkshire, UK"), field status on the right, date line below.
class TabHeader extends ConsumerWidget {
  const TabHeader({super.key, this.title});

  final String? title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final result = ref.watch(todayResultProvider).value;
    final profile = ref.watch(fieldProfileProvider).value;
    // No name given: "Thửa mẫu" in the demo, "Ruộng nhà mình" otherwise, in the app language.
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : ref.watch(demoModeProvider)
            ? l.sampleFieldName
            : l.fieldName;
    final area = profile?.areaM2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: Material(
                  color: AppColors.chip,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  // Tapping the field chip opens quick settings (large text, priority, re-pick field).
                  child: InkWell(
                    onTap: () => showSettingsSheet(context),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 9, 16, 9),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.location_on_rounded, size: 20, color: AppColors.text),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              area == null ? name : l.fieldWithArea(name, haText(area)),
                              style: AppText.label.copyWith(color: AppColors.text),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.expand_more_rounded, size: 18, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // At the right edge; capped so on a narrow phone with large text it wraps instead of squeezing the field chip.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: StatusChip(result?.status ?? FieldStatus.noData),
            ),
          ],
        ),
        if (result != null) ...[
          const SizedBox(height: 2),
          // Tapping the date line shows how recent the data is.
          if (result.indices == null)
            Padding(
              padding: const EdgeInsets.only(left: 6, top: 6),
              child: Text([if (title != null) title, l.dayLabel(dm(result.day))].join(' · '), style: AppText.caption),
            )
          else
            TapToExpand(
              builder: (context, open) => Padding(
                padding: const EdgeInsets.only(left: 6, top: 4, bottom: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(child: Text([if (title != null) title, l.dayLabel(dm(result.day))].join(' · '), style: AppText.caption)),
                        const SizedBox(width: 2),
                        ExpandHint(open),
                      ],
                    ),
                    if (open) Text(dataAsOfLine(l, result.indices!), style: AppText.caption),
                  ],
                ),
              ),
            ),
        ],
        if (ref.watch(usingSampleDataProvider)) ...[
          const SizedBox(height: 8),
          DotChip(color: AppColors.watch, label: l.sampleDataNote),
        ] else if (result?.indices case final data? when isStale(result!.day, data)) ...[
          // Offline, data older than 2 days (design doc §9), same as the widget's last line.
          const SizedBox(height: 8),
          DotChip(color: AppColors.watch, label: l.widgetStale),
        ],
      ],
    );
  }
}

/// Quick settings opened from the field chip: large text (N2), priority, re-pick field.
Future<void> showSettingsSheet(BuildContext context) => showGlassSheet(context, builder: (_) => const _SettingsPanel());

class _SettingsPanel extends ConsumerWidget {
  const _SettingsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(fieldProfileProvider).value;
    if (profile == null) return const SizedBox.shrink();
    Future<void> save(FieldProfile p) => ref.read(fieldProfileProvider.notifier).save(p);
    final brief = profile.briefMinutes ?? ref.watch(catalogProvider).value?.notifications.briefMinutes ?? 330;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.settingsTitle, style: AppText.title),
        // What the farmer reported during setup, always labeled "nông hộ báo" (farmer reported) (hard rule 3).
        if (profile.reportedCrop case final crop?)
          Text(
            l.reportedCropLine(switch (crop) {
              'dau_xanh' => l.cropBean,
              'bap' => l.cropCorn,
              _ => l.cropOther,
            }),
            style: AppText.label,
          ),
        if (profile.reportedSowDate case final sow?) Text(l.reportedSowLine(dm(sow)), style: AppText.label),
        const SizedBox(height: 12),
        OptionButton(
          label: l.bigText,
          sub: l.bigTextSub,
          selected: profile.bigText,
          trailing: profile.bigText ? l.on : l.off,
          onTap: () => save(profile.copyWith(bigText: !profile.bigText)),
        ),
        const SizedBox(height: 12),
        GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(l.language, style: AppText.label.copyWith(color: AppColors.text, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 8),
              const LanguageToggleButton(),
            ],
          ),
        ),
        // Morning bulletin time (§7.2): a row like "Chữ to", tap to open the time picker. Only where the app posts
        // notifications (Android): elsewhere (web) the row would change nothing.
        if (ref.watch(platformServicesProvider)) ...[
          const SizedBox(height: 16),
          const SizedBox(height: 8),
          OptionButton(
            label: l.briefTimeLabel,
            sub: l.briefTimeSub,
            trailing: hhmm(brief),
            onTap: () async {
              final picked = await pickBriefTime(context, brief);
              if (picked == null || picked == brief) return;
              await save(profile.copyWith(briefMinutes: picked));
              // Reschedule the bulletin at the new time, and move the background schedule with it (removing the old time's schedule).
              ref.read(dataVersionProvider.notifier).bump();
              if (context.mounted) {
                unawaited(scheduleBackground(ProviderScope.containerOf(context), previousBriefMinutes: brief));
              }
            },
          ),
        ],
        const SizedBox(height: 16),
        Text(l.setupPriorityName, style: AppText.label),
        const SizedBox(height: 8),
        // Same choices as the setup step; the plan screen has the 4 sliders themselves.
        for (final (i, (label, _, levels)) in priorityChoices(l, ref.watch(catalogProvider).value).indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          OptionButton(
            label: label,
            selected: samePriority(profile.weights, levels),
            onTap: () => save(profile.copyWith(weights: levels, autoWeights: levels == null)),
          ),
        ],
        const SizedBox(height: 16),
        GlassBarButton(
          icon: Icons.edit_location_alt_rounded,
          label: l.pickFieldAgain,
          onTap: () {
            Navigator.of(context).pop();
            save(profile.copyWith(setupDone: false));
          },
        ),
      ],
    );
  }
}

/// Screen shown when no data could be read. Without [message]: if the real app has uploaded the field but has no
/// indices file yet (new field, pipeline fetching satellite history), say it is reading satellite imagery; otherwise
/// say it could not download.
class NoDataView extends ConsumerWidget {
  const NoDataView({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final pending = message == null && ref.watch(hostingSyncerProvider) != null;
    return TabFrame(
      children: [
        EmptyCard(
          message ?? (pending ? l.firstDataPending : l.noDataYet),
          icon: pending ? Icons.satellite_alt_rounded : Icons.cloud_off_rounded,
        ),
      ],
    );
  }
}

/// "5:30" from minutes since midnight.
String hhmm(int minutes) => '${minutes ~/ 60}:${(minutes % 60).toString().padLeft(2, '0')}';

/// Bulletin time picker (24-hour, app colors). Returns minutes from midnight, null if dismissed.
Future<int?> pickBriefTime(BuildContext context, int current) async {
  final l = AppLocalizations.of(context);
  final t = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    helpText: l.briefTimeLabel,
    cancelText: l.cancel,
    confirmText: l.ok,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(primary: AppColors.lime, onPrimary: AppColors.onLime),
        ),
        child: child!,
      ),
    ),
  );
  return t == null ? null : t.hour * 60 + t.minute;
}
