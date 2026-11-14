import '../data/models.dart';
import '../domain/decision.dart';
import '../knowledge/catalog.dart';
import 'plan_options.dart';

/// Rules the code checks after the AI returns 3 plans (§4.4). [structure] is an extra rule
/// for the format in §4.2–4.3: exactly 3 plans A, B, C, each with 2–3 reason lines.
enum PlanRule {
  structure,

  /// Rule 1: the proposed crop is in the crop catalog.
  cropInCatalog,

  /// Rule 2: the crop switch is valid per the transition table, the branch is not locked, enough fallow days.
  validTransition,

  /// Rule 3: sowing and harvest dates fall within the crop's planting window.
  seasonWindow,

  /// Rule 4: every number matches a number the code provided.
  numbersMatch,

  /// Rule 5: plan A is the current practice.
  optionAIsCurrent,

  /// Rule 6: every "Why do this" line is tied to an index, with no banned terms outside underlined spans.
  evidenceGrounded,
}

class Violation {
  const Violation(this.rule, this.message, {this.optionKey});

  final PlanRule rule;
  final String? optionKey;

  /// Error description sent back to the AI when asking for a redraft; never shown to the farmer.
  final String message;

  @override
  String toString() => '[${rule.name}${optionKey == null ? '' : ' ${optionKey!}'}] $message';
}

/// Checks the 3 plans. An empty list means all 6 rules pass.
List<Violation> validatePlan(
  PlanOptions plan, {
  required KnowledgeCatalog catalog,
  required DailyIndices data,
  required String currentCrop,
}) {
  final out = <Violation>[];
  final keys = plan.options.map((o) => o.key).toList();
  if (plan.options.length != 3 || !(keys.toSet().containsAll(['A', 'B', 'C']))) {
    out.add(Violation(PlanRule.structure, 'Phải có đúng 3 cách A, B, C; đang có: ${keys.join(', ')}'));
  }

  final current = plan.options.where((o) => o.isCurrentPractice).toList();
  final a = plan.options.where((o) => o.key == 'A').firstOrNull;
  if (current.length != 1 || current.single.key != 'A' || a?.crop != currentCrop) {
    out.add(Violation(PlanRule.optionAIsCurrent, 'Cách A phải là cách đang làm (cây $currentCrop), và chỉ cách A được đánh dấu là cách đang làm'));
  }

  final currentHarvest = milestoneFor(data.season, leadDays: catalog.decisionLeadDays)?.harvestOn;
  final allowed = _AllowedFacts.from(plan, catalog, data, currentHarvest, currentCrop);

  for (final o in plan.options) {
    void add(PlanRule r, String m) => out.add(Violation(r, m, optionKey: o.key));

    if (o.evidence.length < 2 || o.evidence.length > 3) add(PlanRule.structure, 'Cần 2–3 dòng "Vì sao nên làm", đang có ${o.evidence.length}');
    final cal = o.calendar;
    if (cal == null) add(PlanRule.structure, 'Thiếu lịch làm (ngày gieo, ngày gặt, số ngày ruộng bỏ trống)');

    final crop = catalog.crops[o.crop];
    if (crop == null) {
      add(PlanRule.cropInCatalog, 'Cây "${o.crop}" không có trong kho cây');
    }

    final t = catalog.transition(currentCrop, o.crop);
    if (t == null) {
      add(PlanRule.validTransition, 'Không có cặp $currentCrop → ${o.crop} trong bảng chuyển đổi');
    } else {
      final b = checkTransition(t, data);
      if (b.status == BranchStatus.locked) add(PlanRule.validTransition, 'Nhánh $currentCrop → ${o.crop} đang bị khóa: ${b.lockReasons.join('; ')}');
      if (cal != null && currentHarvest != null && _days(currentHarvest, cal.sow) < t.minFallowDays) {
        add(PlanRule.validTransition, 'Ruộng phải bỏ trống ít nhất ${t.minFallowDays} ngày sau gặt ${_dm(currentHarvest)}');
      }
    }

    if (cal != null && crop != null) {
      if (crop.sowWindows.isNotEmpty && !crop.sowWindows.any((w) => w.contains(cal.sow))) {
        add(PlanRule.seasonWindow, 'Ngày gieo ${_dm(cal.sow)} nằm ngoài cửa sổ thời vụ của ${crop.name}');
      }
      final len = _days(cal.sow, cal.harvest);
      if (len <= 0 || (crop.minLengthDays != null && len < crop.minLengthDays!) || (crop.maxLengthDays != null && len > crop.maxLengthDays!)) {
        add(PlanRule.seasonWindow, 'Vụ ${crop.name} dài $len ngày, ngoài khoảng ${crop.minLengthDays}–${crop.maxLengthDays} ngày');
      }
      if (currentHarvest != null && cal.fallowDays != _days(currentHarvest, cal.sow)) {
        add(PlanRule.seasonWindow, 'Số ngày bỏ trống ghi ${cal.fallowDays}, nhưng từ gặt ${_dm(currentHarvest)} tới gieo ${_dm(cal.sow)} là ${_days(currentHarvest, cal.sow)} ngày');
      }
    }

    for (final text in o.texts) {
      for (final bad in allowed.unknownTokens(text)) {
        add(PlanRule.numbersMatch, '"$bad" trong "$text" không khớp số nào code đã đưa');
      }
    }

    for (final text in o.texts) {
      for (final m in _underline.allMatches(text)) {
        if (!catalog.glossaryTerms.contains(m.group(1))) {
          add(PlanRule.evidenceGrounded, 'Gạch chân "${m.group(0)}" không phải chữ khó có thẻ giải thích (chỉ dùng mã: ${(catalog.glossaryTerms.toList()..sort()).join(', ')})');
        }
      }
    }

    for (final e in o.evidence) {
      if (data[e.index] == null) add(PlanRule.evidenceGrounded, 'Dòng "${e.text}" dựa vào chỉ số "${e.index}" không có trong số liệu');
      final term = _bannedTerm(e.text, catalog.bannedTerms);
      if (term != null) add(PlanRule.evidenceGrounded, 'Dòng "${e.text}" dùng chữ cấm "$term" mà không gạch chân');
    }
  }
  return out;
}

/// Numbers and dates allowed in the text: index values, normal-year values and confidence reasons,
/// measurement window lengths from the knowledge base, and the plans' own calendars.
class _AllowedFacts {
  _AllowedFacts(this.numbers, this.dates, this.phrases);

  final List<num> numbers;
  final Set<int> dates; // month * 100 + day

  /// Sentences with numbers from the rotation table (agronomy, sourced), e.g. "Tiết kiệm 50–65% nước so với lúa.".
  /// If the AI copies the whole sentence its numbers are accepted; lifting a number for use elsewhere ("lời 30%") is still caught.
  final List<String> phrases;

  factory _AllowedFacts.from(PlanOptions plan, KnowledgeCatalog catalog, DailyIndices data, DateTime? currentHarvest, String currentCrop) {
    final nums = <num>[];
    // Season numbers in the indices file (season length, day number) are also provided by code.
    for (final v in [data.season?.expectedLengthDays, data.season?.dayInSeason]) {
      if (v != null) nums.add(v);
    }
    for (final ind in data.indices.values) {
      for (final v in [ind.number, ind.normal]) {
        if (v == null) continue;
        nums.addAll([v, v.abs()]);
        // Familiar units (§4.3): greenness 0,61 is said as "6,1 trên 10" (6.1 out of 10).
        if (ind.unit.isEmpty && v.abs() <= 1) nums.addAll([v * 10, v * 100]);
      }
      nums.addAll(_numbersIn(ind.confidence.reason));
    }
    for (final i in catalog.indicators.values) {
      if (i.windowDays != null) nums.add(i.windowDays!);
      // Numbers inside index names are also provided by code, e.g. "Ngày nóng trên 35 °C".
      nums.addAll(_numbersIn(i.name));
    }
    // Rotation table (given to the AI via `branches`): minimum fallow days, and sentences with numbers (copied whole).
    final phrases = <String>[];
    for (final t in catalog.transitions.where((t) => t.from == currentCrop)) {
      nums.add(t.minFallowDays);
      for (final s in [t.rotationHintText, t.rotationGain, for (final g in [...t.locks, ...t.cautions]) ...[g.reason, g.prep]]) {
        if (s == null || _numbersIn(s).isEmpty) continue;
        phrases.add(s);
        // Each sentence in the paragraph may also be copied on its own.
        phrases.addAll(s.split(RegExp(r'(?<=\.)\s+')).where((x) => _numbersIn(x).isNotEmpty));
      }
    }
    phrases.sort((a, b) => b.length.compareTo(a.length));
    final dates = <DateTime?>[data.date, data.season?.sowDate, currentHarvest, plan.decisionDate, ...data.dataAsOf.values];
    for (final o in plan.options) {
      final c = o.calendar;
      if (c == null) continue;
      nums.add(c.fallowDays);
      // Season length derived from the plan's own calendar (rule 3 already checked it is within the crop's range).
      nums.add(_days(c.sow, c.harvest));
      dates.addAll([c.landPrep, c.sow, c.harvest]);
    }
    return _AllowedFacts(nums, {for (final d in dates) if (d != null) d.month * 100 + d.day}, phrases);
  }

  /// Returns the dates and numbers in [text] that match no provided fact.
  List<String> unknownTokens(String text) {
    final bad = <String>[];
    // Underlined spans [[code|text]] keep only the visible text.
    var t = text.replaceAllMapped(_underline, (m) => m.group(2)!);
    for (final p in phrases) {
      t = t.replaceAll(p, ' ');
    }
    t = t.replaceAllMapped(RegExp(r'(\d{1,2})/(\d{1,2})(?:/\d{2,4})?'), (m) {
      final key = int.parse(m.group(2)!) * 100 + int.parse(m.group(1)!);
      if (!dates.contains(key)) bad.add(m.group(0)!);
      return ' ';
    });
    // "tháng 2" (February) is a month name, not a data value.
    t = t.replaceAllMapped(RegExp(r'tháng (\d{1,2})\b'), (m) {
      final n = int.parse(m.group(1)!);
      if (n < 1 || n > 12) bad.add(m.group(0)!);
      return ' ';
    });
    for (final m in _number.allMatches(t)) {
      final token = m.group(0)!;
      if (!_matches(token)) bad.add(token);
    }
    return bad;
  }

  bool _matches(String token) {
    final x = _parse(token);
    final decimals = _decimals(token);
    final step = decimals == 0 ? 1.0 : 1 / _pow10(decimals);
    // Allow rounding to exactly the digits the AI wrote: 0,61 written as "0,6" still matches.
    return numbers.any((v) => (x - v).abs() <= step / 2 + 1e-9);
  }
}

final _underline = RegExp(r'\[\[([a-z0-9_]+)\|([^\]]*)\]\]');

/// Vietnamese number style: "1.000" is one thousand, "0,6" is zero point six. The AI sometimes writes
/// English-style "0.6": a dot not followed by exactly 3 digits is read as a decimal point.
final _number = RegExp(r'\d{1,3}(?:\.\d{3})+(?:,\d+)?(?!\d)|\d+[.,]\d+|\d+');
final _thousands = RegExp(r'^\d{1,3}(?:\.\d{3})+(?:,\d+)?$');

num _parse(String token) => _thousands.hasMatch(token)
    ? num.parse(token.replaceAll('.', '').replaceAll(',', '.'))
    : num.parse(token.replaceAll(',', '.'));

int _decimals(String token) {
  if (_thousands.hasMatch(token)) return token.contains(',') ? token.split(',').last.length : 0;
  final sep = token.contains(',') ? ',' : (token.contains('.') ? '.' : null);
  return sep == null ? 0 : token.split(sep).last.length;
}

List<num> _numbersIn(String text) => [for (final m in _number.allMatches(text)) _parse(m.group(0)!)];

double _pow10(int n) => [1.0, 10.0, 100.0, 1000.0, 10000.0][n.clamp(0, 4)];

String? _bannedTerm(String text, List<String> terms) {
  final t = text.replaceAll(_underline, ' ');
  for (final term in terms) {
    final re = RegExp('(?<![\\p{L}\\p{N}])${RegExp.escape(term)}(?![\\p{L}\\p{N}])', unicode: true, caseSensitive: false);
    if (re.hasMatch(t)) return term;
  }
  return null;
}

int _days(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

String _dm(DateTime d) => '${d.day}/${d.month}';
