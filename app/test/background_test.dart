import 'dart:convert';
import 'dart:io';

import 'package:app/core/clock.dart';
import 'package:app/data/hosting_syncer.dart';
import 'package:app/data/indices_cache.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/platform/background.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _catalog = KnowledgeCatalog.fromJson(
    jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);
final _sample = File('assets/sample/daily-indices.example.json').readAsStringSync();

void main() {
  late MemoryIndicesCache cache;
  late RecordingNotificationService notif;
  late RecordingWidgetBridge widget;
  late UpdateEngine engine;
  final clock = FixedClock(DateTime(2026, 10, 1));

  setUp(() {
    cache = MemoryIndicesCache();
    notif = RecordingNotificationService();
    widget = RecordingWidgetBridge();
    engine = UpdateEngine(source: CachedIndicesSource(cache, 'thua-mau'), catalog: _catalog, notifications: notif, widget: widget);
  });

  HostingSyncer syncer(http.Client client) =>
      HostingSyncer(baseUrl: 'https://vi-du.web.app', fieldId: 'thua-mau', cache: cache, client: client);

  test('tải được bản mới thì tính ngay bằng bản đó, đăng thông báo và làm mới widget', () async {
    final ok = await runDailyJob(engine: engine, clock: clock, syncer: syncer(MockClient((_) async => http.Response.bytes(utf8.encode(_sample), 200))));
    expect(ok, isTrue);
    expect(notif.published.single.tasks.map((t) => t.template.id), ['cho_nuoc']);
    expect(widget.updates, hasLength(1));
  });

  test('mất sóng: vẫn tính lại bằng bản trong máy, trả false để WorkManager thử lại sau', () async {
    await syncer(MockClient((_) async => http.Response.bytes(utf8.encode(_sample), 200))).sync();
    final ok = await runDailyJob(engine: engine, clock: clock, syncer: syncer(MockClient((_) async => throw http.ClientException('mất sóng'))));
    expect(ok, isFalse);
    expect(notif.published.single.indices, isNotNull);
  });

  test('chưa có Hosting thì chỉ tính lại, coi là xong', () async {
    expect(await runDailyJob(engine: engine, clock: clock), isTrue);
    expect(notif.published, hasLength(1));
  });

  test('lịch chạy nền: 2 lần mỗi ngày', () {
    expect(dailyFrequency, const Duration(hours: 12));
  });
}
