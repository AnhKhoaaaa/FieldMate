import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'ai_client.dart';
import 'plan_validator.dart';

/// Error while calling Gemini: offline, bad key, blocked, empty response. PlanComposer catches it
/// and falls back to the stored result or fixed sentence templates (§4.4).
class AiClientException implements Exception {
  const AiClientException(this.message);

  final String message;

  @override
  String toString() => 'AiClientException: $message';
}

/// Calls the Gemini API to write the 3 plans.
///
/// Request: POST `<base>/v1beta/models/<model>:generateContent`, key in the
/// `x-goog-api-key` header. Read the result from `candidates[0].content.parts[].text`.
/// [unverified against the docs page: it did not load at the time of writing; this shape comes from
/// examples quoted in search results. The first run with a real key confirms it.]
class GeminiAiClient implements AiClient {
  GeminiAiClient({
    required this.apiKey,
    required this.model,
    required this.systemPrompt,
    http.Client? client,
    this.baseUrl = 'https://generativelanguage.googleapis.com',
    this.timeout = const Duration(seconds: 60),
    this.retryDelays = const [Duration(seconds: 2), Duration(seconds: 5)],
  }) : _client = client ?? http.Client();

  final String apiKey;

  /// Model id from AI Studio, e.g. a currently recommended Gemini Flash model.
  final String model;
  final String systemPrompt;
  final String baseUrl;
  final Duration timeout;

  /// On transient errors (429, 5xx, timeout) wait and retry, once per element.
  /// This retries the same request; it is different from "redraft" when the validator rejects.
  final List<Duration> retryDelays;
  final http.Client _client;

  Uri get endpoint => Uri.parse('$baseUrl/v1beta/models/$model:generateContent');

  @override
  Future<String> composePlan(PlanRequest request, {List<Violation> fixThese = const []}) async {
    final input = {
      ...request.toJson(),
      if (fixThese.isNotEmpty) 'fix_these': [for (final v in fixThese) v.toString()],
    };
    final body = {
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt},
        ],
      },
      'contents': [
        {
          'role': 'user',
          'parts': [
            {'text': jsonEncode(input)},
          ],
        },
      ],
      // Only ask for JSON. Structure and the 6 rules are checked by the app's validator (plan_validator.dart),
      // so the schema-enforcing field is not used until its field names are verified [unverified].
      'generationConfig': {'responseMimeType': 'application/json'},
    };

    late http.Response res;
    for (var attempt = 0;; attempt++) {
      final canRetry = attempt < retryDelays.length;
      try {
        res = await _client
            .post(
              endpoint,
              headers: {'content-type': 'application/json', 'x-goog-api-key': apiKey},
              body: jsonEncode(body),
            )
            .timeout(timeout);
      } on TimeoutException {
        if (!canRetry) throw const AiClientException('hết thời gian chờ');
        await Future<void>.delayed(retryDelays[attempt]);
        continue;
      } on http.ClientException catch (e) {
        throw AiClientException('lỗi mạng: ${e.message}');
      }
      final transient = res.statusCode == 429 || res.statusCode >= 500;
      if (!transient || !canRetry) break;
      await Future<void>.delayed(retryDelays[attempt]);
    }
    if (res.statusCode != 200) {
      throw AiClientException('HTTP ${res.statusCode}: ${_short(utf8.decode(res.bodyBytes))}');
    }

    final Object? json;
    try {
      json = jsonDecode(utf8.decode(res.bodyBytes));
    } on FormatException {
      throw const AiClientException('phản hồi không phải JSON');
    }
    final candidates = json is Map ? json['candidates'] : null;
    if (candidates is! List || candidates.isEmpty) {
      final feedback = json is Map ? json['promptFeedback'] : null;
      final block = feedback is Map ? feedback['blockReason'] : null;
      throw AiClientException(block == null ? 'không có kết quả' : 'bị chặn: $block');
    }
    final first = candidates.first as Map;
    final parts = (first['content'] as Map?)?['parts'];
    final text = parts is List
        ? parts.whereType<Map>().map((p) => p['text']).whereType<String>().join()
        : '';
    if (text.trim().isEmpty) {
      throw AiClientException('trả rỗng (finishReason: ${first['finishReason']})');
    }
    return text;
  }
}

String _short(String s) => s.length > 300 ? '${s.substring(0, 300)}…' : s;
