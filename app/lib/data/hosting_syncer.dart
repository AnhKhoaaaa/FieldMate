import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'indices_cache.dart';
import 'models.dart';

/// schema_version this app build can read (contracts/README.md, "Version numbers").
/// Major must match. While major is 0, minor must match too,
/// since in 0.x a minor bump may change field meaning. Any patch is accepted.
const supportedSchemaMajor = 0;
const supportedSchemaMinor = 1;

/// True if this app build can read a file with [version].
bool schemaSupported(String version) {
  final p = version.split('.').map(int.tryParse).toList();
  if (p.length != 3 || p.contains(null)) return false;
  return p[0] == supportedSchemaMajor && (supportedSchemaMajor != 0 || p[1] == supportedSchemaMinor);
}

enum SyncStatus {
  /// Downloaded a new version and stored it.
  updated,

  /// Could not download (offline, server error). The old on-device version is still usable.
  offline,

  /// Downloaded but the file is unusable (wrong field, wrong version, corrupt). Skipped.
  rejected,
}

class SyncResult {
  const SyncResult(this.status, {this.date, this.reason});

  final SyncStatus status;

  /// Computation date of the stored version, when [status] is [SyncStatus.updated].
  final DateTime? date;

  /// Reason for logging; never shown to the farmer.
  final String? reason;
}

/// Downloads the field's latest indices file from Firebase Hosting and stores it on device.
class HostingSyncer {
  HostingSyncer({
    required this.baseUrl,
    required this.fieldId,
    required this.cache,
    http.Client? client,
    this.timeout = const Duration(seconds: 20),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String fieldId;
  final IndicesCache cache;
  final Duration timeout;
  final http.Client _client;

  Uri get latestUri => Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/fields/$fieldId/latest.json');

  Future<SyncResult> sync() async {
    final http.Response res;
    try {
      res = await _client.get(latestUri, headers: const {'Cache-Control': 'no-cache'}).timeout(timeout);
    } on TimeoutException {
      return const SyncResult(SyncStatus.offline, reason: 'hết thời gian chờ');
    } catch (e) {
      return SyncResult(SyncStatus.offline, reason: '$e');
    }
    if (res.statusCode != 200) return SyncResult(SyncStatus.offline, reason: 'HTTP ${res.statusCode}');

    final String raw;
    final DailyIndices parsed;
    try {
      // Non-UTF-8 text also throws FormatException: treat as corrupt, keep the old version.
      raw = utf8.decode(res.bodyBytes);
      final json = jsonDecode(raw);
      if (json is! Map<String, dynamic>) return const SyncResult(SyncStatus.rejected, reason: 'không phải đối tượng JSON');
      parsed = DailyIndices.fromJson(json);
    } on FormatException catch (e) {
      return SyncResult(SyncStatus.rejected, reason: 'JSON hỏng: ${e.message}');
    } catch (e) {
      // Fields of the wrong type (e.g. "indices" as a list) make the parser throw TypeError: also corrupt.
      return SyncResult(SyncStatus.rejected, reason: 'sai kiểu dữ liệu: $e');
    }

    final reason = rejectReason(parsed, fieldId: fieldId);
    if (reason != null) return SyncResult(SyncStatus.rejected, reason: reason);

    await cache.put(parsed, raw);
    return SyncResult(SyncStatus.updated, date: parsed.date);
  }
}

/// Reason to reject an indices file (wrong field, wrong version), or null if usable.
/// Hosting downloads and the demo pack are checked the same way (hard rule 6).
String? rejectReason(DailyIndices d, {required String fieldId}) {
  if (d.fieldId != fieldId) return 'file của thửa ${d.fieldId}, không phải $fieldId';
  if (!schemaSupported(d.schemaVersion)) return 'schema_version ${d.schemaVersion} chưa được bản app này hỗ trợ';
  return null;
}
