import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Screen to open when a notification or a widget area is tapped (§7.1: one tap gets you there).
enum TargetKind { task, disease, plan, flow }

class OpenTarget {
  const OpenTarget(this.kind, [this.id]);

  final TargetKind kind;

  /// Task code or disease code; null for the 3-plans screen and the season map.
  final String? id;

  @override
  bool operator ==(Object other) => other is OpenTarget && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'OpenTarget($kind, $id)';
}

/// Parses the screen name sent by a notification or widget: `viec:<code>`, `benh:<code>`, `moc`, `tien_do`.
/// Returns null if unknown (the app opens normally).
OpenTarget? parseOpenTarget(String? s) {
  if (s == null) return null;
  final v = s.trim();
  if (v == 'moc') return const OpenTarget(TargetKind.plan);
  if (v == 'tien_do') return const OpenTarget(TargetKind.flow);
  final i = v.indexOf(':');
  if (i <= 0 || i == v.length - 1) return null;
  final id = v.substring(i + 1);
  return switch (v.substring(0, i)) {
    'viec' => OpenTarget(TargetKind.task, id),
    'benh' => OpenTarget(TargetKind.disease, id),
    _ => null,
  };
}

/// URI the widget sends when tapped: `trolymuavu://mo?man=viec:cho_nuoc`.
OpenTarget? openTargetFromUri(Uri? uri) =>
    uri == null || uri.host != 'mo' ? null : parseOpenTarget(uri.queryParameters['man']);

/// Pending screen-open request. Notifications and the widget put it here; the 4-tab shell reads it and opens.
class OpenRequest extends Notifier<OpenTarget?> {
  @override
  OpenTarget? build() => null;

  void request(OpenTarget? target) {
    if (target != null) state = target;
  }

  void clear() => state = null;
}

final openRequestProvider = NotifierProvider<OpenRequest, OpenTarget?>(OpenRequest.new);
