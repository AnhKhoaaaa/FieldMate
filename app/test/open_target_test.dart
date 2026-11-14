import 'dart:convert';
import 'dart:io';

import 'package:app/app/open_request.dart';
import 'package:app/data/models.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/local_notifications.dart';
import 'package:app/platform/notification_plan.dart';
import 'package:app/platform/widget_actions.dart';
import 'package:app/platform/widget_snapshot.dart';
import 'package:app/ui/widgets/task_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  group('tên màn hình thông báo và widget gửi kèm', () {
    test('đọc được 4 loại', () {
      expect(parseOpenTarget('viec:cho_nuoc'), const OpenTarget(TargetKind.task, 'cho_nuoc'));
      expect(parseOpenTarget('benh:dao_on'), const OpenTarget(TargetKind.disease, 'dao_on'));
      expect(parseOpenTarget('moc'), const OpenTarget(TargetKind.plan));
      expect(parseOpenTarget('tien_do'), const OpenTarget(TargetKind.flow));
    });

    test('tên lạ hay thiếu mã thì không mở gì', () {
      for (final s in [null, '', 'viec:', ':abc', 'khac:abc', 'abc']) {
        expect(parseOpenTarget(s), isNull, reason: '$s');
      }
    });

    test('đường dẫn của widget', () {
      expect(openTargetFromUri(Uri.parse('trolymuavu://mo?man=viec%3Acho_nuoc')), const OpenTarget(TargetKind.task, 'cho_nuoc'));
      expect(openTargetFromUri(Uri.parse('trolymuavu://mo?man=tien_do')), const OpenTarget(TargetKind.flow));
      expect(openTargetFromUri(Uri.parse('trolymuavu://mo?man=')), isNull);
      expect(openTargetFromUri(Uri.parse('trolymuavu://chon?id=x')), isNull);
      expect(openTargetFromUri(null), isNull);
    });
  });

  group('chạm thông báo', () {
    test('chạm thân thông báo mở màn hình trong payload', () {
      expect(openTargetOf(null, 'viec:cho_nuoc'), 'viec:cho_nuoc');
      expect(openTargetOf('', 'benh:dao_on'), 'benh:dao_on');
    });

    test('nút "Xem 3 cách" mở màn hình 3 cách làm', () => expect(openTargetOf('moc', null), 'moc'));

    test('nút chọn phương án không mở app', () {
      expect(openTargetOf(chooseActionId('cho_nuoc', 'bom', DateTime(2026, 10, 1)), 'viec:cho_nuoc'), isNull);
    });

    test('thông báo không có payload thì không mở gì', () => expect(openTargetOf(null, null), isNull));
  });

  group('nút phương án trên widget', () {
    test('đường dẫn mang đúng mã nút, đọc lại được', () {
      final id = chooseActionId('cho_nuoc', 'bom', DateTime(2026, 10, 1));
      final uri = Uri.parse(widgetChoiceUri(id).toString());
      expect(parseWidgetChoice(uri), (taskId: 'cho_nuoc', optionId: 'bom', day: DateTime(2026, 10, 1)));
      // Kotlin encodes with Uri.encode: | becomes %7C.
      expect(parseWidgetChoice(Uri.parse('trolymuavu://chon?id=chon%7Ccho_nuoc%7Cbom%7C2026-10-01'))?.optionId, 'bom');
      expect(parseWidgetChoice(Uri.parse('trolymuavu://mo?man=moc')), isNull);
    });

    test('chọn xong thì widget bỏ nút, ghi đã chọn', () {
      final l = lookupAppLocalizations(const Locale('vi'));
      final m = widgetAfterChoice('Bơm nước vào hôm nay', l);
      expect(m[WidgetKeys.actionId], '');
      expect(m[WidgetKeys.actionLabel], '');
      expect(m[WidgetKeys.taskHint], 'Đã chọn: Bơm nước vào hôm nay. Vệ tinh sẽ tự kiểm.');
      expect(widgetAfterChoice(null, l).containsKey(WidgetKeys.taskHint), isFalse);
    });
  });

  group('dữ liệu chờ sẵn', () {
    final catalog = KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'));

    test('mỗi mẫu việc có loại biểu tượng; loại lạ dùng biểu tượng chung', () {
      for (final t in catalog.tasks) {
        expect(t.icon, isNotNull, reason: t.id);
        expect(taskIconData(t.icon), isNot(Icons.task_alt_rounded), reason: t.id);
      }
      expect(taskIconData('khong_co'), Icons.task_alt_rounded);
      expect(taskIconData(null), Icons.task_alt_rounded);
    });

    test('bệnh có ảnh thì đọc được đường dẫn ảnh và dòng ghi nguồn', () {
      final d = DiseaseInfo.fromJson('dao_on', {
        'name': 'Đạo ôn',
        'image': 'assets/knowledge/benh-dao-on.jpg',
        'image_credit': 'Ảnh: IRRI, CC BY',
      });
      expect(d.image, 'assets/knowledge/benh-dao-on.jpg');
      expect(d.imageCredit, 'Ảnh: IRRI, CC BY');
      expect(catalog.diseases['dao_on']!.image, 'assets/knowledge/benh-dao-on-1.webp');
    });

    test('lịch sử 15 vụ trong file chỉ số', () {
      final d = DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'));
      expect(d.seasonHistory, hasLength(15));
      expect(d.seasonHistory.where((s) => s.strawBurned), hasLength(4));
      expect(d.seasonHistory.where((s) => s.crop == 'bo_trong'), hasLength(1));
      // Matches the recorded indices: last 9 consecutive rice seasons, straw burned 4 times.
      final lastRice = d.seasonHistory.reversed.takeWhile((s) => s.crop == 'lua').length;
      expect(lastRice, d['consecutive_rice_seasons']!.number);
      expect(d['straw_burn_count']!.number, 4);
      // Satellite crop group with per-season confidence.
      final p = PastSeason.fromJson({'label': 'HT 2024', 'crop': 'chua_ro', 'confidence': {'level': 'thap', 'reason': 'ít ảnh'}});
      expect((p.crop, p.confidence!.level, p.confidence!.reason, p.strawBurned), ('chua_ro', ConfidenceLevel.thap, 'ít ảnh', false));
      expect(PastSeason.fromJson({'crop': 'lua'}).confidence, isNull);
      // Old files without this field still parse.
      expect(DailyIndices.fromJson({'date': '2026-10-01', 'indices': {}}).seasonHistory, isEmpty);
    });
  });
}
