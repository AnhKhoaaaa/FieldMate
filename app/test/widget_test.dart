import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:app/app/open_request.dart';
import 'package:app/app/providers.dart';
import 'package:app/core/clock.dart';
import 'package:app/data/choice_store.dart';
import 'package:app/data/decision_store.dart';
import 'package:app/data/field_profile.dart';
import 'package:app/data/hosting_syncer.dart';
import 'package:app/data/indices_cache.dart';
import 'package:app/data/indices_source.dart';
import 'package:app/data/models.dart';
import 'package:app/data/task_log.dart';
import 'package:app/knowledge/catalog.dart';
import 'package:app/knowledge/english.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/main.dart';
import 'package:app/platform/services.dart';
import 'package:app/ui/map/geocoder.dart';
import 'package:app/ui/app_shell.dart';
import 'package:app/ui/map/map_config.dart';
import 'package:app/ui/screens/plan_screen.dart';
import 'package:app/ui/tabs/tab_frame.dart';
import 'package:app/ui/widgets/term_text.dart';
import 'package:app/ui/screens/disease_screen.dart';
import 'package:app/ui/screens/task_screen.dart';
import 'package:app/ui/setup/setup_screen.dart';
import 'package:app/ui/widgets/glass.dart';
import 'package:app/ui/widgets/task_icon.dart';
import 'package:latlong2/latlong.dart' show LatLng;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Sample indices file, editable before feeding the app (e.g. drop keys to test the no-data state).
Map<String, dynamic> _sample([void Function(Map<String, dynamic> json)? edit]) {
  final j = _json('assets/sample/daily-indices.example.json');
  edit?.call(j);
  return j;
}

/// Read data straight from files instead of rootBundle: rootBundle hangs on the second widget test
/// in the same file. The map loads no tiles and asks for no location (tests have no network).
Widget _app({
  required bool sampleData,
  DateTime? day,
  bool setupDone = true,
  bool demo = false,
  DecisionStore? decisions,
  void Function(Map<String, dynamic> json)? editData,
  FieldProfileStore? profiles,
  bool? native,
}) =>
    ProviderScope(
      overrides: [
        if (native != null) platformServicesProvider.overrideWithValue(native),
        demoModeProvider.overrideWithValue(demo),
        clockProvider.overrideWithValue(FixedClock(day ?? DateTime(2026, 10, 1))),
        catalogProvider.overrideWith((ref) async => KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'))),
        indicesSourceProvider.overrideWithValue(
            MemoryIndicesSource([DailyIndices.fromJson(_sample(editData))])),
        choiceStoreProvider.overrideWithValue(MemoryChoiceStore()),
        decisionStoreProvider.overrideWithValue(decisions ?? MemoryDecisionStore()),
        taskLogProvider.overrideWithValue(MemoryTaskLog()),
        notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
        widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
        fieldUploaderProvider.overrideWithValue(RecordingFieldUploader()),
        usingSampleDataProvider.overrideWithValue(sampleData),
        fieldProfileStoreProvider.overrideWithValue(profiles ?? MemoryFieldProfileStore(FieldProfile(setupDone: setupDone))),
        mapTilesEnabledProvider.overrideWithValue(false),
        locateProvider.overrideWithValue(() async => null),
        geocoderProvider.overrideWithValue(_FakeGeocoder()),
      ],
      child: const TroLyMuaVuApp(),
    );

/// Fake address search: tests have no network.
class _FakeGeocoder implements Geocoder {
  @override
  String get attribution => '© OpenStreetMap contributors';

  @override
  Future<List<Place>> search(String query) async => [
        const Place(name: 'Xã A, huyện B', point: LatLng(10.03, 105.77)),
        const Place(name: 'Xã A, huyện C', point: LatLng(10.1, 105.8)),
      ];
}

/// Phone-sized screen (360 × 780) to catch text overflow at narrow widths.
void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Scroll [f] to the top of the screen so it is not under the floating navigation bar.
Future<void> _scrollTo(WidgetTester tester, Finder f) async {
  // Lists only build what is near the screen: scroll until [f] is built, then bring it to the top.
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).hitTestable().first);
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

/// Tap the start of the text: underlined text only takes taps on the text itself, not the whole cell.
Future<void> _tapTextStart(WidgetTester tester, Finder f) => tester.tapAt(tester.getTopLeft(f) + const Offset(12, 10));

/// Round button in the middle of the navigation bar.
final _centerButton = find.byTooltip('3 cách làm');

final _vi = RegExp(r'[ăâđêôơưàáảãạằắẳẵặầấẩẫậèéẻẽẹềếểễệìíỉĩịòóỏõọồốổỗộờớởỡợùúủũụừứửữựỳýỷỹỵ]', caseSensitive: false);

final _arbVi = _json('lib/l10n/app_vi.arb');
final _arbEn = _json('lib/l10n/app_en.arb');
String _en(String vi) => _arbEn[_arbVi.entries.firstWhere((e) => e.value == vi).key] as String;

EnglishText _english() {
  final j = _json('assets/knowledge/translations_en.json');
  return EnglishText(
    phrases: {for (final e in (j['phrases'] as Map).entries) e.key.toString(): e.value.toString()},
    templates: [for (final t in j['data_templates'] as List) (vi: t['vi'].toString(), en: t['en'].toString())],
  );
}

Widget _enApp(EnglishText en, {required DateTime day, required DailyIndices data, bool setupDone = true, bool demo = false, bool big = false}) => ProviderScope(
  overrides: [
    demoModeProvider.overrideWithValue(demo),
    clockProvider.overrideWithValue(FixedClock(day)),
    catalogProvider.overrideWith((ref) async => KnowledgeCatalog.fromJson(
        en.translateJson(_json('assets/knowledge/catalog.json')) as Map<String, dynamic>,
        actionTable: en.translateJson(_json('assets/knowledge/action_rules.json')) as Map<String, dynamic>)),
    indicesSourceProvider.overrideWithValue(MemoryIndicesSource([data])),
    choiceStoreProvider.overrideWithValue(MemoryChoiceStore()),
    decisionStoreProvider.overrideWithValue(MemoryDecisionStore()),
    taskLogProvider.overrideWithValue(MemoryTaskLog()),
    notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
    widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
    fieldUploaderProvider.overrideWithValue(RecordingFieldUploader()),
    usingSampleDataProvider.overrideWithValue(false),
    fieldProfileStoreProvider.overrideWithValue(MemoryFieldProfileStore(FieldProfile(setupDone: setupDone, bigText: big))),
    mapTilesEnabledProvider.overrideWithValue(false),
    locateProvider.overrideWithValue(() async => null),
    geocoderProvider.overrideWithValue(_FakeGeocoder()),
  ],
  child: const TroLyMuaVuApp(),
);

void main() {
  testWidgets('tab Hôm nay: tiến độ vụ, thời tiết, việc, chọn được phương án', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: true));
    await tester.pumpAndSettle();

    expect(find.text('Ruộng nhà mình'), findsWidgets);
    expect(find.text('Lúa · Làm đòng'), findsOneWidget);
    // Progress card: the free side shows days left until harvest (1/10 → harvest around 30/11).
    expect(find.text('còn khoảng 60 ngày\nnữa là gặt'), findsOneWidget);
    expect(find.text('gặt khoảng 30/11'), findsOneWidget);
    expect(find.text('Thời tiết mấy ngày tới'), findsOneWidget);
    expect(find.text('Đang dùng số liệu mẫu, chưa phải số đo thật.'), findsOneWidget);

    final taskHeader = find.text('Cho nước vào ruộng');
    await _scrollTo(tester, taskHeader);
    expect(taskHeader, findsOneWidget);
    await tester.tap(taskHeader);
    await tester.pumpAndSettle();
    final option = find.text('Bơm nước vào hôm nay');
    await tester.ensureVisible(option);
    await tester.pumpAndSettle();
    await tester.tap(option);
    await tester.pumpAndSettle();
    expect(find.text('đã chọn'), findsWidgets);
  });

  testWidgets('dùng số liệu tải về thì không ghi "số liệu mẫu"', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    expect(find.textContaining('số liệu mẫu'), findsNothing);
  });

  testWidgets('số liệu trong máy cũ hơn 2 ngày thì đầu tab ghi chưa cập nhật được', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    expect(find.text('Chưa cập nhật được, mở app khi có sóng'), findsNothing);
    await tester.pumpWidget(_app(sampleData: false, day: DateTime(2026, 10, 5)));
    await tester.pumpAndSettle();
    expect(find.text('Chưa cập nhật được, mở app khi có sóng'), findsOneWidget);
  });

  testWidgets('chuyển qua 4 tab bằng thanh điều hướng', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sơ đồ vụ'));
    await tester.pumpAndSettle();
    expect(find.text('Chọn cách làm vụ tới'), findsOneWidget);
    expect(find.textContaining('ĐANG Ở ĐÂY'), findsOneWidget);
    // Start-of-season notice: the Thu Đông season often has bacterial leaf blight, and the upcoming panicle and heading stages say "dễ nhiễm".
    expect(find.textContaining('bạc lá vi khuẩn'), findsNWidgets(2));

    await tester.tap(find.text('Cây'));
    await tester.pumpAndSettle();
    expect(find.text('Tiến độ'), findsOneWidget);
    // Weekly charts: accumulated heat, greenness, rain; each chart labeled "vụ này" / "mọi năm".
    expect(find.text('Nhiệt tích lũy theo tuần'), findsOneWidget);
    await _scrollTo(tester, find.text('Độ xanh theo tuần'));
    expect(find.text('Tuần 5'), findsWidgets);
    await _scrollTo(tester, find.text('Mưa theo tuần'));
    expect(find.text('Mưa theo tuần'), findsOneWidget);

    await tester.tap(find.text('Sổ đất'));
    await tester.pumpAndSettle();
    expect(find.text('Sổ đất của thửa'), findsOneWidget);
    expect(find.text('Đất làm liên tục lâu năm'), findsOneWidget);
    expect(find.textContaining('Powered by Esri'), findsOneWidget);
  });

  testWidgets('sơ đồ vụ: bảng luân canh gợi ý nghỉ lúa, nhánh cây màu ghi "nên đổi" và được gì', (tester) async {
    _phone(tester);
    // Sample: rice 9 seasons in a row (from 3 seasons suggests resting from rice; from 2 suggests switching to beans or corn).
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sơ đồ vụ'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('nên nghỉ lúa'));
    // Open: mung bean, corn, peanut, sesame, Tết watermelon, resting the land. Locked by flood frequency 0,1: cucumber,
    // bitter melon.
    expect(find.text('nên đổi'), findsNWidgets(6));
    expect(find.textContaining('Tiết kiệm 50–65% nước so với lúa'), findsNWidgets(2));
    expect(find.text('ruộng nghỉ ít nhất 14 ngày'), findsOneWidget);
    expect(find.text('ruộng nghỉ ít nhất 7 ngày'), findsNWidgets(3));
    expect(find.text('khóa'), findsNWidgets(2));
    expect(find.text('Dưa leo'), findsOneWidget);

    // Frequently flooded field (from 0,5): every upland crop locked, only watermelon on raised beds and resting stay.
    await tester.pumpWidget(_app(sampleData: false, editData: (j) => ((j['indices'] as Map)['flood_frequency'] as Map)['value'] = 0.5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sơ đồ vụ'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('nên nghỉ lúa'));
    expect(find.text('nên đổi'), findsNWidgets(2));
    expect(find.text('khóa'), findsNWidgets(6));
  });

  testWidgets('quá ngày gặt dự kiến thì thẻ tiến độ ghi đã quá bao nhiêu ngày', (tester) async {
    _phone(tester);
    // Sample file sown 27/8, 95-day season: expected harvest 30/11. 5/12 is 5 days overdue.
    await tester.pumpWidget(_app(sampleData: false, day: DateTime(2026, 12, 5), editData: (j) {
      j['date'] = '2026-12-05';
      (j['season'] as Map)['day_in_season'] = 100;
    }));
    await tester.pumpAndSettle();
    // "100 ngày" is long with no room beside it: the text moves below the number, on a single line.
    expect(find.text('quá ngày gặt dự kiến 5 ngày'), findsOneWidget);
    expect(find.textContaining('nữa là gặt'), findsNothing);
  });

  testWidgets('tab Hôm nay: vệ tinh kiểm lại cây đã chọn ở mốc trước (mục 3.4)', (tester) async {
    _phone(tester);
    // Previous milestone picked rice, expected sowing 27/8; the sample file has a flooding event on 22/8.
    final decisions = MemoryDecisionStore()
      ..save(DecisionRecord(
          harvestOn: DateTime(2026, 8, 20), optionKey: 'A', crop: 'lua', sow: DateTime(2026, 8, 27),
          harvest: DateTime(2026, 11, 30), chosenOn: DateTime(2026, 7, 30), source: 'ai'));
    await tester.pumpWidget(_app(sampleData: false, decisions: decisions));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Kiểm cách làm đã chọn: lúa'));
    expect(find.text('Kiểm cách làm đã chọn: lúa'), findsOneWidget);
    expect(find.text('Đúng như đã chọn: ảnh vệ tinh thấy ruộng ngập nước lúc gieo.'), findsOneWidget);
  });

  testWidgets('tab Cây: so với ruộng bên cạnh cùng cây; chưa có số thì vẫn hiện thẻ', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cây'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('So với ruộng bên cạnh'));
    expect(find.text('So với ruộng bên cạnh'), findsOneWidget);

    await tester.pumpWidget(_app(
      sampleData: false,
      editData: (j) {
        final ind = j['indices'] as Map;
        ind['peer_ndvi_gap'] = {
          'value': -0.2,
          'unit': 'độ xanh',
          'confidence': {'level': 'vua', 'reason': 'so với 120 ruộng lúa gieo cùng đợt trong vòng 500 m, ảnh trời quang ngày 28/9/2026'},
        };
        ind['peer_same_crop_pct'] = {'value': 86, 'unit': '%', 'confidence': {'level': 'vua', 'reason': 'x'}};
      },
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cây'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Ruộng mình kém xanh hơn'));
    expect(find.text('Ruộng mình kém xanh hơn'), findsOneWidget);
    expect(find.text('chênh −2 trên thang 10'), findsOneWidget);
    expect(find.text('86% ruộng quanh đây cũng trồng lúa'), findsOneWidget);
    expect(find.textContaining('120 ruộng lúa gieo cùng đợt'), findsOneWidget);
  });

  testWidgets('chạm chữ gạch chân thì mở thẻ giải thích có số của ruộng', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cây'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('Độ xanh theo tuần'));
    await _tapTextStart(tester, find.text('Độ xanh theo tuần'));
    await tester.pumpAndSettle();
    expect(find.text('Độ xanh của ruộng (NDVI)'), findsOneWidget);
    expect(find.text('Ruộng nhà mình đang xanh 6,1 trên 10. Mọi năm cùng lúc khoảng 6,6.'), findsOneWidget);
  });

  testWidgets('chạm thẻ việc thì mở ra tại chỗ: lý do đầy đủ, chỉ số; không còn nút "Vì sao?"', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    expect(find.text('Vì sao?'), findsNothing);

    final title = find.text('Cho nước vào ruộng');
    await _scrollTo(tester, title);
    expect(find.text('Chọn cách làm trước khi bắt đầu. Vệ tinh sẽ tự kiểm.'), findsNothing);
    // The weather card (always open) also names this index: count the task card's tag on top of it.
    final tagsBefore = find.text('Thiếu nước 7 ngày').evaluate().length;

    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Chọn cách làm trước khi bắt đầu. Vệ tinh sẽ tự kiểm.'), findsOneWidget);
    expect(find.text('Thiếu nước 7 ngày').evaluate().length, tagsBefore + 1);
    // Still on the Today tab, no new screen opened.
    expect(find.text('Thẻ việc'), findsNothing);

    // Option buttons in the card still get their taps without collapsing the card.
    await tester.ensureVisible(find.text('Chờ triều lên, mở cống lấy nước'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chờ triều lên, mở cống lấy nước'));
    await tester.pumpAndSettle();
    expect(find.text('đã chọn'), findsOneWidget);

    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('Thiếu nước 7 ngày').evaluate().length, tagsBefore);
  });

  testWidgets('mục không có gì vẫn hiện và ghi là không có; chạm dòng ngày thì hiện số liệu tính đến', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.info_outline_rounded), findsNothing);

    expect(find.textContaining('Số liệu tính đến'), findsNothing);
    await tester.tap(find.text('ngày 1/10'));
    await tester.pumpAndSettle();
    expect(find.text('Số liệu tính đến: thời tiết 30/9, ảnh vệ tinh 28/9'), findsOneWidget);

    await _scrollTo(tester, find.text('Bệnh cây'));
    // Sample has rice blast at watch level: only the watching card shows, no "không có".
    expect(find.text('Hôm nay không có nguy cơ bệnh đáng lo.'), findsNothing);
    // No satellite news in the sample: the section is left out.
    await _scrollTo(tester, find.text('Chấm độ tin cậy:'));
    expect(find.text('Vệ tinh vừa kiểm'), findsNothing);

    await tester.pumpWidget(_app(sampleData: false, editData: (j) => j['disease_risk'] = []));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Bệnh cây'));
    expect(find.text('Hôm nay không có nguy cơ bệnh đáng lo.'), findsOneWidget);
  });

  testWidgets('Sổ đất có đủ số: từng dòng hiện số, lý do, nguồn; có dải 15 vụ', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sổ đất'));
    await tester.pumpAndSettle();

    await _scrollTo(tester, find.text('15 vụ gần nhất'));
    expect(find.text('Có đốt rơm'), findsOneWidget);
    expect(find.text('Để trống'), findsOneWidget);
    for (final value in ['9 vụ', '15 ngày', '0 vụ', '4 lần', 'Đất sét nặng, hơi chua']) {
      await _scrollTo(tester, find.text(value));
    }
    expect(find.text('SoilGrids'), findsOneWidget);
    expect(find.text('ước tính cho cả vùng rộng chừng 250 m, không đo riêng ruộng nhà mình'), findsOneWidget);
    expect(find.textContaining('Đang chờ số:'), findsNothing);
  });

  testWidgets('dải vụ hiện cây màu và chưa rõ từ nhận diện nhóm cây, không ghi nhầm là để trống', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(
      sampleData: false,
      editData: (j) => j['season_history'] = [
        {'label': 'ĐX 2024', 'crop': 'lua', 'confidence': {'level': 'cao', 'reason': 'ngập rồi xanh'}},
        {'label': 'HT 2024', 'crop': 'cay_mau', 'confidence': {'level': 'vua', 'reason': 'không ngập, cây xanh lên'}},
        {'label': 'TĐ 2024', 'crop': 'chua_ro', 'confidence': {'level': 'thap', 'reason': 'đầu vụ ít ảnh vệ tinh'}},
      ],
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sổ đất'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('15 vụ gần nhất'));
    expect(find.text('Cây màu'), findsOneWidget);
    expect(find.text('Chưa rõ'), findsOneWidget);
    expect(find.text('?'), findsOneWidget);
    expect(find.text('Để trống'), findsNothing);
    expect(find.byTooltip('TĐ 2024: Chưa rõ\nđầu vụ ít ảnh vệ tinh'), findsOneWidget);
    expect(find.byTooltip('ĐX 2024: Lúa'), findsOneWidget);
  });

  testWidgets('Sổ đất chưa có số: dòng chưa có số gộp lại, chạm vào thì mở từng dòng', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(
      sampleData: false,
      editData: (j) {
        j.remove('season_history');
        const soil = ['fallow_days_per_year', 'cash_crop_seasons_5y', 'straw_burn_count', 'soil_texture'];
        (j['indices'] as Map).removeWhere((k, _) => soil.contains(k));
      },
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sổ đất'));
    await tester.pumpAndSettle();

    final waiting = find.textContaining('Đang chờ số:');
    await _scrollTo(tester, waiting);
    expect(find.text('Từng dòng'), findsOneWidget);
    expect(find.text('15 vụ gần nhất'), findsNothing);
    expect(find.text('FIRMS'), findsNothing);
    await tester.tap(waiting);
    await tester.pumpAndSettle();
    expect(find.text('FIRMS'), findsOneWidget);
    expect(find.text('SoilGrids'), findsOneWidget);
    expect(find.text('15 vụ gần nhất'), findsOneWidget);
    expect(find.text('Chưa có số. Nhóm dữ liệu đang làm phần này.'), findsNWidgets(5));
  });

  testWidgets('chưa tới mốc thì nút giữa vẫn mở 3 cách làm, ghi xem trước và ngày mốc mở', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(_centerButton);
    await tester.pumpAndSettle();
    expect(find.byType(PlanScreen), findsOneWidget);
    expect(find.text('Xem trước theo số liệu tới hôm nay · mốc chọn thật từ 9/11'), findsOneWidget);
  });

  testWidgets('tới mốc: nút giữa mở 3 cách làm do code xếp hạng, chọn được và lưu', (tester) async {
    _phone(tester);
    final decisions = MemoryDecisionStore();
    await tester.pumpWidget(_app(sampleData: false, day: DateTime(2026, 11, 10), decisions: decisions));
    await tester.pumpAndSettle();
    await tester.tap(_centerButton);
    await tester.pumpAndSettle();

    expect(find.text('Mốc chọn cách làm vụ tới'), findsOneWidget);
    expect(find.text('Bạn coi trọng điều gì?'), findsOneWidget);
    expect(find.byType(Slider), findsNWidgets(4));
    expect(find.textContaining('AI'), findsNothing);
    final choose = find.text('Chọn cách A');
    await _scrollTo(tester, choose);
    await tester.tap(choose);
    await tester.pumpAndSettle();
    expect((await decisions.forMilestone(DateTime(2026, 11, 30), DateTime(2026, 11, 10)))?.optionKey, 'A');
    expect(find.text('Đã chọn cách này'), findsOneWidget);
  });

  testWidgets('trước mốc: vẫn xem được 3 cách làm, ghi là xem trước, chưa chọn được; 4 thanh ưu tiên tự chỉnh, kéo tay rồi trả lại', (tester) async {
    _phone(tester);
    final profiles = MemoryFieldProfileStore(const FieldProfile(setupDone: true));
    await tester.pumpWidget(_app(sampleData: false, day: DateTime(2026, 10, 1), profiles: profiles));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    unawaited(Navigator.of(tester.element(find.byType(AppShell))).push(MaterialPageRoute<void>(builder: (_) => const PlanScreen())));
    await tester.pumpAndSettle();
    expect(find.textContaining('Xem trước theo số liệu tới hôm nay'), findsOneWidget);
    // The plan screen's own list (pushed over the tabs).
    final list = find.descendant(of: find.byType(PlanScreen), matching: find.byType(Scrollable)).first;
    expect(find.byType(Slider), findsNWidgets(4));
    // A new field lets the app set the sliders, and says why with the field's numbers.
    expect(find.text('Đang tự chỉnh theo ruộng'), findsWidgets);
    expect(find.text('Ruộng đã làm lúa 9 vụ liền.'), findsOneWidget);
    expect(find.text('Hạng 1'), findsWidgets);
    // Drag the top slider to 0: the farmer's own levels are saved and the app stops adjusting them.
    await tester.drag(find.byType(Slider).first, const Offset(-600, 0));
    await tester.pumpAndSettle();
    final saved = container.read(fieldProfileProvider).value?.weights;
    expect(saved, isNotNull);
    expect(saved!.values, contains(0));
    expect(find.text('Đang tự chỉnh theo ruộng'), findsNothing);
    await tester.tap(find.text('Tự chỉnh theo ruộng'));
    await tester.pumpAndSettle();
    expect(container.read(fieldProfileProvider).value?.weights, isNull);
    // Every strategy of the rotation table is ranked in a sheet opened from the sliders' card.
    await tester.ensureVisible(find.text('Xem xếp hạng mọi cách làm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem xếp hạng mọi cách làm'));
    await tester.pumpAndSettle();
    expect(find.text('Xếp hạng mọi cách làm'), findsOneWidget);
    expect(find.text('Cách A'), findsOneWidget);
    Navigator.of(tester.element(find.text('Xếp hạng mọi cách làm'))).pop();
    await tester.pumpAndSettle();
    // The card being viewed (A) says when the choice opens.
    await tester.scrollUntilVisible(find.textContaining('Chọn được từ 9/11'), 300, scrollable: list);
    expect(find.text('Chọn cách A'), findsNothing);
  });

  testWidgets('4 thanh ưu tiên đứng yên một chỗ: kéo thanh hạng 1 xuống thấp nhất, thanh đó giữ mức mới, các thanh khác không đổi', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false, day: DateTime(2026, 11, 10)));
    await tester.pumpAndSettle();
    await tester.tap(_centerButton);
    await tester.pumpAndSettle();
    List<double> values() => [for (final s in tester.widgetList<Slider>(find.byType(Slider))) s.value];
    // Fixed order: salinity, water, soil, profit. The sample sets water and soil to 9 (rank 1).
    final before = values();
    expect(before[1], 9);
    expect(find.text('Hạng 1'), findsNWidgets(2));
    await tester.drag(find.byType(Slider).at(1), const Offset(-600, 0));
    await tester.pumpAndSettle();
    final after = values();
    expect(after[1], 0, reason: 'thanh vừa kéo ở nguyên chỗ, giữ mức mới');
    expect([after[0], after[2], after[3]], [before[0], before[2], before[3]], reason: 'các thanh khác không bị kéo theo');
    expect(find.text('Hạng 1'), findsOneWidget);
    expect(find.text('Hạng 4'), findsOneWidget);
  });

  testWidgets('nguồn chỉ hiện khi chạm: chấm độ tin cậy ghi nguồn NASA và độ phân giải', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    // No source line sits under the cards.
    expect(find.textContaining('Nguồn: '), findsNothing);
    await tester.tap(find.text('Thời tiết mấy ngày tới'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Mưa 10 ngày'));
    await tester.tap(find.descendant(of: find.byType(StatRow), matching: find.byType(ConfidenceDot)).first);
    await tester.pump();
    // Sample file: rain from GPM IMERG.
    expect(find.textContaining('Nguồn: NASA GPM IMERG · ô ~10 km'), findsOneWidget);
  });

  testWidgets('chạm chip dự báo thì ghi nguồn dự báo', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thời tiết mấy ngày tới'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('dự báo ra 30/9'));
    await tester.tap(find.text('dự báo ra 30/9'));
    await tester.pump();
    expect(find.text('Nguồn dự báo: Open-Meteo'), findsOneWidget);
  });

  testWidgets('màn hình laptop: 3 cách làm xếp 3 cột, 4 tab nằm trong cột giữa, không tràn chữ', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(sampleData: false, day: DateTime(2026, 11, 10)));
    await tester.pumpAndSettle();
    for (final tab in ['Sơ đồ vụ', 'Cây', 'Sổ đất', 'Hôm nay']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
    }
    expect(tester.getSize(find.byType(IndexedStack)).width, lessThanOrEqualTo(720));

    await tester.tap(_centerButton);
    await tester.pumpAndSettle();
    // Sliders, then the 3 score cards side by side, then the detail of the card picked (A first).
    expect(find.text('Bạn coi trọng điều gì?'), findsOneWidget);
    final cardA = find.text('Lúa như cũ').first, cardB = find.text('B').first;
    expect(tester.getTopLeft(cardB).dx, greaterThan(tester.getTopLeft(cardA).dx));
    await tester.tap(cardB);
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Chọn cách B'));
    expect(find.text('Chọn cách A'), findsNothing);
  });

  testWidgets('demo mở bằng bước cài đặt: bản đồ ở thửa mẫu Trà Cú, tự vẽ khung, vệ tinh đoán cây, xong thì vào 4 tab', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false, setupDone: false, demo: true));
    await tester.pumpAndSettle();
    expect(find.text('Ruộng tôi ở đây'), findsOneWidget);
    expect(find.textContaining('thửa mẫu Trà Cú'), findsOneWidget);
    // No box yet: the presenter taps the field like in the real app.
    expect(find.text('Chưa chọn ruộng'), findsOneWidget);
    await tester.tapAt(const Offset(180, 420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.textContaining('công'), findsOneWidget);
    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();
    // Step 2: the satellite guesses the crop from the demo day's data.
    expect(find.textContaining('lúa'), findsWidgets);
    expect(find.byType(AppShell), findsNothing);

    // Skip setup (for quick rehearsals): go straight to the 4 tabs.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(sampleData: false, setupDone: false, demo: true));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ qua cài đặt (demo)'));
    await tester.pumpAndSettle();
    expect(find.byType(AppShell), findsOneWidget);

    // The real app has no demo text and no skip button.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(sampleData: false, setupDone: false));
    await tester.pumpAndSettle();
    expect(find.textContaining('thửa mẫu Trà Cú'), findsNothing);
    expect(find.text('Bỏ qua cài đặt (demo)'), findsNothing);
  });

  testWidgets('thửa mới đã gửi lên mà chưa có số liệu: ghi đang đọc ảnh vệ tinh, không ghi mất sóng', (tester) async {
    _phone(tester);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 10, 1))),
        catalogProvider.overrideWith((ref) async => KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'))),
        indicesSourceProvider.overrideWithValue(MemoryIndicesSource(const [])),
        hostingSyncerProvider.overrideWithValue(
            HostingSyncer(baseUrl: 'https://vi-du.web.app', fieldId: 'may-abc', cache: MemoryIndicesCache())),
        notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
        widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
        fieldUploaderProvider.overrideWithValue(RecordingFieldUploader()),
        fieldProfileStoreProvider.overrideWithValue(MemoryFieldProfileStore(const FieldProfile(setupDone: true, fieldId: 'may-abc'))),
        choiceStoreProvider.overrideWithValue(MemoryChoiceStore()),
        decisionStoreProvider.overrideWithValue(MemoryDecisionStore()),
        taskLogProvider.overrideWithValue(MemoryTaskLog()),
        mapTilesEnabledProvider.overrideWithValue(false),
      ],
      child: const TroLyMuaVuApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đang đọc ảnh vệ tinh ruộng của bạn'), findsOneWidget);
    expect(find.textContaining('Mở lại app khi có sóng'), findsNothing);
  });

  testWidgets('bước đoán cây ghi mốc xanh lên của vụ đang làm, không phải của vụ trước', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(
      sampleData: false,
      setupDone: false,
      demo: true,
      editData: (j) {
        (j['indices'] as Map).remove('crop_group');
        j['season_events'] = [
          {'type': 'green_up', 'date': '2026-02-15', 'confidence': {'level': 'vua', 'reason': ''}},
          {'type': 'green_up', 'date': '2026-09-03', 'confidence': {'level': 'vua', 'reason': ''}},
        ];
      },
    ));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(180, 420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();
    expect(find.textContaining('3/9'), findsOneWidget);
    expect(find.textContaining('15/2'), findsNothing);
  });

  testWidgets('chưa cài đặt thì mở bước chọn ruộng; chạm bản đồ hiện khung, xong thì sang bước 2', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false, setupDone: false));
    await tester.pumpAndSettle();

    expect(find.text('Ruộng tôi ở đây'), findsOneWidget);
    expect(find.text('Chưa chọn ruộng'), findsOneWidget);

    // Address search: multiple results show a list to pick from.
    await tester.enterText(find.byType(TextField), 'xã A');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('Xã A, huyện C'), findsOneWidget);
    await tester.tap(find.text('Xã A, huyện C'));
    await tester.pumpAndSettle();
    expect(find.text('Xã A, huyện C'), findsNothing);
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
    await tester.tapAt(const Offset(180, 420));
    // The map waits out the double-tap timeout before treating it as a single tap.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.textContaining('công'), findsOneWidget);
    expect(find.byKey(const ValueKey('xoay')), findsOneWidget);

    // Non-rectangular field: switch to per-corner editing, with + at edge midpoints.
    await tester.tap(find.text('Sửa từng góc'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('them0')), findsOneWidget);
    expect(find.byKey(const ValueKey('xoay')), findsNothing);

    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();
    expect(find.text('Ruộng đang trồng lúa, phải không?'), findsOneWidget);
    await tester.tap(find.text('Đúng, ruộng lúa'));
    await tester.pumpAndSettle();
    expect(find.text('Để báo mặn về, báo việc cần làm'), findsOneWidget);
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(find.text('Lúa · Làm đòng'), findsOneWidget);
  });

  testWidgets('bản web: bước 3 ghi thông báo và widget có ở bản Android, không có nút giả; cài đặt nhỏ không có giờ bản tin', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false, setupDone: false, native: false));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(180, 420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đúng, ruộng lúa'));
    await tester.pumpAndSettle();
    expect(find.textContaining('có ở bản Android'), findsOneWidget);
    expect(find.text('Cho phép gửi thông báo'), findsNothing);
    expect(find.text('Đưa ra màn hình chính'), findsNothing);
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Ruộng nhà mình').first);
    await tester.pumpAndSettle();
    expect(find.text('Giờ nhận bản tin sáng'), findsNothing);
  });

  testWidgets('bấm "Không phải" thì chọn cây khác; vệ tinh chưa rõ ngày gieo thì hỏi tuần gieo', (tester) async {
    _phone(tester);
    final store = MemoryFieldProfileStore(const FieldProfile());
    await tester.pumpWidget(_app(
      sampleData: false,
      profiles: store,
      editData: (j) {
        (j['season'] as Map).remove('sow_date');
        j['season_events'] = [];
      },
    ));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(180, 420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Không phải'));
    await tester.pumpAndSettle();
    expect(find.text('Ruộng đang trồng cây gì?'), findsOneWidget);
    await tester.tap(find.text('Đậu xanh'));
    await tester.pumpAndSettle();

    expect(find.text('Gieo khoảng tuần nào?'), findsOneWidget);
    expect(find.text('từ 3/9 tới 17/9'), findsOneWidget);
    await tester.tap(find.text('2 tới 4 tuần trước'));
    await tester.pumpAndSettle();
    expect(find.text('Để báo mặn về, báo việc cần làm'), findsOneWidget);

    final p = await store.load();
    expect(p.cropConfirmed, isFalse);
    expect(p.reportedCrop, 'dau_xanh');
    expect(p.reportedSowDate, DateTime(2026, 9, 10));
  });

  // Crop group detection (§3.4): when the pipeline writes the crop_group index, the crop step uses it.
  Future<void> toCropStep(WidgetTester tester, String group, String reason) async {
    _phone(tester);
    await tester.pumpWidget(_app(
      sampleData: false,
      profiles: MemoryFieldProfileStore(const FieldProfile()),
      editData: (j) => (j['indices'] as Map)['crop_group'] = {
        'value': group,
        'unit': 'nhóm cây',
        'confidence': {'level': 'vua', 'reason': reason},
        'sources': ['NASA HLS'],
      },
    ));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(180, 420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();
  }

  testWidgets('vệ tinh nhận ra lúa: hỏi xác nhận lúa, ghi lý do của vệ tinh', (tester) async {
    await toCropStep(tester, 'lua', 'ảnh vệ tinh thấy ruộng ngập nước đầu vụ rồi cây xanh lên');
    expect(find.text('Ruộng đang trồng lúa, phải không?'), findsOneWidget);
    // Satellite reason combined with the green-up event (sample: 3/9).
    expect(find.text('Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng 3/9.'), findsOneWidget);
  });

  test('ghép lý do của vệ tinh với ngày xanh lên, không lặp chữ', () {
    final l = lookupAppLocalizations(const Locale('vi'));
    expect(
      satelliteSawSince(l, '15/6',
          'ảnh vệ tinh thấy ruộng ngập nước đầu vụ rồi cây xanh lên, cả ảnh thường và ảnh xuyên mây cùng thấy; đất trũng hơn ruộng xung quanh, hợp với lúa'),
      'Vệ tinh thấy ruộng ngập nước rồi xanh lên từ khoảng 15/6: cả ảnh thường và ảnh xuyên mây cùng thấy; đất trũng hơn ruộng xung quanh, hợp với lúa.',
    );
    expect(satelliteSawSince(l, '2/1', 'ruộng không ngập nước đầu vụ, cây xanh lên'),
        'Vệ tinh thấy cây xanh lên từ khoảng 2/1. Ruộng không ngập nước đầu vụ, cây xanh lên.');
  });

  testWidgets('vệ tinh thấy cây màu: không hỏi lúa, chuyển thẳng sang chọn cây màu', (tester) async {
    await toCropStep(tester, 'cay_mau', 'ruộng không ngập nước đầu vụ, cây xanh lên');
    expect(find.text('Ruộng đang trồng lúa, phải không?'), findsNothing);
    expect(find.text('Ruộng đang trồng cây gì?'), findsOneWidget);
    expect(find.textContaining('có vẻ là cây màu'), findsOneWidget);
  });

  testWidgets('vệ tinh thấy chỗ đã chọn là ao: hỏi lại, cho chọn lại ruộng', (tester) async {
    await toCropStep(tester, 'mat_nuoc', 'ảnh vệ tinh thấy mặt nước gần như quanh năm, không có cây');
    expect(find.text('Chỗ này có phải ruộng nhà mình không?'), findsOneWidget);
    expect(find.textContaining('mặt nước gần như quanh năm'), findsOneWidget);
    await tester.tap(find.text('Chọn lại ruộng'));
    await tester.pumpAndSettle();
    expect(find.text('Xong, đây là ruộng nhà tôi'), findsOneWidget);
  });

  testWidgets('vệ tinh đã rõ ngày gieo thì không hỏi tuần gieo', (tester) async {
    _phone(tester);
    final store = MemoryFieldProfileStore(const FieldProfile());
    await tester.pumpWidget(_app(sampleData: false, profiles: store));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(180, 420));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xong, đây là ruộng nhà tôi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Đúng, ruộng lúa'));
    await tester.pumpAndSettle();
    expect(find.text('Gieo khoảng tuần nào?'), findsNothing);
    expect(find.text('Để báo mặn về, báo việc cần làm'), findsOneWidget);
    expect((await store.load()).reportedSowDate, isNull);
  });

  testWidgets('chạm chip tên thửa: cài đặt chữ to, đổi ưu tiên, chọn lại ruộng', (tester) async {
    _phone(tester);
    final store = MemoryFieldProfileStore(const FieldProfile(setupDone: true));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(FixedClock(DateTime(2026, 10, 1))),
        catalogProvider.overrideWith((ref) async => KnowledgeCatalog.fromJson(_json('assets/knowledge/catalog.json'))),
        indicesSourceProvider.overrideWithValue(
            MemoryIndicesSource([DailyIndices.fromJson(_json('assets/sample/daily-indices.example.json'))])),
        choiceStoreProvider.overrideWithValue(MemoryChoiceStore()),
        decisionStoreProvider.overrideWithValue(MemoryDecisionStore()),
        taskLogProvider.overrideWithValue(MemoryTaskLog()),
        notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
        widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
        fieldUploaderProvider.overrideWithValue(RecordingFieldUploader()),
        usingSampleDataProvider.overrideWithValue(false),
        fieldProfileStoreProvider.overrideWithValue(store),
        mapTilesEnabledProvider.overrideWithValue(false),
        locateProvider.overrideWithValue(() async => null),
      ],
      child: const TroLyMuaVuApp(),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ruộng nhà mình'));
    await tester.pumpAndSettle();
    expect(find.text('Cài đặt'), findsOneWidget);
    await tester.tap(find.text('Chữ to'));
    await tester.pumpAndSettle();
    expect((await store.load()).bigText, isTrue);
    expect(tester.view.platformDispatcher.textScaleFactor, 1, reason: 'chỉ phóng chữ trong app, không đổi cài đặt của máy');
    await tester.tap(find.text('Lời nhiều'));
    await tester.pumpAndSettle();
    expect((await store.load()).weights, {'salinity': 5, 'water': 4, 'soil': 2, 'profit': 10});

    // The settings sheet scrolls: the language row pushed "Chọn lại ruộng" below the fold.
    await tester.ensureVisible(find.text('Chọn lại ruộng'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn lại ruộng'));
    await tester.pumpAndSettle();
    expect(find.text('Ruộng tôi ở đây'), findsOneWidget);
  });

  testWidgets('chạm thông báo hay widget thì mở đúng màn hình', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TroLyMuaVuApp)));
    Future<void> open(String target) async {
      container.read(openRequestProvider.notifier).request(parseOpenTarget(target));
      await tester.pumpAndSettle();
    }

    await open('viec:cho_nuoc');
    expect(find.text('Thẻ việc'), findsOneWidget);
    // Opening something else closes the open screen first instead of stacking layers.
    await open('benh:dao_on');
    expect(find.text('Thẻ bệnh'), findsOneWidget);
    expect(find.text('Thẻ việc'), findsNothing);
    await open('tien_do');
    expect(find.text('Thẻ bệnh'), findsNothing);
    expect(find.textContaining('ĐANG Ở ĐÂY'), findsOneWidget);
    expect(container.read(openRequestProvider), isNull);
  });

  testWidgets('bệnh mức theo dõi: chạm thẻ thì sổ ra từng bệnh, chạm bệnh thì mở thẻ bệnh', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    final card = find.text('Đang theo dõi: đạo ôn');
    await _scrollTo(tester, card);
    // With a watched disease, do not say "không có nguy cơ bệnh" (the two cards would contradict).
    expect(find.text('Hôm nay không có nguy cơ bệnh đáng lo.'), findsNothing);
    expect(find.text('1 ngày liền thời tiết thuận cho bệnh'), findsNothing);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.text('1 ngày liền thời tiết thuận cho bệnh'), findsOneWidget);
    expect(find.textContaining('Trên lá có vết hình thoi'), findsOneWidget);
    await tester.tap(find.text('Đạo ôn'));
    await tester.pumpAndSettle();
    expect(find.text('Thẻ bệnh'), findsOneWidget);
  });

  testWidgets('thẻ việc có biểu tượng hình theo loại việc', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Cho nước vào ruộng'));
    expect(find.descendant(of: find.byType(TaskIcon), matching: find.byIcon(Icons.water_drop_rounded)), findsOneWidget);
  });

  testWidgets('chấm độ tin cậy cạnh số: chạm thì hiện chữ, không chuyển tab; có chú thích màu', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thời tiết mấy ngày tới'));
    await tester.pumpAndSettle();
    await _scrollTo(tester, find.text('Mưa 10 ngày'));
    final dots = find.byType(ConfidenceDot);
    expect(dots, findsNWidgets(3));
    await tester.tap(dots.first);
    await tester.pump();
    expect(find.textContaining('Độ tin cậy cao: số mưa vệ tinh đo cho ô rộng chừng 11 km quanh ruộng'), findsOneWidget);
    // Tapping the dot does not open Crop Condition like tapping the whole stat row.
    expect(find.text('Tiến độ'), findsNothing);
    await _scrollTo(tester, find.text('Chấm độ tin cậy:'));
    expect(find.text('thấp'), findsOneWidget);
  });

  testWidgets('thẻ tải lần đầu có vệt sáng chạy, không có vòng xoay', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: ShimmerCard())));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.byType(ShimmerCard), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('giờ bản tin là một dòng trong cài đặt nhỏ; chạm thì mở đồng hồ, chọn xong thì lưu', (tester) async {
    _phone(tester);
    final store = MemoryFieldProfileStore(const FieldProfile(setupDone: true));
    await tester.pumpWidget(_app(sampleData: false, profiles: store));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Ruộng nhà mình').first);
    await tester.pumpAndSettle();
    // A single row, not a grid of hour cells.
    expect(find.text('Giờ nhận bản tin sáng'), findsOneWidget);
    expect(find.text('5:30'), findsOneWidget);
    expect(find.text('6:00'), findsNothing);

    // Dismissing keeps the old time.
    await tester.tap(find.text('Giờ nhận bản tin sáng'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect((await store.load()).briefMinutes, isNull);

    // Pick 6:15 (typed) then tap Done.
    await tester.tap(find.text('Giờ nhận bản tin sáng'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.keyboard_outlined));
    await tester.pumpAndSettle();
    final fields = find.descendant(of: find.byType(TimePickerDialog), matching: find.byType(TextField));
    await tester.enterText(fields.at(0), '6');
    await tester.enterText(fields.at(1), '15');
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect((await store.load()).briefMinutes, 375);
    expect(find.text('6:15'), findsOneWidget);
  });

  testWidgets('thẻ bệnh có ảnh thì hiện ảnh, không còn chữ "Chờ ảnh"', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_app(sampleData: false));
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(tester.element(find.byType(TroLyMuaVuApp)));
    container.read(openRequestProvider.notifier).request(parseOpenTarget('benh:dao_on'));
    await tester.pumpAndSettle();
    expect(find.text('Thẻ bệnh'), findsOneWidget);
    final img = find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/knowledge/benh-dao-on-1.webp');
    expect(img, findsOneWidget);
    expect(find.textContaining('Chờ ảnh'), findsNothing);
  });

  test('mọi ảnh bệnh ghi trong kho tri thức đều có file trong app', () {
    final catalog = _json('assets/knowledge/catalog.json');
    final benh = _json('../knowledge/benh.json');
    final paths = <String>[
      for (final d in (catalog['diseases'] as Map).values) if ((d as Map)['image'] != null) d['image'] as String,
      for (final d in benh['diseases'] as List) ...[for (final p in (d as Map)['images'] as List? ?? const []) p as String],
    ];
    expect(paths, isNotEmpty);
    for (final p in paths) {
      expect(File(p).existsSync(), isTrue, reason: p);
    }
  });

  // Language switch: the whole app reads in English, layout unchanged (knowledge/english.dart).
  for (final day in [DateTime(2026, 10, 1), DateTime(2026, 11, 10)]) {
  testWidgets('tiếng Anh: không còn chữ tiếng Việt ở các tab, 3 cách làm, bảng xếp hạng, màn việc và bệnh (${day.month}/${day.year})', (tester) async {
    tester.view.physicalSize = const Size(1440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final j = _json('assets/knowledge/translations_en.json');
    final en = EnglishText(
      phrases: {for (final e in (j['phrases'] as Map).entries) e.key.toString(): e.value.toString()},
      templates: [for (final t in j['data_templates'] as List) (vi: t['vi'].toString(), en: t['en'].toString())],
    );
    activeEnglish = en;
    addTearDown(() => activeEnglish = null);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        demoModeProvider.overrideWithValue(false),
        clockProvider.overrideWithValue(FixedClock(day)),
        catalogProvider.overrideWith((ref) async => KnowledgeCatalog.fromJson(
            en.translateJson(_json('assets/knowledge/catalog.json')) as Map<String, dynamic>,
            actionTable: en.translateJson(_json('assets/knowledge/action_rules.json')) as Map<String, dynamic>)),
        indicesSourceProvider.overrideWithValue(MemoryIndicesSource([DailyIndices.fromJson(_sample(null))])),
        choiceStoreProvider.overrideWithValue(MemoryChoiceStore()),
        decisionStoreProvider.overrideWithValue(MemoryDecisionStore()),
        taskLogProvider.overrideWithValue(MemoryTaskLog()),
        notificationServiceProvider.overrideWithValue(RecordingNotificationService()),
        widgetBridgeProvider.overrideWithValue(RecordingWidgetBridge()),
        fieldUploaderProvider.overrideWithValue(RecordingFieldUploader()),
        usingSampleDataProvider.overrideWithValue(false),
        fieldProfileStoreProvider.overrideWithValue(MemoryFieldProfileStore(const FieldProfile(setupDone: true))),
        mapTilesEnabledProvider.overrideWithValue(false),
        locateProvider.overrideWithValue(() async => null),
        geocoderProvider.overrideWithValue(_FakeGeocoder()),
      ],
      child: const TroLyMuaVuApp(),
    ));
    await tester.pumpAndSettle();
    ProviderScope.containerOf(tester.element(find.byType(AppShell))).read(localeProvider.notifier).toggle();
    await tester.pumpAndSettle();
    final seen = <String>{};
    void scan(String where) {
      for (final w in tester.allWidgets.whereType<RichText>()) {
        final t = w.text.toPlainText();
        if (_vi.hasMatch(t.replaceAll('Tết', ''))) seen.add('[$where] $t');
      }
    }
    for (final tab in ['Season map', 'Crop', 'Soil ledger', 'Today']) {
      final f = find.text(tab);
      if (f.evaluate().isEmpty) continue;
      await tester.tap(f.last);
      await tester.pumpAndSettle();
      for (var i = 0; i < 8; i++) {
        scan(tab);
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
    }
    unawaited(Navigator.of(tester.element(find.byType(AppShell))).push(MaterialPageRoute<void>(builder: (_) => const PlanScreen())));
    await tester.pumpAndSettle();
    for (final k in ['A', 'B', 'C']) {
      await tester.tap(find.text(k).first, warnIfMissed: false);
      await tester.pumpAndSettle();
      for (var i = 0; i < 6; i++) {
        scan('plan $k');
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, 500));
        await tester.pumpAndSettle();
      }
    }
    await tester.ensureVisible(find.text('See all plans ranked'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See all plans ranked'));
    await tester.pumpAndSettle();
    scan('ranking');
    Navigator.of(tester.element(find.text('Rank all rotation plans'))).pop();
    await tester.pumpAndSettle();
    final nav = Navigator.of(tester.element(find.byType(PlanScreen)));
    final c = ProviderScope.containerOf(tester.element(find.byType(PlanScreen)));
    final catalog = await c.read(catalogProvider.future);
    for (final t in catalog.tasks.take(60)) {
      unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => TaskScreen(taskId: t.id))));
      await tester.pumpAndSettle();
      scan('task ${t.id}');
      nav.pop();
      await tester.pumpAndSettle();
    }
    for (final d in catalog.diseases.keys) {
      unawaited(nav.push(MaterialPageRoute<void>(builder: (_) => DiseaseScreen(diseaseId: d))));
      await tester.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        scan('disease $d');
        await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      nav.pop();
      await tester.pumpAndSettle();
    }
    expect(seen, isEmpty, reason: seen.join('\n'));
  });
  }

  // Language switch over the year's demo days and every sheet: English everywhere, layout as in Vietnamese.
  {
  final en = _english();
  final files = Directory('assets/demo/fields/thua-mau').listSync().whereType<File>().map((f) => f.path).toList()..sort();
  final picks = [for (var i = 0; i < files.length; i += 60) files[i]];
  for (final (w, big) in [(320.0, true), (1440.0, false)]) {
    for (final path in picks) {
      final d = path.split('/').last.replaceAll('.json', '');
      testWidgets('tiếng Anh, ngày demo $d, rộng $w: không còn chữ tiếng Việt, không tràn; cả cài đặt nhanh, thẻ giải thích, 3 cách làm, bảng xếp hạng', (tester) async {
        tester.view.physicalSize = Size(w, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        activeEnglish = en;
        addTearDown(() => activeEnglish = null);
        final data = DailyIndices.fromJson(_json(path));
        await tester.pumpWidget(_enApp(en, day: DateTime.parse(d), data: data, big: big));
        await tester.pumpAndSettle();
        ProviderScope.containerOf(tester.element(find.byType(AppShell))).read(localeProvider.notifier).toggle();
        await tester.pumpAndSettle();
        final seen = <String>{};
        void scan(String where) {
          for (final x in tester.allWidgets.whereType<RichText>()) {
            final t = x.text.toPlainText();
            if (_vi.hasMatch(t.replaceAll('Tết', ''))) seen.add('[$where] $t');
          }
        }
        Future<void> walk(String where) async {
          for (var i = 0; i < 10; i++) {
            scan(where);
            final s = find.byType(Scrollable).hitTestable();
            if (s.evaluate().isEmpty) break;
            await tester.drag(s.first, const Offset(0, -400));
            await tester.pumpAndSettle();
          }
        }
        for (final tab in ['Today', 'Season map', 'Crop', 'Soil ledger']) {
          ScaffoldMessenger.of(tester.element(find.byType(AppShell))).clearSnackBars();
          await tester.pumpAndSettle();
          await tester.tap(find.text(tab).last);
          await tester.pumpAndSettle();
          await walk(tab);
          // Tap every confidence dot and expandable row on screen: snackbars and opened rows.
          for (final dot in find.byType(ConfidenceDot).hitTestable().evaluate().take(6).toList()) {
            await tester.tap(find.byWidget(dot.widget), warnIfMissed: false);
            await tester.pump();
            scan('$tab dot');
          }
        }
        // Quick settings sheet.
        ScaffoldMessenger.of(tester.element(find.byType(AppShell))).clearSnackBars();
        await tester.pumpAndSettle();
        await tester.tap(find.text('Today').last);
        await tester.pumpAndSettle();
        unawaited(showSettingsSheet(tester.element(find.byType(AppShell))));
        await tester.pumpAndSettle();
        await walk('settings');
        Navigator.of(tester.element(find.byType(AppShell))).maybePop();
        await tester.pumpAndSettle();
        // Every glossary card.
        final ctx = tester.element(find.byType(AppShell));
        final catalog = await ProviderScope.containerOf(ctx).read(catalogProvider.future);
        for (final code in catalog.glossary.keys) {
          unawaited(showTermSheet(ctx, code));
          await tester.pumpAndSettle();
          scan('glossary $code');
          Navigator.of(ctx).pop();
          await tester.pumpAndSettle();
        }
        // Plan screen: cards, details, rules card, ranking sheet.
        unawaited(Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => const PlanScreen())));
        await tester.pumpAndSettle();
        for (final k in ['A', 'B', 'C']) {
          final f = find.text(k);
          if (f.evaluate().isEmpty) continue;
          await tester.tap(f.first, warnIfMissed: false);
          await tester.pumpAndSettle();
          await walk('plan $k');
          for (var i = 0; i < 10; i++) {
            await tester.drag(find.byType(Scrollable).hitTestable().first, const Offset(0, 400));
            await tester.pumpAndSettle();
          }
        }
        final rules = find.text(_en('App đã tự kiểm 6/6 điều'));
        if (rules.evaluate().isNotEmpty) {
          await tester.ensureVisible(rules);
          await tester.tap(rules);
          await tester.pumpAndSettle();
          await walk('rules');
        }
        final rank = find.text('See all plans ranked');
        if (rank.evaluate().isNotEmpty) {
          await tester.ensureVisible(rank);
          await tester.pumpAndSettle();
          await tester.tap(rank);
          await tester.pumpAndSettle();
          scan('ranking');
        }
        await tester.pumpWidget(const SizedBox());
        expect(seen, isEmpty, reason: seen.join('\n'));
      });
    }
  }

  }
}

