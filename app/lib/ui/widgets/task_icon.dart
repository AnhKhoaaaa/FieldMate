import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// Picture icon per task kind (N2, §15.1): one glance tells which task.
/// The kind is in the task template's `icon` field in the knowledge base; unknown kinds use the generic icon.
IconData taskIconData(String? kind) => switch (kind) {
  'nuoc' => Icons.water_drop_rounded,
  'nuoc_ngot' => Icons.water_rounded,
  'bon_phan' => Icons.compost_rounded,
  'phun' => Icons.sanitizer_rounded,
  'gat' => Icons.agriculture_rounded,
  'gieo' => Icons.spa_rounded,
  'lam_dat' => Icons.landscape_rounded,
  'tham_dong' => Icons.visibility_rounded,
  _ => Icons.task_alt_rounded,
};

/// Round cell with the task icon, glass background, lime glyph.
class TaskIcon extends StatelessWidget {
  const TaskIcon(this.kind, {super.key, this.size = 40});

  final String? kind;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: AppColors.glassTile, shape: BoxShape.circle),
    child: Icon(taskIconData(kind), size: size * 0.55, color: AppColors.lime),
  );
}
