import 'package:flutter/material.dart';

/// Token warna disalin dari frontend web (`src/index.css`, blok @theme).
class AppColors {
  AppColors._();

  static const ink = Color(0xFF12303A);
  static const inkSoft = Color(0xFF2B4A54);
  static const paper = Color(0xFFF0F3F1);
  static const surface = Color(0xFFFBFCFB);
  static const accent = Color(0xFF2E48D6);
  static const accentDark = Color(0xFF2236A8);
  static const accentLight = Color(0xFF9AA9FF);
  static const danger = Color(0xFFD02F1D);
  static const warn = Color(0xFFD99A00);
  static const safe = Color(0xFF17804C);
  static const muted = Color(0xFF566A70);
  static const border = Color(0xFFC9D3D0);
  static const sidebar = Color(0xFF0E2830);
}

/// Font judul. Nama konstanta lama dipertahankan; kini sans-serif sistem (web memakai Bricolage Grotesque).
const String kSerif = 'sans-serif';

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.light,
  ).copyWith(
    primary: AppColors.accent,
    onPrimary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    error: AppColors.danger,
  );

  OutlineInputBorder border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.ink, 1.5),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.5),
      hintStyle: const TextStyle(color: AppColors.muted),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        disabledBackgroundColor: const Color(0x992E48D6),
        disabledForegroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(6)),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: AppColors.accentDark),
    ),
  );
}
