import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/rules.dart' show currentAppLocale;
import '../data/models.dart';
import 'action_rules.dart';
import 'rotation_scoring.dart';

/// Knowledge base bundled in the app: crops, indices, diseases, tasks and options.
/// Thresholds and wording live in JSON, never hard-coded (hard rule 2).
class KnowledgeCatalog {
  const KnowledgeCatalog({
    required this.crops,
    required this.indicators,
    required this.diseases,
    required this.tasks,
    this.transitions = const [],
    this.decisionLeadDays = 21,
    this.planCheckEarlyDays = 15,
    this.planCheckLateDays = 30,
    this.bannedTerms = const [],
    this.fallbackPlan,
    this.notifications = const NotificationSettings(),
    this.glossary = const {},
    this.soilRules = const [],
    this.rotationScoring,
  });

  final Map<String, CropInfo> crops;
  final Map<String, IndicatorInfo> indicators;
  final Map<String, DiseaseInfo> diseases;
  final List<TaskTemplate> tasks;

  /// Previous crop → next crop transition table (§5.3). Pairs not in the table are invalid.
  final List<Transition> transitions;

  /// How many days before the expected harvest the decision milestone is placed (§6.1).
  final int decisionLeadDays;

  /// Re-check of the picked crop (§3.4): look for signs from [planCheckEarlyDays] days before the expected sowing date;
  /// [planCheckLateDays] days past the sowing date with nothing seen records "no sowing sign seen".
  final int planCheckEarlyDays;
  final int planCheckLateDays;

  /// Technical terms that must not appear in farmer-facing text, except in underlined spans (§4.4, rule 6).
  final List<String> bannedTerms;

  /// Fixed sentence templates for the 3 plans when the AI result is unusable (§4.4).
  final FallbackPlanSpec? fallbackPlan;

  /// Bulletin time, time zone, threshold for the pinned notification (§7.2, N3).
  final NotificationSettings notifications;

  /// Hard-term explanation cards (§10), written by the team. Key is the code used in `[[code|text]]`.
  final Map<String, GlossaryEntry> glossary;

  /// Rules for the 3-level soil status of the soil ledger (§3.1), ordered from highest threshold to lowest.
  final List<SoilStateRule> soilRules;

  /// Settings of the multi-criteria rotation score (domain/rotation_engine.dart).
  final RotationScoring? rotationScoring;

  /// Knowledge base plus the action rule table ([rulesPath], knowledge/action_rules.dart).
  static Future<KnowledgeCatalog> load(AssetBundle bundle,
          {String path = 'assets/knowledge/catalog.json', String? rulesPath = 'assets/knowledge/action_rules.json'}) async =>
      KnowledgeCatalog.fromJson(
        jsonDecode(await bundle.loadString(path)) as Map<String, dynamic>,
        actionTable: rulesPath == null ? null : jsonDecode(await bundle.loadString(rulesPath)) as Map<String, dynamic>,
      );

  /// [actionTable]: action rule table; when present, its tasks are added after the catalog tasks.
  factory KnowledgeCatalog.fromJson(Map<String, dynamic> json, {Map<String, dynamic>? actionTable}) {
    Map<String, T> mapOf<T>(String key, T Function(String id, Map m) make) => {
          for (final e in (json[key] as Map? ?? const {}).entries)
            if (e.value is Map) e.key.toString(): make(e.key.toString(), e.value as Map),
        };
    return KnowledgeCatalog(
      crops: mapOf('crops', CropInfo.fromJson),
      indicators: mapOf(
        'indicators',
        (id, m) => IndicatorInfo(id, (m['name'] ?? id).toString(), m['term']?.toString(),
            windowDays: (m['window_days'] as num?)?.toInt(), warnBelow: m['warn_below'] as num?),
      ),
      diseases: mapOf('diseases', DiseaseInfo.fromJson),
      tasks: [
        for (final t in (json['tasks'] as List? ?? const []))
          if (t is Map) TaskTemplate.fromJson(t),
        if (actionTable != null)
          ...tasksFromActionTable(actionTable, crops: {for (final k in (json['crops'] as Map? ?? const {}).keys) '$k'}),
      ],
      transitions: [
        for (final t in (json['transitions'] as List? ?? const []))
          if (t is Map) Transition.fromJson(t),
      ],
      decisionLeadDays: ((json['decision'] as Map?)?['lead_days'] as num?)?.toInt() ?? 21,
      planCheckEarlyDays: ((json['decision'] as Map?)?['check_early_days'] as num?)?.toInt() ?? 15,
      planCheckLateDays: ((json['decision'] as Map?)?['check_late_days'] as num?)?.toInt() ?? 30,
      bannedTerms: [for (final t in (json['banned_terms'] as List? ?? const [])) t.toString()],
      fallbackPlan: json['fallback_plan'] is Map ? FallbackPlanSpec.fromJson(json['fallback_plan'] as Map) : null,
      notifications: json['notifications'] is Map
          ? NotificationSettings.fromJson(json['notifications'] as Map)
          : const NotificationSettings(),
      glossary: mapOf('glossary', GlossaryEntry.fromJson),
      soilRules: [
        for (final r in ((json['soil'] as Map?)?['state_rules'] as List? ?? const []))
          if (r is Map) SoilStateRule.fromJson(r),
      ]..sort((a, b) => b.minConsecutiveRice.compareTo(a.minConsecutiveRice)),
      rotationScoring: RotationScoring.fromJson(json['rotation_scoring']),
    );
  }

  /// Soil status. [status] is the pipeline's `soil_rest_status` (consecutive rice seasons and rest days together); when it
  /// matches a rule's code the app shows that, so the Soil Ledger and the AI read the same status. Otherwise falls back to
  /// the number of consecutive rice seasons. Null when there is no number or no rule in the catalog.
  SoilStateRule? soilState(num? consecutiveRice, {String? status}) =>
      soilRules.where((r) => status != null && r.code == status).firstOrNull ??
      (consecutiveRice == null ? null : soilRules.where((r) => consecutiveRice >= r.minConsecutiveRice).firstOrNull);

  Transition? transition(String from, String to) =>
      transitions.where((t) => t.from == from && t.to == to).firstOrNull;

  /// Display name of an index. New indices not yet in the catalog show their code.
  String indicatorName(String key) => indicators[key]?.name ?? key;

  String diseaseName(String id, [String? localeCode]) {
    final loc = localeCode ?? currentAppLocale;
    if (loc == 'en') {
      const enDiseases = {
        'dom_nau': 'Brown spot',
        'dao_on': 'Blast',
        'bac_la': 'Bacterial leaf blight',
        'dom_soc_vi_khuan': 'Bacterial leaf streak',
        'thoi_be': 'Sheath rot',
        'vang_la_chin_som': 'Yellow leaf',
        'kho_van': 'Sheath blight',
        'vang_lun': 'Rice grassy stunt',
        'lem_than': 'Grain rot',
      };
      if (enDiseases.containsKey(id)) return enDiseases[id]!;
    }
    return diseases[id]?.name ?? id;
  }

  String cropName(String id, [String? localeCode]) {
    final loc = localeCode ?? currentAppLocale;
    if (loc == 'en') {
      const enCrops = {
        'lua': 'Rice',
        'dau_xanh': 'Mung bean',
        'bap': 'Corn',
        'dua_leo': 'Cucumber',
        'kho_qua': 'Bitter melon',
        'dau_phong': 'Peanut',
        'me': 'Sesame',
        'dua_hau': 'Watermelon',
        'nghi_dat': 'Rest the field',
      };
      if (enCrops.containsKey(id)) return enCrops[id]!;
    }
    return crops[id]?.name ?? id;
  }

  /// Codes of concepts with an explanation card (§10): only these codes may be used in `[[code|text]]`.
  Set<String> get glossaryTerms => {for (final i in indicators.values) if (i.term != null) i.term!, ...glossary.keys};
}

/// An explanation card (§10.2): common name first, technical name second, 1–2 sentences,
/// and an example sentence with the farmer's own field numbers (filled in by fillTemplate).
class GlossaryEntry {
  const GlossaryEntry(this.id, this.name, this.text, {this.technical, this.example});

  final String id;
  final String name;
  final String? technical;
  final String text;
  final String? example;

  /// "Độ xanh của ruộng (NDVI)" (field greenness).
  String get title => technical == null || technical!.toLowerCase() == name.toLowerCase() ? name : '$name ($technical)';

  static GlossaryEntry fromJson(String id, Map m) => GlossaryEntry(
        id,
        (m['name'] ?? id).toString(),
        (m['text'] ?? '').toString(),
        technical: m['technical']?.toString(),
        example: m['example']?.toString(),
      );
}

class SoilStateRule {
  const SoilStateRule(this.minConsecutiveRice, this.label, this.level, {this.code});

  final int minConsecutiveRice;
  final String label;

  /// Value of the pipeline's `soil_rest_status` index for this level, e.g. "nghi_du".
  final String? code;

  /// "ok", "watch" or "act": the same 3 color levels as the field status.
  final String level;

  static SoilStateRule fromJson(Map m) => SoilStateRule(
        (m['min_consecutive_rice'] as num?)?.toInt() ?? 0,
        (m['label'] ?? '').toString(),
        (m['level'] ?? 'ok').toString(),
        code: m['code']?.toString(),
      );
}

class CropInfo {
  const CropInfo(this.id, this.name, this.stages,
      {this.sowWindows = const [], this.minLengthDays, this.maxLengthDays, this.profile, this.isFallow = false});

  final String id;
  final String name;
  final List<StageInfo> stages;

  /// Regional planting windows: the sowing date must fall in one of these ranges (§4.4, rule 3).
  final List<SowWindow> sowWindows;
  final int? minLengthDays;
  final int? maxLengthDays;

  /// Agronomic numbers of the crop for the rotation score; a strategy's own profile takes precedence.
  final StrategyProfile? profile;

  /// Managed fallow (rest the land, cover with straw): an option of the rotation table, not a crop to sow.
  /// It needs no irrigation water, so canal salinity cannot hurt it.
  final bool isFallow;

  factory CropInfo.fromJson(String id, Map m) {
    final len = m['length_days'] is List ? m['length_days'] as List : const [];
    return CropInfo(
      id,
      (m['name'] ?? id).toString(),
      [
        for (final s in (m['stages'] as List? ?? const []))
          if (s is Map) StageInfo(s['id'].toString(), (s['name'] ?? s['id']).toString(), (s['from_day'] as num?)?.toInt() ?? 0),
      ],
      sowWindows: [
        for (final w in (m['sow_windows'] as List? ?? const []))
          if (w is Map)
            if (SowWindow.tryParse((w['name'] ?? '').toString(), w['from']?.toString(), w['to']?.toString()) case final win?)
              win,
      ],
      minLengthDays: len.length == 2 ? (len[0] as num).toInt() : null,
      maxLengthDays: len.length == 2 ? (len[1] as num).toInt() : null,
      profile: StrategyProfile.fromJson(m['profile']),
      isFallow: m['fallow'] == true,
    );
  }

  String stageName(String? stageId, [String? localeCode]) {
    final loc = localeCode ?? currentAppLocale;
    if (loc == 'en') {
      const enStages = {
        'nay_mam': 'Germination',
        'de_nhanh': 'Tillering',
        'lam_dong': 'Panicle initiation',
        'tro_bong': 'Flowering',
        'chin': 'Ripening',
        'fallow': 'Fallow',
      };
      if (enStages.containsKey(stageId)) return enStages[stageId]!;
    }
    return stages.where((s) => s.id == stageId).map((s) => s.name).firstOrNull ?? (stageId ?? '');
  }
}

/// Day-of-year range as month-day; may wrap across the year end (e.g. 11-15 → 01-10).
class SowWindow {
  const SowWindow(this.name, this.fromMonth, this.fromDay, this.toMonth, this.toDay);

  final String name;
  final int fromMonth, fromDay, toMonth, toDay;

  static SowWindow? tryParse(String name, String? from, String? to) {
    final a = from?.split('-'), b = to?.split('-');
    if (a == null || b == null || a.length != 2 || b.length != 2) return null;
    final v = [...a, ...b].map(int.tryParse).toList();
    if (v.contains(null)) return null;
    return SowWindow(name, v[0]!, v[1]!, v[2]!, v[3]!);
  }

  bool contains(DateTime d) {
    final x = d.month * 100 + d.day, from = fromMonth * 100 + fromDay, to = toMonth * 100 + toDay;
    return from <= to ? (x >= from && x <= to) : (x >= from || x <= to);
  }
}

class StageInfo {
  const StageInfo(this.id, this.name, this.fromDay);

  final String id;
  final String name;
  final int fromDay;
}

class IndicatorInfo {
  const IndicatorInfo(this.id, this.name, this.term, {this.windowDays, this.warnBelow});

  final String id;
  final String name;

  /// Explanation card code (§10), if this name is a hard term.
  final String? term;

  /// Measurement window length, e.g. 10-day rain. Explanations may mention this number ("past 10 days").
  final int? windowDays;

  /// At or below this value the app says "worse", e.g. greenness gap versus neighboring fields.
  final num? warnBelow;
}

/// A disease catalog entry (§9.2). Disease card content is prewritten by the team, never AI-generated.
class DiseaseInfo {
  const DiseaseInfo(
    this.id,
    this.name, {
    this.what,
    this.look,
    this.now = const [],
    this.ifSeen,
    this.image,
    this.imageCredit,
    this.stages = const [],
    this.seasons = const [],
  });

  final String id;
  final String name;

  /// "What is this disease".
  final String? what;

  /// "How it looks".
  final String? look;

  /// "Do this now".
  final List<String> now;

  /// "If you already see it". No product names or doses (§9.5).
  final String? ifSeen;

  /// Disease image bundled in the app, e.g. `assets/knowledge/benh-dao-on.jpg`. Leave empty when no image with clear
  /// usage rights exists; the disease card then shows "Image pending".
  final String? image;

  /// Image source and license line, shown below the image.
  final String? imageCredit;

  /// Susceptible crop stage codes (risk_rule.stages in knowledge/benh.json).
  final List<String> stages;

  /// Seasons in the Mekong Delta where it is common, e.g. "Đông Xuân". Empty when unsourced.
  final List<String> seasons;

  /// Whether season [seasonName] (e.g. "Lúa Đông Xuân") is a season where this disease is common.
  bool commonIn(String? seasonName) => seasonName != null && seasons.any(seasonName.contains);

  static DiseaseInfo fromJson(String id, Map m) => DiseaseInfo(
        id,
        (m['name'] ?? id).toString(),
        what: m['what']?.toString(),
        look: m['look']?.toString(),
        now: [for (final s in (m['now'] as List? ?? const [])) s.toString()],
        ifSeen: m['if_seen']?.toString(),
        image: m['image']?.toString(),
        imageCredit: m['image_credit']?.toString(),
        stages: [for (final s in (m['stages'] as List? ?? const [])) s.toString()],
        seasons: [for (final s in (m['seasons'] as List? ?? const [])) s.toString()],
      );
}

/// A task trigger condition, e.g. water_deficit_7d >= 20.
class Condition {
  const Condition(this.index, this.op, this.value);

  final String index;
  final String op;
  final Object? value;

  factory Condition.fromJson(Map m) => Condition(m['index'].toString(), (m['op'] ?? '==').toString(), m['value']);
}

/// An option the farmer picks (§8.1), with the satellite sign used for self-check (§8.2).
class TaskOption {
  const TaskOption(this.id, this.label, {this.checkEvent, this.checkWithinDays, this.isSkip = false, this.short});

  final String id;
  final String label;

  String get localizedLabel {
    if (currentAppLocale == 'en') {
      const enOptions = {
        'rut_nuoc': 'Drain',
        'de_sau': 'Later',
        'khong_lam': 'Skip',
        'bom_ngay': 'Pump today',
        'cho_trieu': 'Wait for tide',
        'bom_tru': 'Pump & store',
        'dong_cong': 'Close sluice',
        'thao_can': 'Drain',
        'giu_nuoc_sau': 'Keep deep water',
        'cho_mua': 'Wait for rain',
        'sa_luon': 'Sow anyway',
      };
      if (enOptions.containsKey(id)) return enOptions[id]!;
    }
    return label;
  }

  /// Short label for the widget button, e.g. "Bơm hôm nay"; null uses [label].
  final String? short;

  String get shortLabel => short ?? label;

  /// Season event the satellite will see if this option is followed (contracts: season_events.type).
  /// Null means it cannot be checked directly, e.g. fertilizing (§8.2).
  final String? checkEvent;
  final int? checkWithinDays;

  /// The "Skip this time" option.
  final bool isSkip;

  bool get isCheckable => checkEvent != null;

  factory TaskOption.fromJson(Map m) {
    final check = m['check'] is Map ? m['check'] as Map : null;
    return TaskOption(
      m['id'].toString(),
      (m['label'] ?? m['id']).toString(),
      checkEvent: check?['event']?.toString(),
      checkWithinDays: (check?['within_days'] as num?)?.toInt(),
      isSkip: m['skip'] == true,
      short: m['short']?.toString(),
    );
  }
}

class TaskTemplate {
  const TaskTemplate({
    required this.id,
    required this.crop,
    required this.stages,
    required this.level,
    required this.title,
    required this.when,
    required this.reason,
    required this.options,
    this.icon,
    this.escalateLevel,
    this.escalateWhen = const [],
    this.daysInSeason,
    this.daysToHarvest,
    this.pendingData,
    this.action,
    this.fieldCheck,
    this.source,
    this.rules,
  });

  final String id;
  final String crop;

  /// Task taken from the action rule table (knowledge/action_rules.dart): nested AND/OR conditions, block, skip, escalate.
  /// Null for catalog tasks (whose [when] conditions are AND only).
  final RuleSet? rules;

  /// What to do, in plain words (`farmer_action` in the rule table). Shown on the task card.
  final String? action;

  /// What to look at in the field to be sure (`field_check` in the rule table).
  final String? fieldCheck;

  /// Source of the rule.
  final String? source;

  /// Only evaluated when the day in season is in [from, to], e.g. drying the field on days 30–40 after sowing.
  final (int, int)? daysInSeason;

  /// Only evaluated when [from, to] days remain to the expected harvest, e.g. draining 7–15 days before harvest.
  final (int, int)? daysToHarvest;

  /// Task waiting on data not yet available (e.g. salinity forecast): note why, so catalog readers know why it never shows.
  final String? pendingData;

  /// Task icon kind (N2): `nuoc`, `nuoc_ngot`, `bon_phan`, `phun`, `gat`, `gieo`, `lam_dat`,
  /// `tham_dong`. Missing or unknown uses the generic icon.
  final String? icon;

  /// Empty means every stage is evaluated. [restStage] means the field is resting (no season, not sown).
  final List<String> stages;

  static const restStage = 'nghi';
  final RiskLevel level;
  final String title;

  String get localizedTitle {
    if (currentAppLocale == 'en') {
      const enTitles = {
        'rut_nuoc_phoi_ruong': 'Drain the field',
        'cho_nuoc': 'Let water into the field',
        'tru_nuoc_ngot': 'Store fresh water',
        'thao_nuoc_truoc_gat': 'Drain before harvest',
        'han_nong_tro': 'Heat wave during flowering',
        'cho_mua_moi_sa': 'Wait for rain before sowing',
      };
      if (enTitles.containsKey(id)) return enTitles[id]!;
    }
    return title;
  }

  /// Every condition must hold to generate the task.
  final List<Condition> when;

  /// Escalate the alert if every condition in this list holds (e.g. RH2M ≥ 85% at heading with heat).
  final RiskLevel? escalateLevel;
  final List<Condition> escalateWhen;

  /// Reason with {index_code} or {index_code.normal} slots; code fills in computed numbers.
  final String reason;
  final List<TaskOption> options;

  TaskTemplate withLevel(RiskLevel nextLevel) => TaskTemplate(
        id: id,
        crop: crop,
        stages: stages,
        level: nextLevel,
        title: title,
        when: when,
        reason: reason,
        options: options,
        icon: icon,
        escalateLevel: escalateLevel,
        escalateWhen: escalateWhen,
        daysInSeason: daysInSeason,
        daysToHarvest: daysToHarvest,
        pendingData: pendingData,
        action: action,
        fieldCheck: fieldCheck,
        source: source,
        rules: rules,
      );

  /// Copy of the task keeping only options in [keep] (options with rule-table show conditions).
  TaskTemplate withOptions(List<TaskOption> keep) => TaskTemplate(
        id: id,
        crop: crop,
        stages: stages,
        level: level,
        title: title,
        when: when,
        reason: reason,
        options: keep,
        icon: icon,
        escalateLevel: escalateLevel,
        escalateWhen: escalateWhen,
        daysInSeason: daysInSeason,
        daysToHarvest: daysToHarvest,
        pendingData: pendingData,
        action: action,
        fieldCheck: fieldCheck,
        source: source,
        rules: rules,
      );

  factory TaskTemplate.fromJson(Map m) {
    final esc = m['escalate_when'] is Map ? m['escalate_when'] as Map : null;
    return TaskTemplate(
      id: m['id'].toString(),
      crop: (m['crop'] ?? '').toString(),
      stages: [for (final s in (m['stages'] as List? ?? const [])) s.toString()],
      level: riskLevelFromCode(m['level']),
      title: (m['title'] ?? m['id']).toString(),
      when: [
        for (final c in (m['when'] as List? ?? const []))
          if (c is Map) Condition.fromJson(c),
      ],
      reason: (m['reason'] ?? '').toString(),
      options: [
        for (final o in (m['options'] as List? ?? const []))
          if (o is Map) TaskOption.fromJson(o),
      ],
      icon: m['icon']?.toString(),
      escalateLevel: esc?['level'] != null ? riskLevelFromCode(esc!['level']) : null,
      escalateWhen: [
        for (final c in (esc?['conditions'] as List? ?? const []))
          if (c is Map) Condition.fromJson(c),
      ],
      daysInSeason: _range(m['days_in_season']),
      daysToHarvest: _range(m['days_to_harvest']),
      pendingData: m['pending_data']?.toString(),
    );
  }


  static (int, int)? _range(Object? v) =>
      v is List && v.length == 2 && v[0] is num && v[1] is num ? ((v[0] as num).toInt(), (v[1] as num).toInt()) : null;
}

/// A condition in the transition table: lock the branch, or open it with a note.
/// No [condition] means it always applies.
class Gate {
  const Gate({this.condition, this.reason, this.prep, this.lowerConfidence = false});

  final Condition? condition;

  /// Reason the branch is locked, shown to the farmer when the branch is faded.
  final String? reason;

  /// Line added to the plan's "Need to prepare".
  final String? prep;

  /// Lowers the plan's confidence by one level (§5.3).
  final bool lowerConfidence;

  factory Gate.fromJson(Map m) => Gate(
        condition: m['index'] == null ? null : Condition.fromJson(m),
        reason: m['reason']?.toString(),
        prep: m['prep']?.toString(),
        lowerConfidence: m['lower_confidence'] == true,
      );
}

class Transition {
  const Transition({
    required this.from,
    required this.to,
    required this.minFallowDays,
    this.locks = const [],
    this.cautions = const [],
    this.rotationHint,
    this.rotationHintText,
    this.rotationGain,
    this.note,
    this.source,
  });

  final String from;
  final String to;

  /// Minimum fallow days between two seasons (the Field Shift challenge asks when fields lie fallow).
  final int minFallowDays;
  final List<Gate> locks;
  final List<Gate> cautions;

  /// The rotation table's "Switch when" (§5.3): condition for the app to suggest this branch, the hint, and "What you gain".
  /// Same-crop branch (rice → rice): suggests leaving the current crop. Other-crop branch: suggests switching to it.
  final Condition? rotationHint;
  final String? rotationHintText;
  final String? rotationGain;
  final String? note;
  final String? source;

  factory Transition.fromJson(Map m) {
    final hint = m['rotation_hint'] is Map ? m['rotation_hint'] as Map : null;
    return Transition(
      from: m['from'].toString(),
      to: m['to'].toString(),
      minFallowDays: (m['min_fallow_days'] as num?)?.toInt() ?? 0,
      locks: [for (final g in (m['locks'] as List? ?? const [])) if (g is Map) Gate.fromJson(g)],
      cautions: [for (final g in (m['cautions'] as List? ?? const [])) if (g is Map) Gate.fromJson(g)],
      rotationHint: hint == null || hint['index'] == null ? null : Condition.fromJson(hint),
      rotationHintText: hint?['text']?.toString(),
      rotationGain: hint?['gain']?.toString(),
      note: m['note']?.toString(),
      source: m['source']?.toString(),
    );
  }
}

class FallbackPlanSpec {
  const FallbackPlanSpec({required this.evidenceLines, required this.confidenceReason, required this.variants});

  /// Index code → template sentence with a {code} slot for code to fill in.
  final Map<String, String> evidenceLines;
  final String confidenceReason;

  /// Current crop → template plans, in priority order.
  final Map<String, List<FallbackVariant>> variants;

  factory FallbackPlanSpec.fromJson(Map m) => FallbackPlanSpec(
        evidenceLines: {
          for (final e in (m['evidence_lines'] as Map? ?? const {}).entries) e.key.toString(): e.value.toString(),
        },
        confidenceReason: (m['confidence_reason'] ?? '').toString(),
        variants: {
          for (final e in (m['variants'] as Map? ?? const {}).entries)
            e.key.toString(): [
              for (final v in (e.value as List? ?? const []))
                if (v is Map) FallbackVariant.fromJson(v),
            ],
        },
      );
}

class FallbackVariant {
  const FallbackVariant({
    required this.id,
    required this.crop,
    required this.title,
    required this.fallowDays,
    required this.lengthDays,
    required this.evidence,
    required this.benefits,
    required this.soilBenefit,
    required this.risks,
    required this.infoGaps,
    required this.prep,
    this.isCurrent = false,
    this.profile,
    this.titleEn,
  });

  final String id;
  final String crop;
  final String title;

  /// English title for the language switch; null shows [title].
  final String? titleEn;
  final int fallowDays;
  final int lengthDays;

  /// Index codes in the preferred order for "Why do this" lines.
  final List<String> evidence;
  final List<String> benefits;
  final String soilBenefit;
  final List<String> risks;
  final List<String> infoGaps;
  final List<String> prep;
  final bool isCurrent;

  /// Agronomic numbers of this strategy (e.g. a salt-tolerant rice variety), over the crop's profile.
  final StrategyProfile? profile;

  factory FallbackVariant.fromJson(Map m) {
    List<String> strings(String k) => [for (final x in (m[k] as List? ?? const [])) x.toString()];
    return FallbackVariant(
      id: m['id'].toString(),
      crop: (m['crop'] ?? '').toString(),
      title: (m['title'] ?? '').toString(),
      titleEn: m['title_en']?.toString(),
      fallowDays: (m['fallow_days'] as num?)?.toInt() ?? 0,
      lengthDays: (m['length_days'] as num?)?.toInt() ?? 0,
      evidence: strings('evidence'),
      benefits: strings('benefits'),
      soilBenefit: (m['soil_benefit'] ?? '').toString(),
      risks: strings('risks'),
      infoGaps: strings('info_gaps'),
      prep: strings('prep'),
      isCurrent: m['current'] == true,
      profile: StrategyProfile.fromJson(m['profile']),
    );
  }
}

class NotificationSettings {
  const NotificationSettings({
    this.briefHour = 5,
    this.briefMinute = 30,
    this.timezone = 'Asia/Ho_Chi_Minh',
    this.pinnedSalinityFrom,
    this.remindAfterDays = 3,
  });

  final int briefHour;
  final int briefMinute;
  final String timezone;

  /// Forecast salinity at or above this level turns on the pinned notification (N3). Null never pins.
  final double? pinnedSalinityFrom;

  /// A task shown this many days in a row with no pick and no satellite sign is reminded once [unverified].
  final int remindAfterDays;

  /// Bulletin time in minutes from midnight (5:30 is 330).
  int get briefMinutes => briefHour * 60 + briefMinute;

  /// Copy with the farmer's bulletin time; null keeps the knowledge base default.
  NotificationSettings withBrief(int? minutes) => minutes == null
      ? this
      : NotificationSettings(
          briefHour: minutes ~/ 60,
          briefMinute: minutes % 60,
          timezone: timezone,
          pinnedSalinityFrom: pinnedSalinityFrom,
          remindAfterDays: remindAfterDays,
        );

  factory NotificationSettings.fromJson(Map m) {
    final parts = (m['brief_time'] ?? '05:30').toString().split(':');
    return NotificationSettings(
      briefHour: int.tryParse(parts.first) ?? 5,
      briefMinute: parts.length > 1 ? int.tryParse(parts[1]) ?? 30 : 30,
      timezone: (m['timezone'] ?? 'Asia/Ho_Chi_Minh').toString(),
      pinnedSalinityFrom: (m['pinned_salinity_from'] as num?)?.toDouble(),
      remindAfterDays: (m['remind_after_days'] as num?)?.toInt() ?? 3,
    );
  }
}
