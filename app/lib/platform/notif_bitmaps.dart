import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ui/widgets/task_icon.dart';
import 'notification_plan.dart';

/// Notification picture colors: lime background, dark moss icon, like the app's primary button.
const _lime = Color(0xFFD2F76C);
const _onLime = Color(0xFF1F2410);

/// PNG (or original bundled image) for the small picture on the right of a notification. Null on error: the notification
/// is still posted, just without a picture.
Future<Uint8List?> notifPictureBytes(NotifPicture p, {AssetBundle? bundle}) async {
  try {
    if (p.asset case final asset?) {
      final data = await (bundle ?? rootBundle).load(asset);
      return data.buffer.asUint8List();
    }
    final icon = p.decision ? Icons.call_split_rounded : taskIconData(p.taskIcon);
    return await iconBitmap(icon);
  } catch (e) {
    debugPrint('[thông báo] không vẽ được ảnh nhỏ: $e');
    return null;
  }
}

/// Draws [icon] centered in a circle of color [background], as a PNG [size] pixels wide.
Future<Uint8List> iconBitmap(IconData icon, {Color background = _lime, Color foreground = _onLime, int size = 128}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final s = size.toDouble();
  canvas.drawCircle(Offset(s / 2, s / 2), s / 2, Paint()..color = background);
  final painter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(fontFamily: icon.fontFamily, package: icon.fontPackage, fontSize: s * 0.56, color: foreground),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, Offset((s - painter.width) / 2, (s - painter.height) / 2));
  final image = await recorder.endRecording().toImage(size, size);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}
