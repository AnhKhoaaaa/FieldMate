import 'dart:convert';
import 'dart:io';

import 'package:app/demo/demo_source.dart';
import 'package:app/demo/web_export.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/widget_snapshot.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/demo_pack.dart';

// Export command for the web version (run in app/):
//   flutter test test/web_export_test.dart --dart-define=XUAT_WEB=../web-fallback/data
// Without XUAT_WEB the file-export test is skipped.
const _outDir = String.fromEnvironment('XUAT_WEB');

// Regenerate the contract sample file from the app's exact output (after changing wording in app_vi.arb or the knowledge base):
//   flutter test test/web_export_test.dart --dart-define=XUAT_MAU=true
const _writeExample = bool.fromEnvironment('XUAT_MAU');
const _examplePath = '../contracts/web-snapshot.example.json';

KnowledgeCatalog _catalog() =>
    KnowledgeCatalog.fromJson(jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);
final _l = lookupAppLocalizations(const Locale('vi'));

const _widgetKeys = {
  WidgetKeys.title, WidgetKeys.progress, WidgetKeys.progressText, WidgetKeys.status, WidgetKeys.statusText,
  WidgetKeys.task, WidgetKeys.taskHint, WidgetKeys.actionId, WidgetKeys.actionLabel, WidgetKeys.open,
  WidgetKeys.alert, WidgetKeys.alertOpen, WidgetKeys.alertUrgent, WidgetKeys.updated,
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('ngày 1/10 của file mẫu: đúng chữ của widget và bản tin, và trùng contracts/web-snapshot.example.json', () async {
    final day = DateTime(2026, 10, 1);
    final out = await exportWebSnapshots(
      source: DemoIndicesSource(packOf([day]), fieldId: 'thua-mau'),
      catalog: _catalog(),
      l10n: _l,
    );
    final d = (out['days'] as List).single as Map<String, Object?>;
    final w = d['widget'] as Map<String, Object?>;
    expect(w.keys.toSet(), _widgetKeys);
    expect(w[WidgetKeys.title], 'Lúa · Làm đòng');
    expect(w[WidgetKeys.progressText], 'ngày 35/95');
    expect(w[WidgetKeys.statusText], 'Cần để ý');
    expect(w[WidgetKeys.task], 'Cho nước vào ruộng');
    expect(w[WidgetKeys.actionLabel], 'Bơm hôm nay');
    expect(w[WidgetKeys.updated], 'Cập nhật lúc 5:30');

    final brief = (d['notifications'] as List).first as Map<String, Object?>;
    expect(brief['kind'], 'brief');
    expect(brief['title'], 'Bản tin sáng 1/10 · Cần để ý'); // now = 0:00 on day D, so the bulletin is day D's own
    expect(brief['at'], '2026-10-01T05:30');
    expect(brief['body'], contains('Hôm nay: cho nước vào ruộng.'));
    expect((brief['actions'] as List).map((a) => (a as Map)['label']),
        ['Bơm nước vào hôm nay', 'Chờ triều lên, mở cống lấy nước', 'Không làm lần này']);

    // The contract sample file must be exactly what the app generates, never hand-edited (hard rule 1).
    if (_writeExample) {
      final example = {
        ...out,
        '_note': 'Sinh bằng app/test/web_export_test.dart (XUAT_MAU) từ file chỉ số mẫu ngày 1/10/2026. Không sửa tay.',
      };
      File(_examplePath).writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(example)}\n');
    }
    final example = jsonDecode(File(_examplePath).readAsStringSync()) as Map<String, dynamic>;
    expect(jsonDecode(jsonEncode(d)), (example['days'] as List).single);
    expect(example['schema_version'], webSnapshotVersion);
  });

  test('gói demo trong assets: đủ ngày, đủ khóa, có ngày sự kiện, là dữ liệu thật', () async {
    final src = DemoIndicesSource(rootBundle, fieldId: 'thua-mau');
    final out = await exportWebSnapshots(source: src, catalog: _catalog(), l10n: _l);
    final days = out['days'] as List;
    expect(days, hasLength(366));
    expect((out['start'], out['end'], out['data_source']), ('2019-09-01', '2020-08-31', 'power'));
    expect(out['_note'] ?? '', isNot(contains('Dữ liệu giả')));
    for (final d in days.cast<Map<String, Object?>>()) {
      expect((d['widget'] as Map).keys.toSet(), _widgetKeys, reason: d['date'] as String);
      expect((d['notifications'] as List).length, lessThanOrEqualTo(5));
    }
    expect(out['event_days'] as List, isNotEmpty);

    if (_outDir.isEmpty) return;
    final file = File('$_outDir/snapshots.json')..parent.createSync(recursive: true);
    file.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(out)}\n');
    // ignore: avoid_print
    print('Đã ghi ${file.path}');
  });
}
