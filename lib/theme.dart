import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF1B3B5F);
  static const primaryLight = Color(0xFF2C5A8C);
  static const accent = Color(0xFFE8A33D);
  static const danger = Color(0xFFC24747);
  static const warning = Color(0xFFD98E2A);
  static const bg = Color(0xFFF6F7F9);
  static const card = Color(0xFFFFFFFF);
  static const textInk = Color(0xFF1D2733);
  static const textMuted = Color(0xFF64707D);
  static const border = Color(0xFFE1E5EA);
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.accent,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.textInk,
      ),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w600,
        color: AppColors.textInk,
      ),
      bodyMedium: TextStyle(color: AppColors.textInk),
      bodySmall: TextStyle(color: AppColors.textMuted),
    ),
  );
}

Color categoryColor(String label) {
  switch (label) {
    case 'Reckless Driving':
    case 'Suspected Impairment':
      return AppColors.danger;
    case 'Harassment':
      return const Color(0xFF8E3B8E);
    case 'Unsafe Vehicle Condition':
    case 'Suspicious Route Deviation':
      return AppColors.warning;
    default:
      return AppColors.primaryLight;
  }
}
