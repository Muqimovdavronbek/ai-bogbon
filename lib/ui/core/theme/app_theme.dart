import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // High-contrast sunlight-optimized palette
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceTint = Color(0xFFF3F8F4);
  static const Color cardBorder = Color(0xFFCBD5E1);
  static const Color strongBorder = Color(0xFF1B5E20);

  static const Color primaryGreen = Color(0xFF14532D);
  static const Color primaryGreenLight = Color(0xFF1E7E34);
  static const Color primaryGreenSoft = Color(0xFFE8F5E9);

  static const Color voiceBlue = Color(0xFF0C4A6E);
  static const Color voiceGold = Color(0xFF92400E);
  static const Color voiceGoldSoft = Color(0xFFFEF3C7);

  static const Color textPrimary = Color(0xFF0A0A0A);
  static const Color textSecondary = Color(0xFF334155);

  static const Color statusGreenBg = Color(0xFFDCFCE7);
  static const Color statusGreenFg = Color(0xFF14532D);
  static const Color statusYellowBg = Color(0xFFFEF3C7);
  static const Color statusYellowFg = Color(0xFF92400E);
  static const Color statusRedBg = Color(0xFFFEE2E2);
  static const Color statusRedFg = Color(0xFF991B1B);
}

class AppTheme {
  AppTheme._();

  static ThemeData build() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryGreen,
        primary: AppColors.primaryGreen,
        onPrimary: Colors.white,
        secondary: AppColors.voiceBlue,
        onSecondary: Colors.white,
        surface: AppColors.background,
        onSurface: AppColors.textPrimary,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        toolbarHeight: 68,
        titleTextStyle: TextStyle(
          color: AppColors.textPrimary,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
        iconTheme: IconThemeData(color: AppColors.textPrimary, size: 30),
      ),
      textTheme: base.textTheme.copyWith(
        headlineMedium: const TextStyle(
          fontSize: 26,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          height: 1.25,
        ),
        headlineSmall: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          height: 1.25,
        ),
        titleLarge: const TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
          height: 1.3,
        ),
        titleMedium: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
          height: 1.35,
        ),
        bodyLarge: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w500,
          color: AppColors.textPrimary,
          height: 1.45,
        ),
        bodyMedium: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
          height: 1.4,
        ),
        labelLarge: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.textPrimary,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 64),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          elevation: 2,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 64),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          side: const BorderSide(color: AppColors.primaryGreen, width: 2.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.background,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder, width: 1.8),
        ),
      ),
    );
  }
}
