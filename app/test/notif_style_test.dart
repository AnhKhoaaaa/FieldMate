// Style A notifications: standard Android style, with a small picture, subtext, line-by-line bulletin,
// disease alerts with a big picture, season progress bar, color by level.
import 'dart:typed_data';
import 'dart:ui';

import 'package:app/domain/update_engine.dart';
import 'package:app/l10n/app_localizations.dart';
import 'package:app/platform/local_notifications.dart';
import 'package:app/platform/notif_bitmaps.dart';
import 'package:app/platform/notification_plan.dart';
import 'package:flutter/material.dart' show Icons;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

final _l = lookupAppLocalizations(const Locale('vi'));
final _png = Uint8List.fromList([1, 2, 3]);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('bản tin: chia dòng, chữ đầu dòng in đậm, có dòng phụ, tiến độ vụ và ảnh nhỏ', () {
    const p = NotifPlan(
      kind: NotifKind.brief,
      title: 'Bản tin sáng 20/2 · Cần để ý',
      body: 'Hôm nay: cho nước vào ruộng.\nBệnh: dễ bị bạc lá vi khuẩn tuần này.',
      lines: ['Hôm nay: cho nước vào ruộng.', 'Bệnh: dễ bị bạc lá vi khuẩn tuần này.'],
      subText: 'Lúa Đông Xuân · ngày 45/95',
      status: FieldStatus.watch,
      progress: (45, 95),
    );
    final d = notifAndroidDetails(p, _l, _png);
    final style = d.styleInformation! as InboxStyleInformation;
    expect(style.lines, ['<b>Hôm nay:</b> cho nước vào ruộng.', '<b>Bệnh:</b> dễ bị bạc lá vi khuẩn tuần này.']);
    expect(style.htmlFormatLines, isTrue);
    expect(d.subText, 'Lúa Đông Xuân · ngày 45/95');
    expect((d.showProgress, d.progress, d.maxProgress), (true, 45, 95));
    expect(d.largeIcon, isA<ByteArrayAndroidBitmap>());
    expect(d.color, notifColor(FieldStatus.watch));
  });

  test('tin bệnh có ảnh thì kéo xuống thành ảnh lớn; không vẽ được ảnh thì về đoạn chữ', () {
    const p = NotifPlan(
      kind: NotifKind.urgent,
      title: 'Làm ngay · Dễ bị bạc lá vi khuẩn',
      body: 'Cục Bảo vệ thực vật báo bệnh này đang có ở tỉnh mình',
      picture: NotifPicture.asset('assets/knowledge/benh-bac-la-1.webp'),
      bigPicture: true,
      status: FieldStatus.act,
    );
    expect(notifAndroidDetails(p, _l, _png).styleInformation, isA<BigPictureStyleInformation>());
    final noPic = notifAndroidDetails(p, _l, null);
    expect(noPic.styleInformation, isA<BigTextStyleInformation>());
    expect(noPic.largeIcon, isNull);
    expect(noPic.showProgress, isFalse);
  });

  test('màu nhấn theo mức: khẩn đỏ cam, cần để ý vàng, còn lại xanh lá', () {
    expect({notifColor(FieldStatus.act), notifColor(FieldStatus.watch), notifColor(null)}.length, 3);
    expect(notifColor(FieldStatus.ok), notifColor(null));
  });

  test('chữ đậm chỉ ở nhãn ngắn đầu dòng; ký tự đặc biệt được thoát', () {
    expect(notifHtmlLine('Trời: 3 ngày tới <mưa> & nắng'), '<b>Trời:</b> 3 ngày tới &lt;mưa&gt; &amp; nắng');
    expect(notifHtmlLine('Số liệu tính đến: thời tiết 20/2'), '<b>Số liệu tính đến:</b> thời tiết 20/2');
    expect(notifHtmlLine('Không có nhãn'), 'Không có nhãn');
  });

  test('vẽ biểu tượng việc thành ảnh PNG; ảnh bệnh đọc từ gói app', () async {
    final png = await iconBitmap(Icons.water_drop_rounded, size: 64);
    expect(png.sublist(1, 4), [0x50, 0x4E, 0x47]); // "PNG"
    expect(await notifPictureBytes(const NotifPicture.task('nuoc')), isNotNull);
    expect(await notifPictureBytes(const NotifPicture.decision()), isNotNull);
    final img = await notifPictureBytes(const NotifPicture.asset('assets/knowledge/benh-bac-la-1.webp'));
    expect(img!.length, greaterThan(1000));
    expect(await notifPictureBytes(const NotifPicture.asset('assets/khong-co.webp')), isNull);
  });
}
