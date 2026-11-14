import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../theme/tokens.dart';

// Satellite imagery source for the map (flutter_map + Esri World Imagery for the competition build).
// To change source (e.g. Mapbox), edit only this file.
// Esri terms of use in a publicly released app: [unverified], re-read before release.

const _esriImagery = 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}';

/// Required Esri attribution line, shown on every map.
const mapAttribution = 'Powered by Esri · Esri, Maxar, Earthstar Geographics, and the GIS User Community';

/// Sample field center before a field is picked: the center in contracts/field.example.json
/// (Trà Cú sample field).
const defaultFieldCenter = LatLng(9.7245, 106.2250);

/// Disable map tile loading in tests (tests have no network).
final mapTilesEnabledProvider = Provider<bool>((ref) => true);

/// Gets the device location. Null when location is off, the farmer denies permission, or it takes too long.
typedef Locate = Future<LatLng?> Function();

final locateProvider = Provider<Locate>((ref) => locateDevice);

Future<LatLng?> locateDevice() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
  } catch (_) {
    return null;
  }
  // The farmer may decline Google's "high accuracy": try high accuracy, then low accuracy,
  // then the last known position.
  for (final accuracy in [LocationAccuracy.high, LocationAccuracy.low]) {
    try {
      final p = await Geolocator.getCurrentPosition(
        locationSettings: LocationSettings(accuracy: accuracy, timeLimit: const Duration(seconds: 12)),
      );
      return LatLng(p.latitude, p.longitude);
    } catch (_) {
      // Try the next approach.
    }
  }
  try {
    final p = await Geolocator.getLastKnownPosition();
    return p == null ? null : LatLng(p.latitude, p.longitude);
  } catch (_) {
    return null;
  }
}

Widget satelliteLayer() => TileLayer(urlTemplate: _esriImagery, userAgentPackageName: 'vn.trolymuavu.app', maxNativeZoom: 19);

/// Small attribution line in the map corner.
class MapAttributionText extends StatelessWidget {
  const MapAttributionText({super.key, this.extra});

  /// Extra attribution, e.g. for the address search service.
  final String? extra;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(6)),
    child: Text(
      extra == null ? mapAttribution : '$mapAttribution · $extra',
      style: AppText.caption.copyWith(fontSize: 10, color: AppColors.textSecondary),
    ),
  );
}

/// White speech bubble with the field name (like the reference design's "Wheat Field").
class MapBubble extends StatelessWidget {
  const MapBubble({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.grass_rounded, size: 18, color: AppColors.textOnLight),
            Text(
              label,
              style: AppText.caption.copyWith(color: AppColors.textOnLight),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      CustomPaint(size: const Size(14, 8), painter: _TipPainter()),
    ],
  );
}

class _TipPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_TipPainter old) => false;
}
