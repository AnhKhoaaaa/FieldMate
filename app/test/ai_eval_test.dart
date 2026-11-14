import 'dart:convert';
import 'dart:io';

import 'package:app/ai/plan_options.dart';
import 'package:app/ai/plan_validator.dart';
import 'package:app/data/models.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

// Runs every case in ai/eval/: take the base file, apply "sua" edits, and the validator must catch exactly "phai_bat".
// Add real AI answers to ai/eval/ to re-test whenever the prompt or model changes.

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
final _data = DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'));

/// Edit by path like "options/1/evidence/0": set "value", or "delete": true to remove.
void _apply(Object root, Map patch) {
  final parts = (patch['path'] as String).split('/');
  Object node = root;
  for (final p in parts.take(parts.length - 1)) {
    node = node is List ? node[int.parse(p)] as Object : (node as Map)[p] as Object;
  }
  final last = parts.last;
  if (patch['delete'] == true) {
    node is List ? node.removeAt(int.parse(last)) : (node as Map).remove(last);
  } else {
    node is List ? node[int.parse(last)] = patch['value'] : (node as Map)[last] = patch['value'];
  }
}

void main() {
  final files = Directory('../ai/eval').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  test('có ca kiểm thử cho mỗi luật', () {
    final covered = {
      for (final f in files) ...(_json(f.path)['phai_bat'] as List).cast<String>(),
    };
    expect(covered, containsAll(PlanRule.values.map((r) => r.name)));
  });

  for (final f in files) {
    final c = _json(f.path);
    test('${f.uri.pathSegments.last}: ${c['mo_ta']}', () {
      final plan = _json('../${c['goc']}');
      for (final p in (c['sua'] as List? ?? const [])) {
        _apply(plan, p as Map);
      }
      final got = validatePlan(PlanOptions.fromJson(plan), catalog: _catalog, data: _data, currentCrop: 'lua')
          .map((v) => v.rule.name)
          .toSet();
      final expected = (c['phai_bat'] as List).cast<String>().toSet();
      if (expected.isEmpty) {
        expect(got, isEmpty);
      } else {
        expect(got, containsAll(expected));
      }
    });
  }
}
