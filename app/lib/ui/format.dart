import 'package:flutter/foundation.dart';

import '../data/models.dart';
import '../domain/rules.dart';
import '../knowledge/catalog.dart';
import '../l10n/app_localizations.dart';

const _enMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// "1/10" in Vietnamese, or "Oct 3" in English.
String dm(DateTime d, [String? localeCode]) {
  final loc = localeCode ?? currentAppLocale;
  if (loc == 'en') {
    final m = d.month >= 1 && d.month <= 12 ? _enMonths[d.month - 1] : '${d.month}';
    return '$m ${d.day}';
  }
  return '${d.day}/${d.month}';
}

/// Locale-aware number style: in English 5,500 and 1.5; in Vietnamese 5.500 and 1,5.
String vnNum(num v, {int decimals = 1, String? localeCode}) {
  final loc = localeCode ?? currentAppLocale;
  if (loc == 'en') {
    if (v is int) {
      if (v.abs() >= 1000) return formatValue(v, 'en');
      return '$v';
    }
    final s = v.toStringAsFixed(decimals).replaceFirst(RegExp(r'\.?0+$'), '');
    return s;
  }
  return v is int ? '$v' : formatValue(double.parse(v.toStringAsFixed(decimals)), 'vi');
}

/// One "công" in the Mekong Delta is 1,000 m² [unverified: some places use a transplanting công of 1,296 m²].
const m2PerCong = 1000.0;

String haText(double m2) => vnNum(m2 / 10000, decimals: 2);
String congText(double m2) => vnNum(m2 / m2PerCong, decimals: 1);

/// Shortest "why the app warns" sentence for a disease: favorable days so far, else the forecast,
/// else the plant protection bulletin, else the season where it is common.
String diseaseReasonLine(AppLocalizations l, DiseaseRisk r) {
  if (r.daysInCondition > 0) return l.diseaseDays(r.daysInCondition);
  if ((r.forecastDays ?? 0) > 0) return l.diseaseForecastDays(r.forecastDays!);
  if (r.bulletinIssued case final issued?) return l.diseaseBulletin(dm(issued));
  return l.diseaseSeasonOnly;
}

/// Short label of the satellite data behind an index, with its real resolution (POWER ~50 km, SMAP 9 km for the whole
/// area, HLS 30 m read over the field cluster…), from the index's `sources`. Null when no NASA source is named.
String? sourceLabel(AppLocalizations l, List<String> sources) {
  final s = sources.join(' ');
  final labels = [
    if (s.contains('HLS')) l.srcHls,
    if (s.contains('OPERA')) l.srcOpera,
    if (s.contains('SMAP')) l.srcSmap,
    if (s.contains('ECOSTRESS')) l.srcEcostress,
    if (s.contains('NASADEM')) l.srcDem,
    if (s.contains('IMERG')) l.srcImerg,
    if (s.contains('POWER')) l.srcPower,
  ];
  return labels.isEmpty ? null : labels.join(' + ');
}

/// Ways to set the 4 priority sliders at setup and in quick settings: "Tự chỉnh theo ruộng" (null levels, the app
/// moves the sliders from the day's indices) and the catalog's named settings. Each as (label, sub, levels).
List<(String, String, Map<String, int>?)> priorityChoices(AppLocalizations l, KnowledgeCatalog? catalog) {
  Map<String, int>? preset(String id) => switch (catalog?.rotationScoring?.presets[id]) {
        final p? => {for (final e in p.entries) e.key.name: e.value},
        null => null,
      };
  return [
    (l.balanceAuto, l.balanceAutoSub, null),
    if (preset('loi_nhieu') case final p?) (l.balanceProfit, l.balanceProfitSub, p),
    if (preset('tot_cho_dat') case final p?) (l.balanceSoil, l.balanceSoilSub, p),
  ];
}

/// Whether the saved slider levels [saved] are the choice [levels] of [priorityChoices].
bool samePriority(Map<String, int>? saved, Map<String, int>? levels) =>
    saved == null || levels == null ? saved == levels : mapEquals(saved, levels);
