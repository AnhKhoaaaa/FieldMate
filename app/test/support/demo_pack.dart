import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

// Shared by demo-mode tests. flutter test runs in app/, so paths start there.

/// Small in-memory demo pack, read like assets.
class MapBundle extends AssetBundle {
  MapBundle(this.files);

  final Map<String, String> files;

  String _get(String key) => files[key] ?? (throw StateError('không có asset $key'));

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(Uint8List.fromList(utf8.encode(_get(key))));

  @override
  Future<String> loadString(String key, {bool cache = true}) async => _get(key);

  @override
  Future<T> loadStructuredData<T>(String key, Future<T> Function(String value) parser) async => parser(_get(key));
}

Map<String, dynamic> sampleJson() =>
    jsonDecode(File('assets/sample/daily-indices.example.json').readAsStringSync()) as Map<String, dynamic>;

/// 4-day pack 1–4/10/2026: day 2 missing, day 4 for the wrong field.
MapBundle smallPack() {
  String day(String date, {String field = 'thua-mau'}) => jsonEncode(sampleJson()
    ..['date'] = date
    ..['field_id'] = field);
  return MapBundle({
    'assets/demo/manifest.json': jsonEncode({
      'schema_version': '0.1.0',
      'daily_schema_version': '0.1.0',
      'field_id': 'thua-mau',
      'start': '2026-10-01',
      'end': '2026-10-04',
      'days': 4,
      'path': 'fields/thua-mau/<YYYY-MM-DD>.json',
      'data_source': 'synthetic',
      'seasons': [],
      'forecast_substitutes': [],
    }),
    'assets/demo/fields/thua-mau/2026-10-01.json': day('2026-10-01'),
    'assets/demo/fields/thua-mau/2026-10-03.json': day('2026-10-03'),
    'assets/demo/fields/thua-mau/2026-10-04.json': day('2026-10-04', field: 'thua-khac'),
  });
}

/// Demo pack built from the sample file, one file per element of [days]. [edit] edits each day's JSON.
MapBundle packOf(List<DateTime> days, {void Function(DateTime day, Map<String, dynamic> json)? edit}) {
  String iso(DateTime d) => d.toIso8601String().substring(0, 10);
  final files = <String, String>{
    'assets/demo/manifest.json': jsonEncode({
      'schema_version': '0.1.0',
      'daily_schema_version': '0.1.0',
      'field_id': 'thua-mau',
      'start': iso(days.first),
      'end': iso(days.last),
      'days': days.length,
      'path': 'fields/thua-mau/<YYYY-MM-DD>.json',
      'data_source': 'synthetic',
      'seasons': [],
      'forecast_substitutes': [],
    }),
  };
  for (final d in days) {
    final j = sampleJson()..['date'] = iso(d);
    edit?.call(d, j);
    files['assets/demo/fields/thua-mau/${iso(d)}.json'] = jsonEncode(j);
  }
  return MapBundle(files);
}
