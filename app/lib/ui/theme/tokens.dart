import 'package:flutter/material.dart';

// UI tokens per docs/03-thiet-ke/phong-cach-giao-dien.md (§2–4).
// Colors sampled from the reference images, rounded. To change a color, edit it here and in the doc.

abstract final class AppColors {
  // Background and glass (§2.1).
  static const bgTop = Color(0xFF5A6A33);
  static const bgMid = Color(0xFF2E3A1B);
  static const bgBottom = Color(0xFF151B0C);
  // Cards really blur the image behind (GlassCard), so the tint only needs to be light like the reference.
  static const glass = Color(0x592C2C14);
  static const glassDeep = Color(0xA62A2814);
  static const glassTile = Color(0x29FFFFFF);
  static const glassBar = Color(0xB362635F);
  static const glassBorder = Color(0x26FFFFFF);
  static const chip = Color(0x997A7856);
  static const divider = Color(0x33FFFFFF);

  // Accent colors (§2.2).
  static const lime = Color(0xFFD2F76C);
  static const limeSoft = Color(0xFFBDC47A);
  static const onLime = Color(0xFF1F2410);
  static const mint = Color(0xFFBFF2BA);
  static const mintText = Color(0xFF2F6B2C);

  // Status colors, always paired with text (§2.3).
  static const ok = Color(0xFF84AC64);
  static const watch = Color(0xFFE8B04A);
  static const act = Color(0xFFE0664A);
  static const info = Color(0xFF8FC1D4);
  static const alertDot = Color(0xFFE88C3E);
  static const alertWarn = [Color(0xE0B8692A), Color(0x99503B1E)];
  static const alertAct = [Color(0xE0B8452A), Color(0x994A2016)];

  // Crop colors on the branch chart (§8.3).
  /// Season progress bar: rice colors from young to ripe (green → lime → straw yellow → ripe yellow), like the
  /// reference's multicolor temperature bar. Only about time in the season, not field status.
  static const seasonBar = [Color(0xFF6FA35A), lime, Color(0xFFE9C85E), Color(0xFFD99A45)];

  static const cropRice = lime;
  static const cropBean = Color(0xFFC9A27A);
  static const cropCorn = Color(0xFFE8B04A);
  // Added when the crop catalog gained cucumber, bitter melon, peanut and sesame.
  static const cropCucumber = Color(0xFF7FC4A6);
  static const cropBitterMelon = Color(0xFF5FA86A);
  static const cropPeanut = Color(0xFFB0805A);
  static const cropSesame = Color(0xFFDCCB9E);
  // Added with the agronomy lane's rotation table: Tết watermelon and managed fallow (straw-covered rest).
  static const cropWatermelon = Color(0xFFE07A6E);
  static const cropFallow = Color(0xFF9C8F7A);

  /// Color of a crop by its catalog code. Crops without their own color use the corn color.
  static Color crop(String id) => switch (id) {
    'lua' => cropRice,
    'dau_xanh' => cropBean,
    'dua_leo' => cropCucumber,
    'kho_qua' => cropBitterMelon,
    'dau_phong' => cropPeanut,
    'me' => cropSesame,
    'dua_hau' => cropWatermelon,
    'nghi_dat' => cropFallow,
    _ => cropCorn,
  };

  // Text (§2.4).
  static const text = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xB8FFFFFF);
  static const textMuted = Color(0x80FFFFFF);
  static const textOnLight = Color(0xFF1E1E1E);
}

abstract final class AppRadius {
  static const card = 28.0;
  static const tile = 18.0;
  static const sheet = 28.0;
}

abstract final class AppSpace {
  static const gutter = 16.0;
  static const gap = 12.0;
  static const pad = 18.0;

  /// Reserve space for the floating navigation bar at the bottom.
  static const navClearance = 112.0;
}

const appFont = 'BeVietnamPro';

/// Font sizes (§3): close to the reference for a clean look; users who need large text enable "Chữ to" (1.25× across the app).
abstract final class AppText {
  static const display = TextStyle(
    fontFamily: appFont,
    fontSize: 40,
    fontWeight: FontWeight.w300,
    height: 1.05,
    color: AppColors.text,
  );
  static const number = TextStyle(
    fontFamily: appFont,
    fontSize: 28,
    fontWeight: FontWeight.w400,
    height: 1.15,
    color: AppColors.text,
  );
  static const title = TextStyle(
    fontFamily: appFont,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.text,
  );
  static const body = TextStyle(
    fontFamily: appFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: AppColors.text,
  );
  static const label = TextStyle(
    fontFamily: appFont,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.35,
    color: AppColors.textSecondary,
  );
  static const caption = TextStyle(
    fontFamily: appFont,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.3,
    color: AppColors.textSecondary,
  );
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: appFont,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.lime,
      brightness: Brightness.dark,
      primary: AppColors.lime,
      onPrimary: AppColors.onLime,
      surface: AppColors.bgMid,
    ),
    scaffoldBackgroundColor: AppColors.bgBottom,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(fontFamily: appFont, bodyColor: AppColors.text, displayColor: AppColors.text),
    splashFactory: InkSparkle.splashFactory,
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.glassDeep,
      contentTextStyle: AppText.body,
    ),
  );
}
