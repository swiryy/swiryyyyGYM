import 'package:flutter/material.dart';

class AppColors {
  // Pure OLED black minimalism + whisper-quiet Dark Liquid Glass
  static const bg = Color(0xFF000000);

  static const glassHeavy = Color(0xC20C0E12);
  static const glassRegular = Color(0x8A0E1016);
  static const glassQuiet = Color(0x4D0D0F14);
  static const glassRaised = Color(0xCC161920);

  // Ultra-fine hairlines
  static const rimBright = Color(0x2BFFFFFF);
  static const rimMid = Color(0x13FFFFFF);
  static const rimDark = Color(0x07FFFFFF);
  static const hairline = Color(0x10FFFFFF);

  // Single restrained accent
  static const accent = Color(0xFFE2FF4B);
  static const accentGlow = Color(0x20E2FF4B);
  static const accentRim = Color(0x5CE2FF4B);

  // Pure monochrome typography
  static const textPrimary = Color(0xFFFAFAFA);
  static const textSecondary = Color(0xFF8A8F99);
  static const textMuted = Color(0xFF525761);

  static const danger = Color(0xFFFF5C5C);
  static const dangerDim = Color(0x22FF5C5C);
}

class AppTheme {
  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: Color(0xFF000000),
      secondary: AppColors.textPrimary,
      onSecondary: Color(0xFF000000),
      surface: Color(0xFF0C0E12),
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
      onError: Color(0xFF000000),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: Colors.transparent,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x9912151C),
        hintStyle: const TextStyle(color: AppColors.textMuted),
        labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.rimMid),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.rimMid),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: const Color(0xFF000000),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 15,
            letterSpacing: -0.2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.textPrimary,
          side: const BorderSide(color: AppColors.rimMid),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: const Color(0xEE14171E),
        contentTextStyle: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w600,
          fontSize: 13.5,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.rimMid),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.hairline,
        thickness: 0.8,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xF50E1015),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.rimMid),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xF50C0E13),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
