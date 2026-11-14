import 'dart:convert';

import 'package:flutter/services.dart';

import 'models.dart';

/// Source of indices files. Real mode and the 365-day demo differ only in this layer
/// (hard rule 6): the rest of the app does not know where the data comes from.
abstract interface class IndicesSource {
  /// Latest version with a computation date not after [day]. No-lookahead rule (hard rule 5):
  /// never returns a version dated after [day].
  Future<DailyIndices?> latestAsOf(DateTime day);
}

/// Keeps versions in memory. Used by tests and the 365-day demo pack.
class MemoryIndicesSource implements IndicesSource {
  MemoryIndicesSource(Iterable<DailyIndices> items)
      : _items = [...items]..sort((a, b) => a.date.compareTo(b.date));

  final List<DailyIndices> _items;

  @override
  Future<DailyIndices?> latestAsOf(DateTime day) async {
    final limit = _dateOnly(day);
    DailyIndices? found;
    for (final item in _items) {
      if (!_dateOnly(item.date).isAfter(limit)) found = item;
    }
    return found;
  }
}

/// Reads an indices file bundled in the app. Used before real data is available.
class AssetIndicesSource implements IndicesSource {
  AssetIndicesSource(this.bundle, {this.path = 'assets/sample/daily-indices.example.json'});

  final AssetBundle bundle;
  final String path;
  MemoryIndicesSource? _cache;

  @override
  Future<DailyIndices?> latestAsOf(DateTime day) async {
    _cache ??= MemoryIndicesSource([
      DailyIndices.fromJson(jsonDecode(await bundle.loadString(path)) as Map<String, dynamic>),
    ]);
    return _cache!.latestAsOf(day);
  }
}

// Real mode: CachedIndicesSource (indices_cache.dart), reading what HostingSyncer downloaded.
// Still missing: the 365-day demo pack (read the whole pack into MemoryIndicesSource).

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
