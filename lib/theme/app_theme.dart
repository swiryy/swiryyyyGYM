import 'package:flutter/material.dart';

class AppColors {
  // Architectural obsidian canvas & glass tiers (zero rainbow AI-slop)
  static const bg = Color(0xFF050608);
  static const bgGlowTop = Color(0xFF141B24);
  static const bgGlowSide = Color(0xFF101614);

  // Smoked Liquid Glass fills
  static const glassHeavy = Color(0xB811141B);
  static const glassRegular = Color(0x88141820);
  static const glassQuiet = Color(0x5512161E);
  static const glassRaised = Color(0xCC1B202B);

  // Specular hairlines
  static const rimBright = Color(0x3DFFFFFF);
  static const rimMid = Color(0x18FFFFFF);
  static const rimDark = Color(0x0AFFFFFF);
  static const hairline = Color(0x14FFFFFF);

  // Single disciplined athletic accent (refined volt-ice)
  static const accent = Color(0xFFE2FF4B);
  static const accentGlow = Color(0x2AE2FF4B);
  static const accentRim = Color(0x7AE2FF4B);

  // Neutral monochrome ink
  static const textPrimary = Color(0xFFF6F7F9);
  static const textSecondary = Color(0xFF939AA8);
  static const textMuted = Color(0xFF5D6472);

  // Semantic only when truly required
  static const danger = Color(0xFFFF5E5E);
  static const dangerDim = Color(0x24FF5E5E);
}

class AppTheme {
  static ThemeData darkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: Color(0xFF07080A),
      secondary: AppColors.textPrimary,
      onSecondary: Color(0xFF07080A),
      surface: Color(0xFF101319),
      onSurface: AppColors.textPrimary,
      error: AppColors.danger,
      onError: Color(0xFF07080A),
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
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 24,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0x99161A22),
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
          borderSide: const BorderSide(color: AppColors.accent, width: 1.3),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: const Color(0xFF07080A),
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
        backgroundColor: const Color(0xEE181C24),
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
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: const Color(0xF012151C),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(26),
          side: const BorderSide(color: AppColors.rimMid),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Color(0xF210131A),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
    );
  }
}
