import 'plan_options.dart';

/// Where the 3 plans come from. Only code since the team decision of 14/11/2026 (no LLM): the transition table opens
/// the branches, the rotation score ranks them, the knowledge base gives the wording (domain/rotation_engine.dart).
enum PlanSource { engine }

/// The 3 plans shown on the plan screen. [plan] is null when there is not enough data to build them.
class ComposeResult {
  const ComposeResult({this.plan, this.source = PlanSource.engine});

  final PlanOptions? plan;
  final PlanSource source;
}
