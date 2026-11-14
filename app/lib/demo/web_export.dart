import '../data/choice_store.dart';
import '../data/decision_store.dart';
import '../data/task_log.dart';
import '../domain/update_engine.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';
import '../platform/notification_plan.dart';
import '../platform/services.dart';
import '../platform/widget_snapshot.dart';
import 'demo_source.dart';
import 'event_days.dart';

/// schema_version of contracts/web-snapshot.schema.json.
const webSnapshotVersion = '0.1.0';

const _nowRule = 'Thông báo tính với now = 0:00 ngày D; widget ghi giờ cập nhật bằng giờ bản tin ngày D.';

/// Exports a snapshot of each demo pack day (contracts/web-snapshot.schema.json): widget data and notifications. The file in
/// app/test/fixtures/demo_snapshots.json locks the app output for the whole demo year (test/khoa_ket_qua_test.dart).
///
/// Uses the app's own engine: [UpdateEngine.compute] sequentially from the first day (in memory, posting nothing),
/// then [widgetSnapshot] and [planNotifications]. The web only reads and draws, so there is no second engine (hard rule 6).
/// [days] lets tests export a subset; defaults to every day in the manifest.
Future<Map<String, Object?>> exportWebSnapshots({
  required DemoIndicesSource source,
  required KnowledgeCatalog catalog,
  required AppLocalizations l10n,
  Iterable<DateTime>? days,
}) async {
  final m = await source.manifest();
  final list = [...(days ?? m.days)];
  final engine = UpdateEngine(
    source: source,
    catalog: catalog,
    notifications: RecordingNotificationService(),
    widget: RecordingWidgetBridge(),
    choiceStore: MemoryChoiceStore(),
    decisionStore: MemoryDecisionStore(),
    taskLog: MemoryTaskLog(),
  );
  final s = catalog.notifications;
  final out = <Map<String, Object?>>[];
  for (final d in list) {
    final day = DateTime(d.year, d.month, d.day);
    final r = await engine.compute(day);
    out.add({
      'date': _iso(day),
      'status': r.status.name,
      'widget': {
        for (final e in widgetSnapshot(r, catalog, l10n, now: DateTime(day.year, day.month, day.day, s.briefHour, s.briefMinute)).entries)
          if (webWidgetKeys.contains(e.key)) e.key: e.value,
      },
      'notifications': [
        for (final p in planNotifications(r, catalog, l10n, now: day))
          {
            'kind': p.kind.name,
            'title': p.title,
            'body': p.body,
            'actions': [for (final a in p.actions) {'id': a.id, 'label': a.label}],
            'at': p.at == null ? null : '${_iso(p.at!)}T${_two(p.at!.hour)}:${_two(p.at!.minute)}',
            'payload': p.payload,
          },
      ],
    });
  }
  return {
    'schema_version': webSnapshotVersion,
    if (m.note != null) '_note': m.note,
    'field_id': m.fieldId,
    'start': _iso(list.isEmpty ? m.start : list.first),
    'end': _iso(list.isEmpty ? m.end : list.last),
    'data_source': m.dataSource,
    'now_rule': _nowRule,
    'event_days': [
      for (final e in await findEventDays(source: source, catalog: catalog, l10n: l10n, days: list)) _iso(e),
    ],
    'days': out,
  };
}

String _two(int n) => n.toString().padLeft(2, '0');
String _iso(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';
