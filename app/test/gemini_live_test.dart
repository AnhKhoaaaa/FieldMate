// Runs against the REAL Gemini (uses API quota). Skips itself without a key, so a plain `flutter test`
// does not call the API. To run (in app/, with a .env per .env.example):
//   flutter test test/gemini_live_test.dart --dart-define-from-file=.env
import 'dart:convert';
import 'dart:io';

import 'package:app/ai/gemini_client.dart';
import 'package:app/ai/plan_composer.dart';
import 'package:app/ai/plan_options.dart';
import 'package:app/data/models.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';

const _key = String.fromEnvironment('AI_API_KEY');
const _model = String.fromEnvironment('AI_MODEL', defaultValue: 'gemini-2.5-flash');

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  test('Gemini thật soạn 3 cách làm cho dữ liệu mẫu', () async {
    final catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
    final data = DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'));
    final client = GeminiAiClient(
      apiKey: _key,
      model: _model,
      systemPrompt: File('assets/ai/soan-3-cach-lam.txt').readAsStringSync(),
      timeout: const Duration(seconds: 120),
    );
    final r = await PlanComposer(client: client)
        .compose(catalog: catalog, data: data, currentCrop: 'lua', decisionDate: DateTime(2026, 11, 10));

    // Print the result for the person running it; never print the key.
    stdout.writeln('model: $_model');
    stdout.writeln('nguồn kết quả: ${r.source?.name}  (ai = Gemini đạt 6 luật)');
    stdout.writeln('số lần gọi Gemini: ${r.aiAttempts}');
    if (r.aiError != null) stdout.writeln('lỗi gọi Gemini: ${r.aiError}');
    for (var i = 0; i < r.rejected.length; i++) {
      stdout.writeln('lần ${i + 1} bị loại:');
      for (final v in r.rejected[i]) {
        stdout.writeln('  - $v');
      }
    }
    for (final o in r.plan?.options ?? const <PlanOption>[]) {
      stdout.writeln('\n${o.key}. ${o.title}  (${o.crop}, gieo ${o.calendar?.sow.toIso8601String().substring(0, 10)})');
      for (final e in o.evidence) {
        stdout.writeln('   • ${e.text}  [${e.index}]');
      }
      stdout.writeln('   Chắc cỡ nào: ${o.confidence.level.name} (${o.confidence.reason})');
    }
    expect(r.plan, isNotNull);
  }, skip: _key.isEmpty ? 'chưa có AI_API_KEY (chạy với --dart-define-from-file=.env)' : false, timeout: const Timeout(Duration(minutes: 8)));
}
