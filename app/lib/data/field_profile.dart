import 'dart:convert';

import 'package:sqflite/sqflite.dart';

/// Field the farmer picked during setup (§2.2, field picking step in §8.10 of
/// docs/03-thiet-ke/phong-cach-giao-dien.md). Everything here is "farmer reported".
class FieldProfile {
  const FieldProfile({
    this.name = '',
    this.corners = const [],
    this.areaM2,
    this.cropConfirmed,
    this.reportedCrop,
    this.reportedSowDate,
    this.briefMinutes,
    this.balance = 0.5,
    this.setupDone = false,
    this.bigText = false,
    this.fieldId,
  });

  final String name;

  /// 4 corners of the rectangle (latitude, longitude), clockwise.
  final List<(double lat, double lon)> corners;
  final double? areaM2;

  /// True: farmer confirmed the satellite-guessed crop. False: farmer said it is not. Null: not asked yet.
  final bool? cropConfirmed;

  /// Crop the farmer reported after tapping "Not this": `dau_xanh`, `bap` or `khac`. Recorded only, does not
  /// change the computation yet: the submission only runs for rice fields. Never overrides the satellite guess (§2.2).
  final String? reportedCrop;

  /// Sowing date reported by the farmer (middle of the chosen week), asked only when the satellite is unsure.
  /// Sent to the pipeline via the field contract (no field yet, see the task board).
  final DateTime? reportedSowDate;

  /// Morning bulletin time picked by the farmer, in minutes from midnight (5:30 is 330).
  /// Null uses the default time from the knowledge base (§7.2).
  final int? briefMinutes;

  /// The farmer's slider between "Lời nhiều" (0) and "Tốt cho đất" (1), used to rank the 3 plans
  /// (team decision 14/11/2026, replacing the "an_toan" / "loi_nhieu" choice of §2.2).
  final double balance;

  /// Older two-way priority, derived from [balance] for screens and the field contract that still use it:
  /// "loi_nhieu" toward profit, "an_toan" otherwise.
  String get priority => balance < 0.5 ? 'loi_nhieu' : 'an_toan';
  final bool setupDone;

  /// Large text (N2): scales text across the app by 1.25.
  final bool bigText;

  /// Server field id: the device id (anonymous sign-in uid) obtained after the first field upload.
  /// The pipeline writes the field's indices files to `fields/<id>/` on Hosting. Null until uploaded.
  final String? fieldId;

  FieldProfile copyWith({
    String? name,
    List<(double, double)>? corners,
    double? areaM2,
    bool? cropConfirmed,
    String? reportedCrop,
    DateTime? reportedSowDate,
    int? briefMinutes,
    double? balance,
    String? priority,
    bool? setupDone,
    bool? bigText,
    String? fieldId,
  }) =>
      FieldProfile(
        name: name ?? this.name,
        corners: corners ?? this.corners,
        areaM2: areaM2 ?? this.areaM2,
        cropConfirmed: cropConfirmed ?? this.cropConfirmed,
        reportedCrop: reportedCrop ?? this.reportedCrop,
        reportedSowDate: reportedSowDate ?? this.reportedSowDate,
        briefMinutes: briefMinutes ?? this.briefMinutes,
        balance: balance ?? (priority == null ? this.balance : balanceFromPriority(priority)),
        setupDone: setupDone ?? this.setupDone,
        bigText: bigText ?? this.bigText,
        fieldId: fieldId ?? this.fieldId,
      );

  Map<String, Object?> toJson() => {
        'name': name,
        'corners': [for (final (lat, lon) in corners) [lat, lon]],
        'area_m2': areaM2,
        'crop_confirmed': cropConfirmed,
        'reported_crop': reportedCrop,
        'reported_sow_date': reportedSowDate?.toIso8601String().substring(0, 10),
        'brief_minutes': briefMinutes,
        'balance': balance,
        'setup_done': setupDone,
        'big_text': bigText,
        'field_id': fieldId,
      };

  factory FieldProfile.fromJson(Map<String, dynamic> j) => FieldProfile(
        name: (j['name'] ?? '').toString(),
        corners: [
          for (final c in (j['corners'] as List? ?? const []))
            if (c is List && c.length == 2 && c[0] is num && c[1] is num) ((c[0] as num).toDouble(), (c[1] as num).toDouble()),
        ],
        areaM2: (j['area_m2'] as num?)?.toDouble(),
        cropConfirmed: j['crop_confirmed'] as bool?,
        reportedCrop: j['reported_crop'] as String?,
        reportedSowDate: j['reported_sow_date'] is String ? DateTime.tryParse(j['reported_sow_date'] as String) : null,
        briefMinutes: (j['brief_minutes'] as num?)?.toInt(),
        balance: j['balance'] is num ? (j['balance'] as num).toDouble() : balanceFromPriority(j['priority']?.toString()),
        setupDone: j['setup_done'] == true,
        bigText: j['big_text'] == true,
        fieldId: j['field_id'] as String?,
      );
}

/// Slider position for the older two-way priority: "loi_nhieu" is the profit end, anything else the middle.
double balanceFromPriority(String? priority) => priority == 'loi_nhieu' ? 0 : 0.5;

/// Field file per `contracts/field.example.json` (0.1.1) built from the on-device profile: boundary and
/// the "farmer reported" part for the pipeline. The demo uses a hand-written sample field.
/// [guessedCrop] is the crop the satellite guessed during setup.
Map<String, Object?> fieldContractJson(FieldProfile p, {required String fieldId, String? guessedCrop}) {
  final n = p.corners.length;
  String? day(DateTime? d) => d?.toIso8601String().substring(0, 10);
  return {
    'schema_version': '0.1.1',
    'field_id': fieldId,
    'name': p.name,
    'boundary': {
      'corners': [for (final (lat, lon) in p.corners) {'lat': lat, 'lon': lon}],
    },
    if (n > 0)
      'centroid': {
        'lat': p.corners.map((c) => c.$1).reduce((a, b) => a + b) / n,
        'lon': p.corners.map((c) => c.$2).reduce((a, b) => a + b) / n,
      },
    if (p.areaM2 != null) 'area_ha': p.areaM2! / 10000,
    'farmer_reported': {
      'crop_confirmed': p.cropConfirmed == true ? guessedCrop : null,
      'reported_crop': p.reportedCrop,
      'sow_date': day(p.reportedSowDate),
      'priority': p.priority,
    },
  };
}

/// Whether the info sent to the pipeline changed (boundary, area, farmer-reported part).
bool fieldChanged(FieldProfile? before, FieldProfile after) =>
    before == null ||
    jsonEncode(fieldContractJson(before, fieldId: '')) != jsonEncode(fieldContractJson(after, fieldId: ''));

abstract interface class FieldProfileStore {
  Future<FieldProfile> load();
  Future<void> save(FieldProfile profile);
}

class MemoryFieldProfileStore implements FieldProfileStore {
  MemoryFieldProfileStore([this._profile = const FieldProfile()]);

  FieldProfile _profile;

  @override
  Future<FieldProfile> load() async => _profile;

  @override
  Future<void> save(FieldProfile profile) async => _profile = profile;
}

class SqfliteFieldProfileStore implements FieldProfileStore {
  /// [dbFactory] and [dbPath] let tests run with an in-memory database.
  SqfliteFieldProfileStore({this.dbFactory, this.dbPath});

  final DatabaseFactory? dbFactory;
  final String? dbPath;
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final factory = dbFactory ?? databaseFactory;
    final path = dbPath ?? '${await factory.getDatabasesPath()}/tro_ly_mua_vu_field.db';
    return _db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute('CREATE TABLE field_profile(id INTEGER PRIMARY KEY, json TEXT NOT NULL)'),
      ),
    );
  }

  @override
  Future<FieldProfile> load() async {
    final db = await _open();
    final rows = await db.query('field_profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return const FieldProfile();
    return FieldProfile.fromJson(jsonDecode(rows.single['json'] as String) as Map<String, dynamic>);
  }

  @override
  Future<void> save(FieldProfile profile) async {
    final db = await _open();
    await db.insert('field_profile', {'id': 1, 'json': jsonEncode(profile.toJson())},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> close() async => _db?.close();
}
