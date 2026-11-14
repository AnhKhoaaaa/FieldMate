import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' show LatLng;

/// One address search result.
class Place {
  const Place({required this.name, required this.point, this.south, this.north, this.west, this.east});

  final String name;
  final LatLng point;

  /// Bounding box of the place (commune, hamlet…), so the map can fit it. May be missing.
  final double? south, north, west, east;

  bool get hasBounds => south != null && north != null && west != null && east != null;
}

/// Address search for the search box in the field picking step (design doc §8.10).
abstract interface class Geocoder {
  Future<List<Place>> search(String query);

  /// Required attribution line shown next to the search box.
  String get attribution;
}

/// OpenStreetMap Nominatim (https://operations.osmfoundation.org/policies/nominatim/):
/// search only when the user submits (no search-as-you-type), at most 1 request per second, User-Agent names
/// the app, OpenStreetMap attribution, cache results, and the service must be switchable on request.
/// To switch: pass GEOCODER_URL at build time (--dart-define), no code change.
class NominatimGeocoder implements Geocoder {
  NominatimGeocoder({http.Client? client, this.baseUrl = defaultUrl, this.minGap = const Duration(seconds: 1)})
    : _client = client ?? http.Client();

  static const defaultUrl = 'https://nominatim.openstreetmap.org';
  static const userAgent = 'TroLyMuaVu/0.1 (vn.trolymuavu.app; NASA Space Apps 2026)';

  final String baseUrl;
  final Duration minGap;
  final http.Client _client;
  final Map<String, List<Place>> _cache = {};
  DateTime? _lastCall;

  @override
  String get attribution => '© OpenStreetMap contributors';

  @override
  Future<List<Place>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final key = q.toLowerCase();
    final cached = _cache[key];
    if (cached != null) return cached;

    // Respect the 1 request per second limit.
    final last = _lastCall;
    if (last != null) {
      final wait = minGap - DateTime.now().difference(last);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    _lastCall = DateTime.now();

    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/search',
    ).replace(queryParameters: {'q': q, 'format': 'jsonv2', 'countrycodes': 'vn', 'accept-language': 'vi', 'limit': '5'});
    final res = await _client.get(uri, headers: const {'User-Agent': userAgent}).timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw http.ClientException('HTTP ${res.statusCode}', uri);
    final json = jsonDecode(utf8.decode(res.bodyBytes));
    final places = <Place>[
      if (json is List)
        for (final r in json)
          if (r is Map && double.tryParse('${r['lat']}') != null && double.tryParse('${r['lon']}') != null) _place(r),
    ];
    _cache[key] = places;
    return places;
  }

  static Place _place(Map r) {
    final box = r['boundingbox'];
    double? b(int i) => box is List && box.length == 4 ? double.tryParse('${box[i]}') : null;
    return Place(
      name: '${r['display_name'] ?? r['name'] ?? ''}',
      point: LatLng(double.parse('${r['lat']}'), double.parse('${r['lon']}')),
      south: b(0),
      north: b(1),
      west: b(2),
      east: b(3),
    );
  }
}

/// Komoot Photon, also OpenStreetMap data (https://photon.komoot.io):
/// free, no key, "please be fair - extensive usage will be throttled", no uptime guarantee.
/// The app keeps the same light usage as with Nominatim: search on submit, at most 1 per second, cache results.
/// Added because a test network blocked nominatim.openstreetmap.org (connection reset) but allowed Photon.
class PhotonGeocoder implements Geocoder {
  PhotonGeocoder({http.Client? client, this.baseUrl = defaultUrl, this.minGap = const Duration(seconds: 1)})
    : _client = client ?? http.Client();

  static const defaultUrl = 'https://photon.komoot.io';

  /// Vietnam bounding box (west lon, south lat, east lon, north lat): search within the country only.
  static const vietnamBbox = '102.1,8.4,109.5,23.4';

  final String baseUrl;
  final Duration minGap;
  final http.Client _client;
  final Map<String, List<Place>> _cache = {};
  DateTime? _lastCall;

  @override
  String get attribution => '© OpenStreetMap contributors';

  @override
  Future<List<Place>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final key = q.toLowerCase();
    final cached = _cache[key];
    if (cached != null) return cached;
    final last = _lastCall;
    if (last != null) {
      final wait = minGap - DateTime.now().difference(last);
      if (wait > Duration.zero) await Future<void>.delayed(wait);
    }
    _lastCall = DateTime.now();

    final uri = Uri.parse(
      '${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/',
    ).replace(queryParameters: {'q': q, 'limit': '5', 'bbox': vietnamBbox});
    final res = await _client
        .get(uri, headers: const {'User-Agent': NominatimGeocoder.userAgent})
        .timeout(const Duration(seconds: 15));
    if (res.statusCode != 200) throw http.ClientException('HTTP ${res.statusCode}', uri);
    final json = jsonDecode(utf8.decode(res.bodyBytes));
    final features = json is Map && json['features'] is List ? json['features'] as List : const [];
    final places = <Place>[
      for (final f in features)
        if (f is Map && f['geometry'] is Map && (f['geometry'] as Map)['coordinates'] is List)
          if (_place(f) case final p?) p,
    ];
    _cache[key] = places;
    return places;
  }

  static Place? _place(Map f) {
    final c = (f['geometry'] as Map)['coordinates'] as List;
    if (c.length < 2 || c[0] is! num || c[1] is! num) return null;
    final p = f['properties'] is Map ? f['properties'] as Map : const {};
    // Readable name: place name, then district, province (deduplicated, empty parts dropped).
    final parts = <String>[];
    for (final k in ['name', 'district', 'county', 'city', 'state']) {
      final v = p[k];
      if (v is String && v.isNotEmpty && !parts.contains(v)) parts.add(v);
    }
    final ext = p['extent'];
    double? e(int i) => ext is List && ext.length == 4 && ext[i] is num ? (ext[i] as num).toDouble() : null;
    return Place(
      name: parts.join(', '),
      point: LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()),
      // Photon extent: [west, north, east, south].
      west: e(0),
      north: e(1),
      east: e(2),
      south: e(3),
    );
  }
}

/// Try each service in turn: if the first fails on the network (blocked, timeout), try the next.
class FallbackGeocoder implements Geocoder {
  FallbackGeocoder(this.services);

  final List<Geocoder> services;

  @override
  String get attribution => services.first.attribution;

  @override
  Future<List<Place>> search(String query) async {
    Object? error;
    for (final g in services) {
      try {
        return await g.search(query);
      } catch (e) {
        error = e;
      }
    }
    throw error ?? StateError('không có dịch vụ tìm địa chỉ');
  }
}

/// Switch service without code changes (required by Nominatim's terms): --dart-define=GEOCODER=nominatim.
const _geocoder = String.fromEnvironment('GEOCODER', defaultValue: 'photon');

final geocoderProvider = Provider<Geocoder>(
  (ref) => FallbackGeocoder(
    _geocoder == 'nominatim' ? [NominatimGeocoder(), PhotonGeocoder()] : [PhotonGeocoder(), NominatimGeocoder()],
  ),
);
