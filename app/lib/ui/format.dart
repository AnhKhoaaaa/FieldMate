import '../data/models.dart';
import '../domain/rules.dart';
import '../l10n/app_localizations.dart';

/// "1/10": Vietnamese day/month.
String dm(DateTime d) => '${d.day}/${d.month}';

/// Vietnamese number style, reusing the rule layer's formatter so screens and notifications print the same.
String vnNum(num v, {int decimals = 1}) => v is int ? '$v' : formatValue(double.parse(v.toStringAsFixed(decimals)));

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

/// "Nguồn: NASA POWER · ô ~50 km + …" for the indices [keys] that have a value, or null when none names NASA data.
String? sourcesLine(AppLocalizations l, DailyIndices data, List<String> keys) {
  final labels = <String>{
    for (final k in keys)
      if (data[k] case final i? when i.value != null)
        if (sourceLabel(l, i.sources) case final s?) ...s.split(' + '),
  };
  return labels.isEmpty ? null : l.scoreSources(labels.join(' + '));
}
