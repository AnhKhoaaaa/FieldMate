// Language switch (knowledge/english.dart): every sentence the app shows from the knowledge base and the indices files
// has an English version, with the same {slots} and term marks, and a few lines read as expected.
import 'dart:convert';
import 'dart:io';

import 'package:app/knowledge/english.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _vietnamese = RegExp(r'[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);

EnglishText _english() {
  final j = _json('assets/knowledge/translations_en.json');
  return EnglishText(
    phrases: {for (final e in (j['phrases'] as Map).entries) e.key.toString(): e.value.toString()},
    templates: [for (final t in j['data_templates'] as List) (vi: t['vi'].toString(), en: t['en'].toString())],
  );
}

/// Vietnamese sentences of a JSON tree, skipping keys that are notes, sources or matched by code.
Iterable<String> _sentences(Object? o, {Set<String>? only}) sync* {
  const skip = {'source', 'sources', 'note', 'status', 'seasons', 'banned_terms', 'unverified'};
  if (o is String) {
    if (only == null && _vietnamese.hasMatch(o)) yield o;
  } else if (o is Map) {
    for (final e in o.entries) {
      final k = e.key.toString();
      if (skip.contains(k) || k.startsWith('_')) continue;
      if (only != null && only.contains(k) && e.value is String) {
        if (_vietnamese.hasMatch(e.value as String)) yield e.value as String;
      } else {
        yield* _sentences(e.value, only: only);
      }
    }
  } else if (o is List) {
    for (final v in o) {
      yield* _sentences(v, only: only);
    }
  }
}

void main() {
  final en = _english();

  test('mọi câu của kho tri thức có bản tiếng Anh, giữ nguyên chỗ điền số và mã thuật ngữ', () {
    final catalog = _sentences(_json('assets/knowledge/catalog.json')).toSet();
    final rules = _sentences(
      _json('assets/knowledge/action_rules.json')['rules_table'],
      only: {'farmer_title', 'farmer_reason', 'farmer_action', 'field_check', 'label', 'short'},
    ).toSet();
    final missing = [...catalog, ...rules].where((s) => !en.phrases.containsKey(s)).toList();
    expect(missing, isEmpty, reason: 'Thêm bản tiếng Anh vào assets/knowledge/translations_en.json:\n${missing.join('\n')}');
    for (final MapEntry(key: vi, value: text) in en.phrases.entries) {
      List<String> marks(String s) => [...RegExp(r'\{[^}]+\}|\[\[[a-z0-9_]+\|').allMatches(s).map((m) => m.group(0)!)]..sort();
      expect(marks(text), marks(vi), reason: vi);
    }
  });

  test('mọi câu lý do trong gói demo và file mẫu đọc được bằng tiếng Anh', () {
    final files = [
      ...Directory('assets/demo/fields').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json')),
      File('assets/sample/daily-indices.example.json'),
    ];
    final left = <String>{};
    for (final f in files) {
      for (final s in _sentences(jsonDecode(f.readAsStringSync()))) {
        final t = en.data(s);
        if (_vietnamese.hasMatch(t.replaceAll('Tết', ''))) left.add(t);
      }
    }
    expect(left, isEmpty, reason: left.join('\n'));
  });

  test('câu dữ liệu dịch từng vế, giữ số và đổi dấu thập phân', () {
    expect(
      en.data('thửa 0,27 ha, nhỏ hơn 0,5 ha nên lấy số của cả cụm ruộng xung quanh'),
      'plot of 0.27 ha, smaller than 0.5 ha, so figures are taken from the surrounding field cluster',
    );
    expect(
      en.data('ảnh vệ tinh trời quang ngày 16/9/2019; chưa có ảnh cùng lúc các năm trước để so'),
      'clear-sky satellite image of 16/9/2019; no image from the same time in past years to compare',
    );
    expect(en.data('câu chưa có bản dịch'), 'câu chưa có bản dịch');
  });

  test('chữ để code so khớp (vụ hay gặp bệnh) giữ tiếng Việt', () {
    final c = en.translateJson(_json('assets/knowledge/catalog.json')) as Map<String, dynamic>;
    final blast = (c['diseases'] as Map)['dao_on'] as Map;
    expect(blast['name'], 'Blast');
    expect((blast['seasons'] as List?)?.every((s) => !(s as String).contains('Winter')) ?? true, isTrue);
  });
}
