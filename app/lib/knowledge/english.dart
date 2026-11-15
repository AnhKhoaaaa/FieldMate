import 'dart:convert';

import 'package:flutter/services.dart';

/// English text for the language switch: the knowledge base and the indices files are written in Vietnamese, and
/// `assets/knowledge/translations_en.json` gives the English for each sentence. Layout, numbers and rules stay the
/// same; only the words change.
///
/// - `phrases`: exact Vietnamese sentence → English (catalog, action rule table). `{slots}` and `[[term|text]]` marks
///   are kept as they are, so the code fills the same numbers.
/// - `data_templates`: clauses of the pipeline's reason lines, numbers written as `#` in Vietnamese and `{0}`, `{1}`…
///   in English. Reason lines are clauses joined by "; ", translated one by one.
class EnglishText {
  EnglishText({this.phrases = const {}, List<({String vi, String en})> templates = const []})
      : _templates = [
          for (final t in templates)
            (RegExp('^${RegExp.escape(t.vi).replaceAll('#', _number)}\$'), t.en),
        ];

  static const _number = r'(\d+(?:[.,/]\d+)*)';

  /// Keys whose text the code matches against the indices file (e.g. disease `seasons` against the season name):
  /// left in Vietnamese so the matching still works.
  static const _keepKeys = {'seasons', 'banned_terms', 'source', 'sources', 'note', 'status'};

  final Map<String, String> phrases;
  final List<(RegExp, String)> _templates;

  static Future<EnglishText> load(AssetBundle bundle, {String path = 'assets/knowledge/translations_en.json'}) async {
    final j = jsonDecode(await bundle.loadString(path)) as Map<String, dynamic>;
    return EnglishText(
      phrases: {for (final e in (j['phrases'] as Map? ?? const {}).entries) e.key.toString(): e.value.toString()},
      templates: [
        for (final t in (j['data_templates'] as List? ?? const []))
          if (t is Map) (vi: t['vi'].toString(), en: t['en'].toString()),
      ],
    );
  }

  /// A copy of a knowledge-base JSON tree with every sentence that has an English version replaced.
  Object? translateJson(Object? json, [String? key]) => switch (json) {
        String s when !_keepKeys.contains(key) => phrases[s] ?? s,
        Map m => <String, dynamic>{
            for (final e in m.entries)
              e.key.toString(): _keepKeys.contains(e.key) ? e.value : translateJson(e.value, e.key.toString()),
          },
        List l => <dynamic>[for (final v in l) translateJson(v, key)],
        _ => json,
      };

  /// English of a line from the indices file: each "; " clause by exact phrase, then by template with its numbers.
  /// A clause with no English stays as it is.
  String data(String s) => s.isEmpty ? s : s.split('; ').map(_clause).join('; ');

  String _clause(String c) {
    if (phrases[c] case final en?) return en;
    for (final (re, en) in _templates) {
      final m = re.firstMatch(c);
      if (m == null) continue;
      return en.replaceAllMapped(RegExp(r'\{(\d+)\}'), (x) => _englishNumber(m.group(int.parse(x.group(1)!) + 1) ?? ''));
    }
    return c;
  }

  /// Decimal comma to point ("0,27" → "0.27"); dates and ranges ("16/9/2019") stay.
  static String _englishNumber(String n) => RegExp(r'^\d+,\d+$').hasMatch(n) ? n.replaceAll(',', '.') : n;
}

/// English text in use while the app is in English; null in Vietnamese. Set when the catalog loads for the locale
/// (app/providers.dart), read where indices-file text is shown ([dataText]).
EnglishText? activeEnglish;

/// Text from the indices file in the app language.
String dataText(String s) => activeEnglish?.data(s) ?? s;
