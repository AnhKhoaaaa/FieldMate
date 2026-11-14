import 'dart:convert';
import 'dart:io';

import 'package:app/ai/ai_client.dart';
import 'package:app/ai/gemini_client.dart';
import 'package:app/ai/plan_composer.dart';
import 'package:app/ai/plan_validator.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/decision.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
final _data = DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'));
final _plan = File('../contracts/plan-options.example.json').readAsStringSync();
final _prompt = File('assets/ai/soan-3-cach-lam.txt').readAsStringSync();

PlanRequest _request() => PlanRequest(
      fieldId: 'thua-mau',
      decisionDate: DateTime(2026, 11, 10),
      currentCrop: 'lua',
      currentHarvest: DateTime(2026, 11, 30),
      data: _data,
      branches: checkBranches(_catalog, _data, 'lua'),
      catalog: _catalog,
    );

/// Gemini-style response: text is in candidates[0].content.parts[].text.
http.Response _reply(String text) => http.Response.bytes(
    utf8.encode(jsonEncode({
      'candidates': [
        {
          'content': {
            'role': 'model',
            'parts': [
              {'text': text},
            ],
          },
          'finishReason': 'STOP',
        },
      ],
    })),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'});

GeminiAiClient _client(http.Client c) => GeminiAiClient(
    apiKey: 'khoa-thu', model: 'gemini-2.5-flash', systemPrompt: _prompt, client: c, retryDelays: const [Duration.zero, Duration.zero]);

void main() {
  test('prompt đóng gói trong app khớp bản gốc trong ai/prompts/', () {
    final md = File('../ai/prompts/soan-3-cach-lam.md').readAsStringSync();
    final start = md.indexOf('## Lời dặn hệ thống\n') + '## Lời dặn hệ thống\n'.length;
    final end = md.indexOf('\n---\n', start);
    expect(_prompt.trim(), md.substring(start, end).trim());
  });

  test('dữ kiện gửi AI ghi rõ số đã đo tới ngày nào; chỉ số theo khoảng có "N ngày qua"', () {
    final j = _request().toJson();
    expect(j['data_as_of'], '2026-09-30');
    final rain = (j['indices'] as Map)['rain_10d'] as Map;
    expect(rain['period'], '10 ngày qua, tính tới 2026-09-30');
    expect(((j['indices'] as Map)['gdd'] as Map).containsKey('period'), isFalse);
    expect(_prompt, contains('không viết "10 ngày tới mưa 12 mm"'));
  });

  test('gửi đúng địa chỉ, khóa trong header, prompt hệ thống, dữ kiện dạng JSON, yêu cầu trả JSON', () async {
    late http.Request sent;
    final client = _client(MockClient((req) async {
      sent = req;
      return _reply(_plan);
    }));
    final out = await client.composePlan(_request());

    expect(sent.url.toString(),
        'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent');
    expect(sent.headers['x-goog-api-key'], 'khoa-thu');
    expect(sent.url.queryParameters, isNot(contains('key')));
    final body = jsonDecode(sent.body) as Map<String, dynamic>;
    expect(body['systemInstruction']['parts'][0]['text'], _prompt);
    final input = jsonDecode(body['contents'][0]['parts'][0]['text'] as String) as Map<String, dynamic>;
    expect(input['current_crop'], 'lua');
    expect(input, isNot(contains('fix_these')));
    expect(body['generationConfig']['responseMimeType'], 'application/json');
    expect(out, _plan);
  });

  test('lần soạn lại gửi kèm danh sách vi phạm', () async {
    late Map<String, dynamic> input;
    final client = _client(MockClient((req) async {
      final body = jsonDecode(req.body) as Map<String, dynamic>;
      input = jsonDecode(body['contents'][0]['parts'][0]['text'] as String) as Map<String, dynamic>;
      return _reply(_plan);
    }));
    await client.composePlan(_request(), fixThese: const [Violation(PlanRule.optionAIsCurrent, 'Cách A phải là lúa', optionKey: 'A')]);
    expect(input['fix_these'], ['[optionAIsCurrent A] Cách A phải là lúa']);
  });

  group('lỗi thoáng qua thì thử lại', () {
    test('503 rồi 200: thử lại và thành công', () async {
      var calls = 0;
      final out = await _client(MockClient((_) async => ++calls == 1 ? http.Response('{}', 503) : _reply(_plan)))
          .composePlan(_request());
      expect(calls, 2);
      expect(out, _plan);
    });

    test('503 mãi: thử 3 lần rồi báo lỗi', () async {
      var calls = 0;
      final e = await _client(MockClient((_) async {
        calls++;
        return http.Response('{}', 503);
      })).composePlan(_request()).then<Object?>((_) => null, onError: (Object e) => e);
      expect(calls, 3);
      expect('$e', contains('HTTP 503'));
    });

    test('400 (lỗi yêu cầu) thì không thử lại', () async {
      var calls = 0;
      await _client(MockClient((_) async {
        calls++;
        return http.Response('{}', 400);
      })).composePlan(_request()).then<Object?>((_) => null, onError: (Object e) => e);
      expect(calls, 1);
    });
  });

  group('lỗi thì ném AiClientException', () {
    Future<Object?> errorOf(http.Response r) async {
      try {
        await _client(MockClient((_) async => r)).composePlan(_request());
        return null;
      } catch (e) {
        return e;
      }
    }

    test('model đã ngừng (404)', () async {
      final e = await errorOf(http.Response('{"error":{"code":404,"message":"no longer available"}}', 404));
      expect(e, isA<AiClientException>());
      expect('$e', contains('HTTP 404'));
    });

    test('bị chặn, không có kết quả', () async {
      final e = await errorOf(http.Response('{"promptFeedback":{"blockReason":"SAFETY"}}', 200));
      expect('$e', contains('bị chặn: SAFETY'));
    });

    test('trả rỗng', () async {
      final e = await errorOf(http.Response(
          '{"candidates":[{"content":{"parts":[]},"finishReason":"MAX_TOKENS"}]}', 200));
      expect('$e', contains('MAX_TOKENS'));
    });

    test('mất mạng', () async {
      final e = await _client(MockClient((_) async => throw http.ClientException('mất sóng')))
          .composePlan(_request())
          .then<Object?>((_) => null, onError: (Object e) => e);
      expect('$e', contains('lỗi mạng'));
    });
  });

  group('sửa lỗi trình bày của AI', () {
    final g = {'man', 'am'};
    test('bỏ backtick quanh chỗ gạch chân hợp lệ', () {
      expect(tidyAiText('Dự báo `[[man|độ mặn]]` thấp.', g), 'Dự báo [[man|độ mặn]] thấp.');
    });
    test('gạch chân sai chỗ thì giữ chữ, bỏ ký hiệu', () {
      expect(tidyAiText('mưa [[rain_10d|12 mm]]', g), 'mưa 12 mm');
    });
    test('0.6 thành 0,6; hàng nghìn và ngày tháng giữ nguyên', () {
      expect(tidyAiText('mặn 0.6 phần ngàn, lời 1.500.000 đồng, mưa 12.5 mm', g),
          'mặn 0,6 phần ngàn, lời 1.500.000 đồng, mưa 12,5 mm');
      expect(tidyAiText('"sow": "2026-12-03"', g), '"sow": "2026-12-03"');
    });
  });

  group('đi cùng bộ ghép 3 cách làm', () {
    Future<ComposeResult> compose(http.Client c) => PlanComposer(client: _client(c))
        .compose(catalog: _catalog, data: _data, currentCrop: 'lua', decisionDate: DateTime(2026, 11, 10));

    test('Gemini trả kết quả đạt 6 luật: dùng luôn', () async {
      final r = await compose(MockClient((_) async => _reply(_plan)));
      expect(r.source, PlanSource.ai);
    });

    test('gạch chân sai chỗ thì bỏ ký hiệu, không bắt soạn lại', () async {
      final bad = _plan.replaceFirst('10 ngày qua mưa 12 mm', '10 ngày qua mưa [[rain_10d|12 mm]]');
      expect(bad, isNot(_plan));
      final r = await compose(MockClient((_) async => _reply(bad)));
      expect(r.source, PlanSource.ai);
      expect(r.plan!.options[1].evidence.first.text, startsWith('10 ngày qua mưa 12 mm'));
    });

    test('Gemini 2.5 đã ngừng (404): app không đổ, dùng mẫu câu cố định', () async {
      final r = await compose(MockClient((_) async => http.Response('{}', 404)));
      expect(r.source, PlanSource.template);
      expect(r.aiError, isA<AiClientException>());
    });
  });
}
