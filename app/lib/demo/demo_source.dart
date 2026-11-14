import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/hosting_syncer.dart';
import '../data/indices_source.dart';
import '../data/models.dart';

/// Index of the 365-day demo pack (contracts/demo-manifest.schema.json).
class DemoManifest {
  const DemoManifest({
    required this.fieldId,
    required this.start,
    required this.end,
    required this.path,
    required this.dataSource,
    this.note,
  });

  factory DemoManifest.fromJson(Map<String, dynamic> json) => DemoManifest(
        fieldId: json['field_id'] as String,
        start: DateTime.parse(json['start'] as String),
        end: DateTime.parse(json['end'] as String),
        path: json['path'] as String,
        dataSource: json['data_source'] as String,
        note: json['_note'] as String?,
      );

  final String fieldId;
  final DateTime start;
  final DateTime end;

  /// Day file path pattern relative to the pack root, e.g. `fields/thua-mau/<YYYY-MM-DD>.json`.
  final String path;

  /// `synthetic` is fake data, not used for the submission.
  final String dataSource;
  final String? note;

  /// Every day in the pack, from [start] to [end].
  List<DateTime> get days => [
        for (var d = start; !d.isAfter(end); d = DateTime(d.year, d.month, d.day + 1)) d,
      ];

  /// File path for [day], relative to the pack root.
  String fileFor(DateTime day) => path.replaceAll('<YYYY-MM-DD>', _iso(day));
}

/// Indices source reading the demo pack bundled in the app (`assets/demo/`).
///
/// Differs from real mode only in where files come from (hard rule 6): loaded files go through the same
/// check as Hosting downloads, then into [MemoryIndicesSource], which enforces the no-lookahead rule.
/// Loaded lazily on first use, since reading assets is asynchronous.
class DemoIndicesSource implements IndicesSource {
  DemoIndicesSource(this.bundle, {required this.fieldId, this.root = 'assets/demo'});

  final AssetBundle bundle;
  final String fieldId;
  final String root;

  Future<DemoManifest>? _manifest;
  Future<MemoryIndicesSource>? _source;

  Future<DemoManifest> manifest() => _manifest ??= _loadManifest();

  Future<DemoManifest> _loadManifest() async =>
      DemoManifest.fromJson(jsonDecode(await bundle.loadString('$root/manifest.json')) as Map<String, dynamic>);

  Future<MemoryIndicesSource> _load() async {
    final m = await manifest();
    final entries = await Future.wait(
      m.days.map((day) async {
        try {
          final raw = await bundle.loadString('$root/${m.fileFor(day)}', cache: false);
          final d = DailyIndices.fromJson(jsonDecode(raw) as Map<String, dynamic>);
          final reason = rejectReason(d, fieldId: fieldId);
          if (reason != null) {
            debugPrint('[demo] bỏ ${m.fileFor(day)}: $reason');
            return null;
          }
          return d;
        } catch (_) {
          return null; // Pack is missing this day: use the latest earlier version, as when Hosting has nothing new yet.
        }
      }),
    );
    final items = entries.whereType<DailyIndices>().toList();
    return MemoryIndicesSource(items);
  }

  @override
  Future<DailyIndices?> latestAsOf(DateTime day) async => (await (_source ??= _load())).latestAsOf(day);
}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
