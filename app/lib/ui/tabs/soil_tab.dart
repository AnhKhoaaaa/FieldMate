import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../knowledge/catalog.dart';
import '../../knowledge/english.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../map/map_config.dart';
import '../theme/tokens.dart';
import '../widgets/glass.dart';
import '../widgets/expand.dart';
import '../widgets/term_text.dart';
import 'tab_frame.dart';

/// Soil Ledger tab (§3.1, design doc §8.5): field map on top like the reference's map screen, a glass sheet
/// that can be dragged up below. No soil health score; soil status is in words, 3 levels.
class SoilTab extends ConsumerStatefulWidget {
  const SoilTab({super.key});

  @override
  ConsumerState<SoilTab> createState() => _SoilTabState();
}

class _SoilTabState extends ConsumerState<SoilTab> {
  final _map = MapController();

  /// The glass sheet covers the lower half of the screen, so shift the field into the visible map area.
  void _focus(LatLng center) => _map.move(center, 17, offset: Offset(0, -MediaQuery.sizeOf(context).height * 0.14));

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final profile = ref.watch(fieldProfileProvider).value;
    final corners = [for (final (lat, lon) in profile?.corners ?? const <(double, double)>[]) LatLng(lat, lon)];
    final center = corners.isEmpty
        ? defaultFieldCenter
        : LatLng(
            corners.map((c) => c.latitude).reduce((a, b) => a + b) / corners.length,
            corners.map((c) => c.longitude).reduce((a, b) => a + b) / corners.length,
          );
    // No name given: "Thửa mẫu" in the demo, "Ruộng nhà mình" otherwise, in the app language.
    final name = (profile?.name.isNotEmpty ?? false)
        ? profile!.name
        : ref.watch(demoModeProvider)
            ? l.sampleFieldName
            : l.fieldName;
    final pad = MediaQuery.paddingOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: FlutterMap(
            mapController: _map,
            options: MapOptions(
              initialCenter: center,
              initialZoom: 17,
              maxZoom: 19,
              backgroundColor: AppColors.bgMid,
              interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              onMapReady: () => _focus(center),
            ),
            children: [
              if (ref.watch(mapTilesEnabledProvider)) satelliteLayer(),
              if (corners.length >= 3)
                PolygonLayer(
                  polygons: [
                    Polygon(
                      points: corners,
                      color: AppColors.lime.withValues(alpha: 0.18),
                      borderColor: Colors.white,
                      borderStrokeWidth: 2.5,
                      pattern: StrokePattern.dashed(segments: const [12, 7]),
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: center,
                    width: 150,
                    height: 70,
                    alignment: Alignment.topCenter,
                    child: MapBubble(label: name),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Dark layer on top so the tab's header chips are readable over satellite imagery.
        const Positioned(
          left: 0,
          right: 0,
          top: 0,
          height: 160,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99000000), Color(0x00000000)],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: AppSpace.gutter,
          right: AppSpace.gutter,
          top: pad.top + 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              TabHeader(title: l.tabSoil),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleIconButton(
                    icon: Icons.my_location_rounded,
                    tooltip: l.backToField,
                    onTap: () => _focus(center),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const MapAttributionText(),
            ],
          ),
        ),
        DraggableScrollableSheet(
          initialChildSize: 0.55,
          minChildSize: 0.28,
          maxChildSize: 0.92,
          builder: (context, scroll) => _SoilSheet(scroll: scroll),
        ),
      ],
    );
  }
}

class _SoilSheet extends ConsumerWidget {
  const _SoilSheet({required this.scroll});

  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final data = ref.watch(todayResultProvider).value?.indices;
    final catalog = ref.watch(catalogProvider).value;
    return FrostedGlass(
      color: AppColors.glassDeep,
      child: ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(AppSpace.pad, 10, AppSpace.pad, AppSpace.navClearance),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.textMuted, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 14),
          if (data == null || catalog == null)
            Text(l.noDataYet, style: AppText.body)
          else
            ..._content(l, data, catalog),
        ],
      ),
    );
  }

  List<Widget> _content(AppLocalizations l, DailyIndices data, KnowledgeCatalog catalog) {
    final rice = data['consecutive_rice_seasons'];
    final state = catalog.soilState(rice?.number, status: data['soil_rest_status']?.value?.toString());
    final neighbor = data['neighbor_flooded_pct']?.number;
    final flood = data['flood_frequency']?.number;
    // Soil ledger lines: name, index key in the file, source. With a value, show it with the reason; without,
    // group it into the "Đang chờ số" line. Any key the pipeline adds gets its value automatically.
    final lines = [
      (l.riceInARow, 'consecutive_rice_seasons', l.srcIntensity),
      (catalog.indicatorName('flood_frequency'), 'flood_frequency', l.srcSatellite),
      (l.fallowPerYear, 'fallow_days_per_year', l.srcIntensity),
      (l.cashCrops5y, 'cash_crop_seasons_5y', l.srcNdviRadar),
      (l.strawBurning, 'straw_burn_count', 'FIRMS'),
      (l.soilBase, 'soil_texture', 'SoilGrids'),
    ];
    String? shown(String key) {
      final ind = data[key];
      final v = ind?.value;
      if (ind == null || v == null || (v is String && v.isEmpty)) return null;
      // Flood frequency is a 0–1 ratio in the file, shown as a percentage of years.
      if (key == 'flood_frequency' && v is num) return l.percent(vnNum(v * 100, decimals: 0));
      return v is num ? '${vnNum(v)} ${ind.unit}'.trim() : dataText('$v');
    }

    final history = data.seasonHistory;
    final waiting = [
      for (final x in lines)
        if (shown(x.$2) == null) (x.$1, x.$3),
      if (history.isEmpty) (l.last15Seasons, l.srcNdviRadar),
    ];
    return [
      // Tapping the ledger name expands where it is built from and which thresholds are unsourced.
      TapToExpand(
        builder: (context, open) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: TermLabel('sodat', l.soilBookTitle)),
                ExpandHint(open),
              ],
            ),
            if (open) ExpandDetails([l.soilBookIntro, l.soilRulesNote]),
          ],
        ),
      ),
      const SizedBox(height: 4),
      if (state != null)
        Align(
          alignment: Alignment.centerLeft,
          child: DotChip(
            color: switch (state.level) {
              'act' => AppColors.act,
              'watch' => AppColors.watch,
              _ => AppColors.ok,
            },
            label: state.label,
          ),
        ),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: StatTile(
              label: Text(l.riceInARow),
              value: rice?.number == null ? l.noNumber : l.seasonsN(vnNum(rice!.number!)),
              confidence: rice?.number == null ? null : rice!.confidence,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatTile(
              label: Text(catalog.indicatorName('neighbor_flooded_pct')),
              value: neighbor == null ? l.noNumber : l.percent(vnNum(neighbor)),
              confidence: neighbor == null ? null : data['neighbor_flooded_pct']!.confidence,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: StatTile(
              label: Text(l.floodYears),
              value: flood == null ? l.noNumber : l.percent(vnNum(flood * 100, decimals: 0)),
              sub: flood == null ? null : l.ofYears,
              confidence: flood == null ? null : data['flood_frequency']!.confidence,
            ),
          ),
        ],
      ),
      const ConfidenceLegend(),
      if (history.isNotEmpty) ...[const SizedBox(height: 16), _SeasonStrip(history)],
      const SizedBox(height: 16),
      Text(l.soilLines, style: AppText.title),
      const SizedBox(height: 6),
      for (final x in lines)
        if (shown(x.$2) case final value?)
          _SoilLine(title: x.$1, value: value, text: data[x.$2]!.confidence.reason, tag: x.$3),
      // Lines without values are grouped into one line; tap to expand each.
      if (waiting.isNotEmpty)
        TapToExpand(
          builder: (context, open) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.hourglass_empty_rounded, size: 18, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l.waitingSoilData(waiting.map((x) => x.$1.toLowerCase()).join(', ')),
                        style: AppText.label,
                      ),
                    ),
                    ExpandHint(open),
                  ],
                ),
                if (open)
                  for (final x in waiting) _SoilLine(title: x.$1, text: l.noNumberYet, tag: x.$2),
              ],
            ),
          ),
        ),
    ];
  }
}

class _SoilLine extends StatelessWidget {
  const _SoilLine({required this.title, required this.text, required this.tag, this.value});

  final String title;

  /// Value or text of the line (e.g. "15 ngày"); null when there is no value.
  final String? value;
  final String text;
  final String tag;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            title,
            style: AppText.label.copyWith(color: AppColors.text, fontWeight: FontWeight.w500),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (value != null) Text(value!, style: AppText.body.copyWith(fontWeight: FontWeight.w600)),
              Text(text, style: AppText.label),
              const SizedBox(height: 4),
              IndexTag(tag),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Strip of the last 15 seasons (design doc §8.5): one colored cell per season by crop, a red dot means straw was burned after it.
class _SeasonStrip extends StatelessWidget {
  const _SeasonStrip(this.seasons);

  final List<PastSeason> seasons;

  /// Upland crops not yet split into beans or corn use the bean color; other crops (sugarcane, orchard, pond) are gray; fallow and unclear are
  /// empty outlined cells, unclear adds a "?" so it is not mistaken for fallow.
  static Color colorOf(String crop) => switch (crop) {
    'lua' => AppColors.cropRice,
    'dau_xanh' || 'cay_mau' => AppColors.cropBean,
    'bap' => AppColors.cropCorn,
    'khac' => AppColors.textMuted,
    _ => AppColors.glassTile,
  };

  static String _cropLabel(AppLocalizations l, String crop) => switch (crop) {
    'lua' => l.cropRice,
    'dau_xanh' => l.cropBean,
    'bap' => l.cropCorn,
    'cay_mau' => l.cropUplandSeason,
    'khac' => l.cropOther,
    'chua_ro' => l.cropUnknownSeason,
    _ => l.cropFallowSeason,
  };

  static const _legendOrder = ['lua', 'dau_xanh', 'bap', 'cay_mau', 'khac', 'bo_trong', 'chua_ro'];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final crops = {for (final s in seasons) s.crop};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.last15Seasons, style: AppText.title),
        const SizedBox(height: 10),
        Row(
          children: [
            for (final (i, s) in seasons.indexed) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Tooltip(
                  message: [
                    s.label == null ? _cropLabel(l, s.crop) : l.seasonStripTip(s.label!, _cropLabel(l, s.crop)),
                    if (s.confidence != null && s.confidence!.level != ConfidenceLevel.cao) s.confidence!.reason,
                  ].join('\n'),
                  child: Column(
                    children: [
                      Container(
                        height: 30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colorOf(s.crop),
                          borderRadius: BorderRadius.circular(6),
                          border: colorOf(s.crop) == AppColors.glassTile ? Border.all(color: AppColors.textMuted) : null,
                        ),
                        child: s.crop == 'chua_ro' ? const Text('?', style: TextStyle(color: AppColors.textMuted)) : null,
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: s.strawBurned ? AppColors.act : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 14,
          runSpacing: 4,
          children: [
            for (final c in _legendOrder)
              if (crops.contains(c)) _StripLegend(color: colorOf(c), label: _cropLabel(l, c)),
            if (seasons.any((s) => s.strawBurned)) _StripLegend(color: AppColors.act, label: l.strawBurnedLegend, dot: true),
          ],
        ),
      ],
    );
  }
}

class _StripLegend extends StatelessWidget {
  const _StripLegend({required this.color, required this.label, this.dot = false});

  final Color color;
  final String label;
  final bool dot;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: dot ? 8 : 14,
        height: dot ? 8 : 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(dot ? 4 : 3),
          border: color == AppColors.glassTile ? Border.all(color: AppColors.textMuted) : null,
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: AppText.caption),
    ],
  );
}
