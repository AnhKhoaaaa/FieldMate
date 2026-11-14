import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:app/data/field_profile.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/background.dart';
import 'package:app/platform/notification_plan.dart';
import 'package:app/platform/services.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final _catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));
final _l = lookupAppLocalizations(const Locale('vi'));

Future<NotifPlan> _brief({int? briefMinutes, DateTime? now}) async {
  final engine = UpdateEngine(
    source: MemoryIndicesSource([DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'))]),
    catalog: _catalog,
    notifications: RecordingNotificationService(),
    widget: RecordingWidgetBridge(),
  );
  final r = await engine.compute(DateTime(2026, 10, 1));
  return planNotifications(r, _catalog, _l, now: now ?? DateTime(2026, 10, 1, 13), briefMinutes: briefMinutes)
      .firstWhere((p) => p.kind == NotifKind.brief);
}

void main() {
  group('giờ bản tin', () {
    test('mặc định theo kho tri thức (5:30); nông hộ chọn giờ khác thì hẹn theo giờ đó', () async {
      expect(_catalog.notifications.briefMinutes, 330);
      expect((await _brief()).at, DateTime(2026, 10, 2, 5, 30));
      expect((await _brief(briefMinutes: 360)).at, DateTime(2026, 10, 2, 6));
      // Before the chosen time: schedule for this morning.
      expect((await _brief(briefMinutes: 390, now: DateTime(2026, 10, 1, 6))).at, DateTime(2026, 10, 1, 6, 30));
    });

    test('bản tin ghi số liệu tính đến ngày nào', () async {
      expect((await _brief()).body, endsWith('Số liệu tính đến: thời tiết 30/9, ảnh vệ tinh 28/9'));
    });

    test('lưu và đọc lại giờ bản tin trong hồ sơ thửa', () {
      final p = FieldProfile.fromJson(const FieldProfile(briefMinutes: 300).toJson());
      expect(p.briefMinutes, 300);
      expect(FieldProfile.fromJson(const FieldProfile().toJson()).briefMinutes, isNull);
    });
  });

  group('lịch chạy nền canh trước giờ bản tin', () {
    test('chạy 1 tiếng trước giờ bản tin, hôm nay nếu chưa qua, không thì sáng mai', () {
      expect(delayToNextRun(DateTime(2026, 10, 1, 3), 330), const Duration(hours: 1, minutes: 30));
      expect(delayToNextRun(DateTime(2026, 10, 1, 5), 330), const Duration(hours: 23, minutes: 30));
      expect(delayToNextRun(DateTime(2026, 10, 1, 4, 30), 330), const Duration(hours: 24));
      expect(delayToNextRun(DateTime(2026, 10, 1, 22), 360), const Duration(hours: 7));
      // Very early bulletin (0:30): background run at 23:30 the day before.
      expect(delayToNextRun(DateTime(2026, 10, 1, 22), 30), const Duration(hours: 1, minutes: 30));
    });

    test('mỗi giờ bản tin một tên lịch, để đổi giờ thì gỡ được lịch cũ', () {
      expect(periodicIdFor(330), isNot(periodicIdFor(360)));
      expect(periodicIdFor(330), periodicIdFor(330));
    });
  });

  group('file thửa gửi pipeline', () {
    test('cùng các khóa với file mẫu trong contracts/', () {
      final example = _json('../contracts/field.example.json');
      final p = FieldProfile(
        name: 'Ruộng nhà mình',
        corners: const [(10.0, 105.0), (10.0, 105.001), (9.999, 105.001), (9.999, 105.0)],
        areaM2: 1200,
        cropConfirmed: true,
        weights: const {'salinity': 5, 'water': 4, 'soil': 2, 'profit': 10},
      );
      final j = fieldContractJson(p, fieldId: 'thua-mau', guessedCrop: 'lua');
      expect(j['schema_version'], example['schema_version']);
      expect((j['boundary'] as Map)['corners'], hasLength(4));
      expect((j['centroid'] as Map)['lat'], closeTo(9.9995, 1e-9));
      expect(j['area_ha'], closeTo(0.12, 1e-9));
      final reported = j['farmer_reported'] as Map;
      expect(reported.keys.toSet(), (example['farmer_reported'] as Map).keys.where((k) => !k.startsWith('_')).toSet());
      expect(reported['crop_confirmed'], 'lua');
    });

    test('nông hộ bấm "Không phải": không xác nhận cây vệ tinh, ghi cây và ngày gieo nông hộ báo', () {
      final p = FieldProfile(cropConfirmed: false, reportedCrop: 'bap', reportedSowDate: DateTime(2026, 9, 10));
      final reported = fieldContractJson(p, fieldId: 'thua-mau', guessedCrop: 'lua')['farmer_reported'] as Map;
      expect(reported['crop_confirmed'], isNull);
      expect(reported['reported_crop'], 'bap');
      expect(reported['sow_date'], '2026-09-10');
    });
  });
}
