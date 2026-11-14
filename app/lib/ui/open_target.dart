import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/open_request.dart';
import 'navigation.dart';

/// Placed in the 4-tab shell: when a screen-open request arrives (including one from while the app was closed),
/// close open screens, then open that screen.
class OpenTargetListener extends ConsumerStatefulWidget {
  const OpenTargetListener({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OpenTargetListener> createState() => _OpenTargetListenerState();
}

class _OpenTargetListenerState extends ConsumerState<OpenTargetListener> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(openRequestProvider, (_, target) {
      if (target == null) return;
      // Open after the current frame: right after launch the Navigator is not built yet.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(openRequestProvider.notifier).clear();
        _open(target);
      });
    }, fireImmediately: true);
  }

  void _open(OpenTarget t) {
    Navigator.of(context).popUntil((r) => r.isFirst);
    switch (t.kind) {
      case TargetKind.task:
        ref.read(shellTabProvider.notifier).go(ShellTab.today);
        openTaskById(context, t.id!);
      case TargetKind.disease:
        ref.read(shellTabProvider.notifier).go(ShellTab.today);
        openDiseaseById(context, t.id!);
      case TargetKind.plan:
        openPlan(context);
      case TargetKind.flow:
        ref.read(shellTabProvider.notifier).go(ShellTab.flow);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
