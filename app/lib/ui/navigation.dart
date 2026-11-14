import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models.dart';
import '../domain/rules.dart';
import 'screens/disease_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/task_screen.dart';

enum ShellTab { today, flow, status, soil }

/// Currently open tab. Cards in a tab can open another tab (e.g. stat row → Crop Condition).
class ShellTabNotifier extends Notifier<ShellTab> {
  @override
  ShellTab build() => ShellTab.today;

  void go(ShellTab tab) => state = tab;
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, ShellTab>(ShellTabNotifier.new);

Route<void> _route(Widget page) => PageRouteBuilder<void>(
  pageBuilder: (context, animation, secondaryAnimation) => page,
  transitionsBuilder: (context, a, secondaryAnimation, child) => FadeTransition(
    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
    child: SlideTransition(
      position: Tween(begin: const Offset(0, 0.04), end: Offset.zero).animate(CurvedAnimation(parent: a, curve: Curves.easeOut)),
      child: child,
    ),
  ),
);

void openTask(BuildContext context, TaskSuggestion task) => openTaskById(context, task.template.id);

void openTaskById(BuildContext context, String taskId) =>
    Navigator.of(context).push(_route(TaskScreen(taskId: taskId)));

void openDisease(BuildContext context, DiseaseRisk risk) => openDiseaseById(context, risk.disease);

void openDiseaseById(BuildContext context, String diseaseId) =>
    Navigator.of(context).push(_route(DiseaseScreen(diseaseId: diseaseId)));

void openPlan(BuildContext context) => Navigator.of(context).push(_route(const PlanScreen()));
