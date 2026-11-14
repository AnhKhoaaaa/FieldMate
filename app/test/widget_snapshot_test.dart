import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:app/data/choice_store.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/domain/update_engine.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/notification_plan.dart';
import 'package:app/platform/services.dart';
import 'package:app/platform/widget_snapshot.dart';
import 'package:flutter_test/flutter_test.dart';

final _catalog = KnowledgeCatalog.fromJson(
    jsonDecode(File('assets/knowledge/catalog.json').readAsStringSync()) as Map<String, dynamic>);
final _l = lookupAppLocalizations(const Locale('vi'));
final _data = DailyIndices.fromJson(
    jsonDecode(File('assets/sample/daily-indices.example.json').readAsStringSync()) as Map<String, dynamic>);

Future<Map<String, Object>> _snap(DateTime day, {ChoiceStore? choices, DailyIndices? data}) async {
  final engine = UpdateEngine(
    source: MemoryIndicesSource([data ?? _data]),
    catalog: _catalog,
    notifications: RecordingNotificationService(),
    widget: RecordingWidgetBridge(),
    choiceStore: choices,
  );
  return widgetSnapshot(await engine.compute(day), _catalog, _l, now: DateTime(2026, 10, 1, 13, 5));
}

void main() {
  test('có việc: tên việc, nút phương án đầu tiên, mở đúng thẻ việc', () async {
    final s = await _snap(DateTime(2026, 10, 1));
    expect(s[WidgetKeys.title], 'Lúa · Làm đòng');
    expect(s[WidgetKeys.progress], 36);
    expect(s[WidgetKeys.progressText], 'ngày 35/95');
    expect(s[WidgetKeys.statusText], 'Cần để ý');
    expect(s[WidgetKeys.task], 'Cho nước vào ruộng');
    // Widget buttons use the option's short label (knowledge base, `short` field).
    expect(s[WidgetKeys.actionLabel], 'Bơm hôm nay');
    expect(s[WidgetKeys.action2Label], 'Chờ triều');
    expect(s[WidgetKeys.action3Label], 'Không làm');
    expect(parseChooseAction(s[WidgetKeys.action3Id] as String)?.optionId, 'khong');
    // Field-photo style: season name, task icon, progress bar ends, short day count.
    expect(s[WidgetKeys.season], 'Lúa Thu Đông');
    expect(s[WidgetKeys.taskIcon], 'nuoc');
    expect(s[WidgetKeys.progressStart], 'Gieo 27/8');
    expect(s[WidgetKeys.progressEnd], 'Gặt ~30/11');
    expect(s[WidgetKeys.dayShort], '35/95');
    expect(parseChooseAction(s[WidgetKeys.actionId] as String), (taskId: 'cho_nuoc', optionId: 'bom', day: DateTime(2026, 10, 1)));
    expect(s[WidgetKeys.open], 'viec:cho_nuoc');
    expect(s[WidgetKeys.updated], 'Cập nhật lúc 13:05');
  });

  test('đã chọn phương án thì không còn nút trên widget', () async {
    final s = await _snap(DateTime(2026, 10, 1), choices: MemoryChoiceStore()..save(Choice('cho_nuoc', 'bom', DateTime(2026, 10, 1))));
    expect(s[WidgetKeys.actionId], '');
  });

  test('tới mốc quyết định thì dòng việc đổi thành chọn cách làm vụ tới', () async {
    final s = await _snap(DateTime(2026, 11, 10));
    expect(s[WidgetKeys.task], 'Chọn cách làm vụ tới');
    expect(s[WidgetKeys.open], 'moc');
    // The subline says how long until harvest, so the widget is not empty.
    expect(s[WidgetKeys.taskHint], 'Còn khoảng 20 ngày là gặt.');
  });

  test('bệnh mức chuẩn bị trở lên lên dòng cảnh báo, chạm vào mở thẻ bệnh; mức theo dõi thì không', () async {
    expect((await _snap(DateTime(2026, 10, 1)))[WidgetKeys.alert], '');
    final j = jsonDecode(File('assets/sample/daily-indices.example.json').readAsStringSync()) as Map<String, dynamic>;
    (j['disease_risk'] as List).first
      ..['level'] = 'khan'
      ..['days_in_condition'] = 5;
    final s = await _snap(DateTime(2026, 10, 1), data: DailyIndices.fromJson(j));
    expect(s[WidgetKeys.alert], 'Dễ bị đạo ôn');
    expect(s[WidgetKeys.alertOpen], 'benh:dao_on');
    expect(s[WidgetKeys.alertUrgent], isTrue);
  });

  test('kiểu ảnh ruộng: ô thời tiết các ngày tới, ảnh bệnh, biểu tượng 3 nhánh khi tới mốc', () async {
    // Sample file lacks max temperature: no weather cells, never guessed.
    expect((await _snap(DateTime(2026, 10, 1)))[WidgetKeys.weather], '');
    final j = jsonDecode(File('assets/sample/daily-indices.example.json').readAsStringSync()) as Map<String, dynamic>;
    for (final (i, d) in ((j['forecast'] as Map)['days'] as List).indexed) {
      (d as Map)['t_max'] = 30.4 + i;
    }
    j['disease_risk'] = [
      {'disease': 'bac_la', 'level': 'chuan_bi', 'days_in_condition': 2, 'confidence': {'level': 'vua', 'reason': 'x'}},
    ];
    final s = await _snap(DateTime(2026, 10, 1), data: DailyIndices.fromJson(j));
    // Only days after the computation date.
    expect(s[WidgetKeys.weather], '2/10 24–31°|3/10 25–32°');
    expect(s[WidgetKeys.alertImage], 'assets/knowledge/benh-bac-la-1.webp');
    final moc = await _snap(DateTime(2026, 11, 10));
    expect(moc[WidgetKeys.taskIcon], 'moc');
    // At the milestone: no option buttons, a button to open the 3 plans instead.
    expect(moc[WidgetKeys.actionId], '');
    expect(moc[WidgetKeys.openLabel], 'Xem 3 cách');
    expect(moc[WidgetKeys.open], 'moc');
    expect((await _snap(DateTime(2026, 10, 1)))[WidgetKeys.openLabel], '');
  });

  test('bản web chỉ nhận đúng các khóa trong hợp đồng của bản web', () async {
    final s = await _snap(DateTime(2026, 10, 1));
    expect(s.keys.toSet().containsAll(webWidgetKeys), isTrue);
    expect(webWidgetKeys, isNot(contains(WidgetKeys.weather)));
  });

  test('số liệu cũ quá 2 ngày thì ghi chưa cập nhật được', () async {
    expect((await _snap(DateTime(2026, 10, 5)))[WidgetKeys.updated], 'Chưa cập nhật được, mở app khi có sóng');
  });

  test('chưa có số liệu', () async {
    final s = await _snap(DateTime(2026, 9, 1));
    expect(s[WidgetKeys.statusText], 'Chưa có số liệu');
    expect(s[WidgetKeys.title], 'Ruộng nghỉ giữa vụ');
  });

  test('mọi giá trị là chữ, số nguyên hoặc đúng/sai (kiểu home_widget lưu được)', () async {
    for (final v in (await _snap(DateTime(2026, 10, 1))).values) {
      expect(v is String || v is int || v is bool, isTrue);
    }
  });
}
