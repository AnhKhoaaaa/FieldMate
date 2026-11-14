// Locks the app's current output on the real Trà Cú 2019–2020 demo pack.
//
// If an app change (or a merged branch) changes widget text, notifications or event days on
// any day, the test fails with the day and the first changed key. For intended changes, re-export the web version:
//   flutter test test/web_export_test.dart --dart-define=XUAT_WEB=../web-fallback/data
// then commit web-fallback/data/snapshots.json together with the change.
import 'dart:convert';
import 'dart:io';

import 'package:app/demo/demo_source.dart';
import 'package:app/demo/web_export.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _pipelinePack = '../pipeline/demo/goi/tra-cu-2019-2020';
const _webSnapshots = '../web-fallback/data/snapshots.json';

Object? _readJson(String path) => jsonDecode(File(path).readAsStringSync());

/// Path of the first differing key between two JSONs, for a readable failure.
String? firstDiff(Object? a, Object? b, [String path = '']) {
  if (a is Map && b is Map) {
    for (final k in {...a.keys, ...b.keys}) {
      if (!a.containsKey(k) || !b.containsKey(k)) return '$path/$k: chỉ có ở ${a.containsKey(k) ? 'bản mới' : 'bản đã commit'}';
      final d = firstDiff(a[k], b[k], '$path/$k');
      if (d != null) return d;
    }
    return null;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return '$path: dài ${a.length} ≠ ${b.length}';
    for (var i = 0; i < a.length; i++) {
      final d = firstDiff(a[i], b[i], '$path[$i]');
      if (d != null) return d;
    }
    return null;
  }
  return a == b ? null : '${path.isEmpty ? '/' : path}: $a ≠ $b';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('gói demo trong assets trùng gói pipeline đã commit', () {
    final assets = Directory('assets/demo');
    final pack = Directory(_pipelinePack);
    String rel(FileSystemEntity f, Directory root) => f.path.substring(root.path.length + 1).replaceAll(r'\', '/');
    List<String> names(Directory root) =>
        root.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json')).map((f) => rel(f, root)).toList()
          ..sort();

    final assetNames = names(assets);
    expect(assetNames, names(pack), reason: 'danh sách file khác nhau');
    for (final name in assetNames) {
      final d = firstDiff(_readJson('${assets.path}/$name'), _readJson('${pack.path}/$name'));
      expect(d, isNull, reason: '$name: $d');
    }
  });

  test('chữ widget, thông báo và ngày sự kiện của cả 366 ngày trùng bản web đã commit', () async {
    final catalog =
        KnowledgeCatalog.fromJson(jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);
    final out = await exportWebSnapshots(
      source: DemoIndicesSource(rootBundle, fieldId: 'thua-mau'),
      catalog: catalog,
      l10n: lookupAppLocalizations(const Locale('vi')),
    );
    // Round-trip through encoding to compare exactly as written to file (DateTime, ints and doubles).
    final now = jsonDecode(jsonEncode(out)) as Map<String, dynamic>;
    final committed = _readJson(_webSnapshots) as Map<String, dynamic>;

    final nowDays = now['days'] as List, oldDays = committed['days'] as List;
    expect(nowDays.length, oldDays.length);
    for (var i = 0; i < nowDays.length; i++) {
      final d = firstDiff(nowDays[i], oldDays[i]);
      expect(d, isNull, reason: 'ngày ${(oldDays[i] as Map)['date']}: $d');
    }
    expect(firstDiff({...now}..remove('days'), {...committed}..remove('days')), isNull);
  });
}
