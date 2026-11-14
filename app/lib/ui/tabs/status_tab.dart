import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../data/models.dart';
import '../../knowledge/catalog.dart';
import '../../l10n/app_localizations.dart';
import '../format.dart';
import '../theme/tokens.dart';
import '../widgets/charts.dart';
import '../widgets/glass.dart';
import '../widgets/expand.dart';
import '../widgets/term_text.dart';
import 'tab_frame.dart';

/// Crop Condition tab (§7.5, design doc §8.4), styled like the HTML demo: one card per chart, this season
/// (lime) next to normal years (dashed white), the latest week's big number on top, tap a week
/// to read its value. Cards without data still show "Chưa có số"; never draw fake numbers.
class StatusTab extends ConsumerWidget {
  const StatusTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final r = ref.watch(todayResultProvider).value;
    final catalog = ref.watch(catalogProvider).value;
    final history = ref.watch(seasonHistoryProvider).value;
    final data = r?.indices;
    if (r == null || data == null || catalog == null) return const NoDataView();
    final season = data.season;
    final weekly = data.weeklySeries;
    num? x10(num? v) => v == null ? null : v * 10;

    String value(String key, String Function(String) unit) {
      final v = data[key]?.number;
      return v == null ? l.noNumber : unit(vnNum(v));
    }

    String? normal(String key, String Function(String) unit) {
      final v = data[key]?.normal;
      return v == null ? null : l.normalValue(unit(vnNum(v)));
    }

    String count(int? n) => n == null ? l.noNumber : '$n';

    // Confidence dot only when there is a value; "Chưa có số" cells get no dot.
    Confidence? conf(String key) => data[key]?.number == null ? null : data[key]!.confidence;

    final lag = data['progress_lag_days']?.number;
    final extra = [
      for (final (key, icon, label, unit) in [
        ('soil_moisture_anomaly', Icons.grain_rounded, catalog.indicatorName('soil_moisture_anomaly'), l.percent),
        ('water_deficit_7d', Icons.opacity_rounded, l.waterDeficit7d, l.mm),
        ('salinity_forecast_max', Icons.waves_rounded, l.salinityForecast, l.perMille),
      ])
        StatColumn(icon: icon, label: label, value: value(key, unit), confidence: conf(key)),
    ];
    // Chart cards always show; without data they say "Chưa có số" and draw no fake numbers.
    final charts = <Widget>[
      _ChartCard(
        title: TermLabel('gdd', l.gddByWeek),
        confidence: data['gdd']?.confidence,
        series: weekly,
        thisKey: 'gdd',
        normalKey: 'gdd_normal',
        style: CompareStyle.line,
        unit: l.unitGdd,
        format: vnNum,
      ),
      _ChartCard(
        title: TermLabel('ndvi', l.greenness),
        confidence: data['ndvi']?.confidence,
        series: [
          for (final w in weekly) {'ndvi': x10(w['ndvi']), 'ndvi_normal': x10(w['ndvi_normal'])},
        ],
        thisKey: 'ndvi',
        normalKey: 'ndvi_normal',
        style: CompareStyle.line,
        maxY: 10,
        unit: l.outOf10,
        format: vnNum,
      ),
      _ChartCard(
        title: Text(l.rainByWeek),
        confidence: data['rain_10d']?.confidence,
        series: weekly,
        thisKey: 'rain_mm',
        normalKey: 'rain_normal_mm',
        style: CompareStyle.bars,
        unit: l.unitMmWeek,
        format: (v) => l.mm(vnNum(v)),
      ),
    ];

    return TabFrame(
      title: l.tabStatus,
      children: [
        if (season != null)
          GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.pad, vertical: 14),
            child: CardHeader(
              icon: Icons.grass_rounded,
              title: Text(season.seasonName ?? catalog.crops[season.crop]?.name ?? season.crop),
              trailing: season.dayInSeason == null || season.expectedLengthDays == null
                  ? null
                  : DotChip(
                      color: AppColors.lime,
                      label: l.dayInSeason(season.dayInSeason!, season.expectedLengthDays!),
                    ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: StatTile(
                label: Text(l.progress),
                sub: lag == null
                    ? null
                    : (lag < 0
                          ? l.slowerThanPlan
                          : lag > 0
                          ? l.fasterThanPlan
                          : l.onPlan),
                value: lag == null
                    ? l.noNumber
                    : (lag == 0 ? l.onTime : l.lagDays(lag > 0 ? '+${vnNum(lag)}' : '−${vnNum(lag.abs())}')),
                valueColor: lag != null && lag < 0 ? AppColors.watch : null,
                confidence: conf('progress_lag_days'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(
                label: TermLabel(
                  'gdd',
                  catalog.indicatorName('gdd'),
                  style: AppText.label.copyWith(color: AppColors.text),
                ),
                // Narrow cell: unit goes on the subline next to the normal-year value (hard rule 4: numbers always carry units).
                sub: [l.unitGdd, if (normal('gdd', (v) => v) case final n?) n].join(' · '),
                value: value('gdd', (v) => v),
                confidence: conf('gdd'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: StatTile(
                label: Text(l.hotDays35),
                sub: normal('heat_days_35c', l.daysN),
                value: value('heat_days_35c', l.daysN),
                confidence: conf('heat_days_35c'),
              ),
            ),
          ],
        ),
        // Which satellite data the numbers come from, with its real resolution (SMAP is a 9 km cell for the whole area).
        if (sourcesLine(l, data, const ['progress_lag_days', 'gdd', 'heat_days_35c']) case final src?) _SourceNote(src),
        ...charts,
        _PeerCard(data: data, catalog: catalog),
        StatRow(columns: extra),
        if (sourcesLine(l, data, const ['water_deficit_7d', 'soil_moisture_anomaly', 'salinity_forecast_max']) case final src?)
          _SourceNote(src),
        _DiseaseCard(data: data, catalog: catalog),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardHeader(icon: Icons.checklist_rounded, title: Text(l.tasksInSeason)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatTile(label: Text(l.tasksReported), value: count(history?.reported)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatTile(label: Text(l.tasksChosen), value: count(history?.chosen)),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StatTile(label: Text(l.tasksChecked), value: count(history?.satelliteChecked)),
                  ),
                ],
              ),
            ],
          ),
        ),
        FootNote(l.chartTapHint),
        const ConfidenceLegend(),
      ],
    );
  }
}

/// A chart card: title and confidence, the latest week's big number next to the normal-year value,
/// the chart, and a readout line when a week is tapped.
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.series,
    required this.thisKey,
    required this.normalKey,
    required this.style,
    required this.format,
    this.confidence,
    this.unit,
    this.maxY,
  });

  final Widget title;
  final Confidence? confidence;
  final List<Map<String, num?>> series;
  final String thisKey;
  final String normalKey;
  final CompareStyle style;
  final String Function(num v) format;
  final String? unit;
  final double? maxY;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final header = CardHeader(title: title, trailing: confidence == null ? null : ConfidenceChip(confidence!));
    final last = series.where((w) => w[thisKey] != null).lastOrNull;
    if (last == null) {
      return GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            header,
            const SizedBox(height: 10),
            Text(l.noNumber, style: AppText.label),
          ],
        ),
      );
    }
    final lastNormal = last[normalKey];
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          header,
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 10,
            children: [
              Text(format(last[thisKey]!), style: AppText.number),
              if (lastNormal != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(l.normalValue(format(lastNormal)), style: AppText.label),
                ),
            ],
          ),
          const SizedBox(height: 12),
          CompareChart(
            style: style,
            maxY: maxY,
            unit: unit,
            thisLabel: style == CompareStyle.line ? l.labelThisSeason : null,
            normalLabel: style == CompareStyle.line ? l.labelNormal : null,
            thisSeason: [for (final w in series) w[thisKey]],
            normal: [for (final w in series) w[normalKey]],
            readout: (i) => _Readout(
              week: i + 1,
              thisSeason: series[i][thisKey] == null ? '—' : format(series[i][thisKey]!),
              normal: series[i][normalKey] == null ? '—' : format(series[i][normalKey]!),
              bars: style == CompareStyle.bars,
            ),
          ),
        ],
      ),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.week, required this.thisSeason, required this.normal, required this.bars});

  final int week;
  final String thisSeason;
  final String normal;
  final bool bars;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      spacing: 14,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(l.weekN(week), style: AppText.caption.copyWith(color: AppColors.text)),
        LegendDot(color: AppColors.lime, label: l.thisSeasonValue(thisSeason)),
        LegendDot(color: Colors.white, dashed: !bars, label: l.normalValue(normal)),
      ],
    );
  }
}

/// Today's risk per disease: bar of consecutive days of weather favorable to the disease, colored by level.
/// Compares this field with surrounding fields of the same crop group and sowing wave (idea doc §3.4).
/// A negative gap means this field is less green: a problem of this field, not region-wide weather.
/// The card always shows; without data it says "Chưa có số" (design doc §8.4).
class _PeerCard extends StatelessWidget {
  const _PeerCard({required this.data, required this.catalog});

  final DailyIndices data;
  final KnowledgeCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final gap = data['peer_ndvi_gap'];
    final share = data['peer_same_crop_pct'];
    final v = gap?.number;
    final warn = catalog.indicators['peer_ndvi_gap']?.warnBelow;
    final crop = data.season == null ? null : (catalog.crops[data.season!.crop]?.name ?? data.season!.crop).toLowerCase();
    final String headline;
    Color? color;
    if (v == null) {
      headline = l.noNumber;
    } else if (warn != null && v <= warn) {
      headline = l.peerWeaker;
      color = AppColors.watch;
    } else if (warn != null && v >= -warn) {
      headline = l.peerStronger;
    } else {
      headline = l.peerSame;
    }
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CardHeader(
            icon: Icons.groups_rounded,
            title: TermLabel('ndvi', l.peerTitle),
            trailing: v == null ? null : ConfidenceChip(gap!.confidence),
          ),
          const SizedBox(height: 10),
          Text(headline, style: AppText.title.copyWith(fontSize: 20, color: color)),
          // Same 0–10 scale as the greenness chart above.
          if (v != null) Text(l.peerGap(v > 0 ? '+${vnNum(v * 10)}' : v < 0 ? '−${vnNum(-v * 10)}' : '0'), style: AppText.label),
          if (share?.number case final pct? when crop != null)
            Text(l.peerShare(vnNum(pct), crop), style: AppText.label),
          if (v != null) ...[
            const SizedBox(height: 6),
            Text(gap!.confidence.reason, style: AppText.caption),
          ],
        ],
      ),
    );
  }
}

class _DiseaseCard extends StatelessWidget {
  const _DiseaseCard({required this.data, required this.catalog});

  final DailyIndices data;
  final KnowledgeCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const maxDays = 14;
    // Tapping the card expands how to read the bar.
    return TapToExpand(
      builder: (context, open) => GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CardHeader(
              icon: Icons.coronavirus_outlined,
              title: TermLabel('nguyco', l.diseaseRiskToday),
              trailing: ExpandHint(open),
            ),
            const SizedBox(height: 12),
            if (data.diseaseRisk.isEmpty) Text(l.noDiseaseRisk, style: AppText.label),
            for (final d in data.diseaseRisk)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 82,
                      child: Text(catalog.diseaseName(d.disease), style: AppText.label.copyWith(color: AppColors.text)),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          minHeight: 10,
                          value: (d.daysInCondition / maxDays).clamp(0, 1).toDouble(),
                          backgroundColor: const Color(0x26FFFFFF),
                          color: switch (d.level) {
                            RiskLevel.khan => AppColors.act,
                            RiskLevel.chuanBi => AppColors.watch,
                            RiskLevel.theoDoi => AppColors.info,
                            RiskLevel.thap => AppColors.ok,
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(l.daysN('${d.daysInCondition}'), style: AppText.caption),
                  ],
                ),
              ),
            if (open) ExpandDetails([l.diseaseBarHint]),
          ],
        ),
      ),
    );
  }
}

/// Small line naming the satellite data under a group of numbers.
class _SourceNote extends StatelessWidget {
  const _SourceNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Text(text, style: AppText.caption.copyWith(color: AppColors.textSecondary)),
  );
}
