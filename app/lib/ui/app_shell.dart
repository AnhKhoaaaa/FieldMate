import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/providers.dart';
import '../domain/decision.dart';
import '../l10n/app_localizations.dart';
import 'format.dart';
import 'demo_bar.dart';
import 'navigation.dart';
import 'open_target.dart';
import 'tabs/flow_tab.dart';
import 'tabs/soil_tab.dart';
import 'tabs/status_tab.dart';
import 'tabs/today_tab.dart';
import 'theme/tokens.dart';
import 'widgets/glass.dart';
import 'widgets/line_icons.dart';
import 'widgets/responsive.dart';

/// Main shell: background image, 4 tabs, floating pill-shaped navigation bar (design doc §7).
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _backgrounds = {
    ShellTab.today: 'assets/images/nen-tren-cao.webp',
    ShellTab.flow: 'assets/images/nen-ngang.webp',
    ShellTab.status: 'assets/images/nen-ngang.webp',
    ShellTab.soil: null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tab = ref.watch(shellTabProvider);
    final demo = ref.watch(demoModeProvider);
    final media = MediaQuery.of(context);
    // Tapping a notification or widget opens the right screen (§7.1).
    return OpenTargetListener(
      child: Scaffold(
      backgroundColor: AppColors.bgBottom,
      extendBody: true,
      body: AppBackground(
        asset: _backgrounds[tab],
        // Wide screens (web on laptops): tabs, demo bar and navigation stay in a centered column over the full background.
        child: ContentWidth(
          child: Stack(
          children: [
            Positioned.fill(
              // Demo mode: reserve space for the demo bar at the top so it covers no card.
              child: MediaQuery(
                data: demo ? media.copyWith(padding: media.padding.copyWith(top: media.padding.top + demoBarReserve)) : media,
                child: IndexedStack(index: tab.index, children: const [TodayTab(), FlowTab(), StatusTab(), SoilTab()]),
              ),
            ),
            // Dim strip under the status bar: scrolled content does not overlap the clock and battery.
            // Not needed where there is no status bar (web).
            if (media.padding.top > 0)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: MediaQuery.paddingOf(context).top + 16,
              child: const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xCC151B0C), Color(0x00151B0C)],
                    ),
                  ),
                ),
              ),
            ),
            // Demo mode: the demo bar sits at the top, right under the status bar. At the bottom it would cover the task
            // card, which is exactly what viewers need to see while paused on an event.
            if (demo)
              Positioned(
                left: AppSpace.gutter,
                right: AppSpace.gutter,
                top: media.padding.top + 4,
                child: const DemoBar(),
              ),
            const Positioned(
              left: AppSpace.gutter,
              right: AppSpace.gutter,
              bottom: 0,
              child: SafeArea(top: false, child: _NavBar()),
            ),
          ],
          ),
        ),
      ),
      ),
    );
  }
}

class _NavBar extends ConsumerWidget {
  const _NavBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final tab = ref.watch(shellTabProvider);
    final result = ref.watch(todayResultProvider).value;
    final decisionOpen = result?.decision != null;
    final pending = result?.decisionPending ?? false;
    Widget item(ShellTab t, Widget Function(Color color) icon, String label, {bool dot = false}) => Expanded(
      child: _NavItem(
        icon: icon,
        label: label,
        selected: tab == t,
        dot: dot,
        onTap: () => ref.read(shellTabProvider.notifier).go(t),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SizedBox(
        height: 76,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            FrostedGlass(
              radius: 36,
              child: SizedBox(
                height: 68,
                child: Row(
                  children: [
                    // Today keeps the Material icon; the other 3 tabs use icons from the HTML demo.
                    item(ShellTab.today, (c) => Icon(Icons.home_rounded, color: c, size: 26), l.tabToday),
                    item(ShellTab.flow, (c) => LineIcon(LineIconKind.flow, color: c, size: 26), l.tabFlow, dot: pending),
                    const SizedBox(width: 72),
                    item(ShellTab.status, (c) => LineIcon(LineIconKind.chart, color: c, size: 26), l.tabStatusShort),
                    item(ShellTab.soil, (c) => LineIcon(LineIconKind.soil, color: c, size: 26), l.tabSoil),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 0,
              child: _CenterButton(
                enabled: decisionOpen,
                tooltip: l.planTitle,
                onTap: () {
                  if (decisionOpen) {
                    openPlan(context);
                    return;
                  }
                  final data = result?.indices;
                  final catalog = ref.read(catalogProvider).value;
                  final m = milestoneFor(data?.season, leadDays: catalog?.decisionLeadDays ?? 21);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(m == null ? l.decisionUnknown : l.decisionNotYet(dm(m.opensOn)))));
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.icon, required this.label, required this.selected, required this.onTap, this.dot = false});

  final Widget Function(Color color) icon;
  final String label;
  final bool selected;
  final bool dot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.text : AppColors.textMuted;
    return Semantics(
      selected: selected,
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 36,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                icon(color),
                if (dot)
                  Positioned(
                    right: -3,
                    top: -2,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: const BoxDecoration(color: AppColors.lime, shape: BoxShape.circle),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(color: color, fontWeight: selected ? FontWeight.w600 : FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// Round lime button in the middle (like the reference design's scan button): opens the 3 plans. Faded before the milestone.
class _CenterButton extends StatelessWidget {
  const _CenterButton({required this.enabled, required this.onTap, required this.tooltip});

  final bool enabled;
  final VoidCallback onTap;
  final String tooltip;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Material(
        color: AppColors.lime,
        shape: const CircleBorder(side: BorderSide(color: Color(0x33000000), width: 4)),
        elevation: 0,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          // The middle button keeps Material's fork icon (bold, easy to see on lime).
          child: const SizedBox(width: 60, height: 60, child: Icon(Icons.call_split_rounded, color: AppColors.onLime, size: 28)),
        ),
      ),
    ),
  );
}
