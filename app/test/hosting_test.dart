import 'dart:convert';
import 'dart:io';

import 'package:app/data/hosting_syncer.dart';
import 'package:app/data/indices_cache.dart';
import 'package:app/data/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

final _sampleRaw = File('assets/sample/daily-indices.example.json').readAsStringSync();

String _sampleWith(Map<String, Object?> changes) {
  final j = jsonDecode(_sampleRaw) as Map<String, dynamic>;
  j.addAll(changes);
  return jsonEncode(j);
}

/// Fake server: returns [body] with status [status]; or throws a network error.
http.Client _server(String body, {int status = 200, bool fail = false, Duration delay = Duration.zero}) =>
    MockClient((req) async {
      if (fail) throw http.ClientException('mất sóng');
      await Future<void>.delayed(delay);
      return http.Response.bytes(utf8.encode(body), status, headers: {'content-type': 'application/json; charset=utf-8'});
    });

HostingSyncer _syncer(http.Client client, IndicesCache cache, {String base = 'https://vi-du.web.app'}) =>
    HostingSyncer(baseUrl: base, fieldId: 'thua-mau', cache: cache, client: client, timeout: const Duration(milliseconds: 200));

void main() {
  sqfliteFfiInit();

  group('tải từ Hosting', () {
    test('đường dẫn theo contracts/README.md, bỏ dấu / thừa', () {
      final s = _syncer(_server(''), MemoryIndicesCache(), base: 'https://vi-du.web.app/');
      expect(s.latestUri.toString(), 'https://vi-du.web.app/fields/thua-mau/latest.json');
    });

    test('tải được thì lưu, giữ nguyên chữ tiếng Việt', () async {
      final cache = MemoryIndicesCache();
      final r = await _syncer(_server(_sampleRaw), cache).sync();
      expect(r.status, SyncStatus.updated);
      expect(r.date, DateTime(2026, 10, 1));
      expect((await cache.latestAsOf('thua-mau', DateTime(2026, 10, 1)))?.season?.seasonName, 'Lúa Thu Đông');
    });

    test('mất sóng, máy chủ lỗi hoặc chờ quá lâu thì báo ngoại tuyến, giữ bản cũ', () async {
      final cache = MemoryIndicesCache();
      await _syncer(_server(_sampleRaw), cache).sync();
      for (final client in [
        _server('', fail: true),
        _server('không tìm thấy', status: 404),
        _server(_sampleRaw, delay: const Duration(seconds: 1)),
      ]) {
        expect((await _syncer(client, cache).sync()).status, SyncStatus.offline);
      }
      expect(await cache.latestAsOf('thua-mau', DateTime(2026, 10, 1)), isNotNull);
    });

    test('file hỏng, sai thửa hoặc phiên bản lớn hơn thì bỏ qua, không lưu', () async {
      for (final body in [
        '{hỏng',
        '[1, 2]',
        _sampleWith({'field_id': 'thua-khac'}),
        _sampleWith({'schema_version': '1.0.0'}),
        _sampleWith({'indices': [1, 2]}),
        _sampleWith({'season': {'crop': 'lua', 'expected_length_days': 'chín lăm'}}),
      ]) {
        final cache = MemoryIndicesCache();
        expect((await _syncer(_server(body), cache).sync()).status, SyncStatus.rejected, reason: body);
        expect(await cache.latestAsOf('thua-mau', DateTime(2027)), isNull);
      }
    });

    test('chỉ tăng số cuối (thêm trường) thì vẫn nhận', () async {
      final r = await _syncer(_server(_sampleWith({'schema_version': '0.1.4', 'truong_moi': 1})), MemoryIndicesCache()).sync();
      expect(r.status, SyncStatus.updated);
    });

    test('quy ước số phiên bản: bản 0.x phải trùng cả số giữa', () {
      expect(schemaSupported('0.1.0'), isTrue);
      expect(schemaSupported('0.1.9'), isTrue);
      expect(schemaSupported('0.2.0'), isFalse, reason: 'ở bản 0.x, tăng số giữa là có thể đổi nghĩa trường');
      expect(schemaSupported('1.1.0'), isFalse);
      expect(schemaSupported('0.1'), isFalse);
      expect(schemaSupported('a.b.c'), isFalse);
    });

    test('chữ không phải UTF-8 thì bỏ qua, không làm dừng việc chạy nền', () async {
      final cache = MemoryIndicesCache();
      final client = MockClient((_) async => http.Response.bytes([0x7b, 0xff, 0xfe, 0x7d], 200));
      expect((await _syncer(client, cache).sync()).status, SyncStatus.rejected);
    });
  });

  final caches = <String, IndicesCache Function()>{
    'bộ nhớ': MemoryIndicesCache.new,
    'SQLite': () => SqfliteIndicesCache(dbFactory: databaseFactoryFfi, dbPath: inMemoryDatabasePath),
  };
  for (final entry in caches.entries) {
    group('kho chỉ số trong máy (${entry.key})', () {
      late IndicesCache cache;
      setUp(() => cache = entry.value());
      tearDown(() async {
        final c = cache;
        if (c is SqfliteIndicesCache) await c.close();
      });

      Future<void> put(String date, {int gdd = 1, String field = 'thua-mau'}) async {
        final raw = _sampleWith({'date': date, 'field_id': field});
        final j = jsonDecode(raw) as Map<String, dynamic>;
        ((j['indices'] as Map)['gdd'] as Map)['value'] = gdd;
        await cache.put(DailyIndices.fromJson(j), jsonEncode(j));
      }

      test('lấy bản mới nhất không sau ngày đang xét', () async {
        await put('2026-10-01');
        await put('2026-10-05');
        final source = CachedIndicesSource(cache, 'thua-mau');
        expect(await source.latestAsOf(DateTime(2026, 9, 30)), isNull);
        expect((await source.latestAsOf(DateTime(2026, 10, 3)))!.date, DateTime(2026, 10, 1));
        expect((await source.latestAsOf(DateTime(2026, 10, 9)))!.date, DateTime(2026, 10, 5));
      });

      test('tải lại cùng ngày thì ghi đè', () async {
        await put('2026-10-01', gdd: 100);
        await put('2026-10-01', gdd: 200);
        expect((await cache.latestAsOf('thua-mau', DateTime(2026, 10, 1)))!['gdd']!.number, 200);
      });

      test('mỗi thửa một kho: đổi thửa không đọc nhầm số của thửa cũ', () async {
        await put('2026-10-01', gdd: 100);
        await put('2026-10-01', gdd: 300, field: 'thua-khac');
        expect((await cache.latestAsOf('thua-mau', DateTime(2026, 10, 1)))!['gdd']!.number, 100);
        expect((await cache.latestAsOf('thua-khac', DateTime(2026, 10, 1)))!['gdd']!.number, 300);
        expect(await cache.latestAsOf('thua-chua-tai', DateTime(2026, 10, 1)), isNull);
      });
    });
  }

  test('kho SQLite bản 1 (lưu theo ngày) tự đổi sang bản lưu theo thửa', () async {
    final path = '${Directory.systemTemp.createTempSync('kho_chi_so').path}/indices.db';
    final old = await databaseFactoryFfi.openDatabase(path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) => db.execute('CREATE TABLE daily_indices(date TEXT PRIMARY KEY, field_id TEXT NOT NULL, raw_json TEXT NOT NULL)'),
        ));
    await old.insert('daily_indices', {'date': '2026-10-01', 'field_id': 'thua-mau', 'raw_json': _sampleRaw});
    await old.close();

    final cache = SqfliteIndicesCache(dbFactory: databaseFactoryFfi, dbPath: path);
    expect(await cache.latestAsOf('thua-mau', DateTime(2026, 10, 1)), isNull, reason: 'bản cũ bỏ đi, chờ tải lại');
    await cache.put(DailyIndices.fromJson(jsonDecode(_sampleRaw) as Map<String, dynamic>), _sampleRaw);
    expect(await cache.latestAsOf('thua-mau', DateTime(2026, 10, 1)), isNotNull);
    await cache.close();
  });
}
