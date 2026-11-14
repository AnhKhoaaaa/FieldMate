import 'dart:convert';
import 'dart:io';

import 'package:app/app/providers.dart';
import 'package:app/core/clock.dart';
import 'package:app/data/choice_store.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/hosting_syncer.dart';
import 'package:app/data/indices_cache.dart';
import 'package:app/data/task_log.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

final _sample = File('assets/sample/daily-indices.example.json').readAsStringSync();
final _catalog = KnowledgeCatalog.fromJson(
    jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);

ProviderContainer _container(MemoryIndicesCache cache, http.Client? client) => ProviderContainer(overrides: [
      clockProvider.overrideWithValue(FixedClock(DateTime(2026, 10, 1))),
      catalogProvider.overrideWith((ref) async => _catalog),
      indicesCacheProvider.overrideWithValue(cache),
      indicesSourceProvider.overrideWithValue(CachedIndicesSource(cache, 'thua-mau')),
      hostingSyncerProvider.overrideWithValue(client == null
          ? null
          : HostingSyncer(baseUrl: 'https://vi-du.web.app', fieldId: 'thua-mau', cache: cache, client: client)),
      choiceStoreProvider.overrideWithValue(MemoryChoiceStore()),
      decisionStoreProvider.overrideWithValue(MemoryDecisionStore()),
      taskLogProvider.overrideWithValue(MemoryTaskLog()),
      notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
      widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
    ]);

void main() {
  test('mở app khi kho trống: tải xong thì màn hình tự có số liệu', () async {
    final c = _container(MemoryIndicesCache(), MockClient((_) async => http.Response.bytes(utf8.encode(_sample), 200)));
    addTearDown(c.dispose);
    expect((await c.read(todayResultProvider.future)).status, FieldStatus.noData);

    final r = await syncAndRefresh(c);
    expect(r?.status, SyncStatus.updated);
    final after = await c.read(todayResultProvider.future);
    expect(after.indices, isNotNull);
    expect(after.tasks.map((t) => t.template.id), ['cho_nuoc']);
  });

  test('mất sóng: giữ nguyên, không tính lại', () async {
    final c = _container(MemoryIndicesCache(), MockClient((_) async => throw http.ClientException('mất sóng')));
    addTearDown(c.dispose);
    await c.read(todayResultProvider.future);
    expect((await syncAndRefresh(c))?.status, SyncStatus.offline);
    expect(c.read(dataVersionProvider), 0);
  });

  test('chưa có Hosting: không làm gì', () async {
    final c = _container(MemoryIndicesCache(), null);
    addTearDown(c.dispose);
    expect(await syncAndRefresh(c), isNull);
  });

  test('app quay lại từ nền: tính lại kể cả khi mất sóng (có thể đã sang ngày mới)', () async {
    final c = _container(MemoryIndicesCache(), MockClient((_) async => throw http.ClientException('mất sóng')));
    addTearDown(c.dispose);
    await syncAndRefresh(c, always: true);
    expect(c.read(dataVersionProvider), 1);
  });

  test('chọn phương án trong app thì tính lại ngày, để widget và thông báo bỏ nút chọn', () async {
    final c = _container(MemoryIndicesCache(), null);
    addTearDown(c.dispose);
    await c.read(choicesProvider.future);
    await c.read(choicesProvider.notifier).choose('cho_nuoc', 'bom_vao');
    expect(c.read(dataVersionProvider), 1);
    expect(c.read(choicesProvider).value?['cho_nuoc']?.optionId, 'bom_vao');
  });
}
