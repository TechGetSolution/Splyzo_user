import 'package:flutter/material.dart';

/// Splyzo Fresh Green theme (2026-12-26, Mohd ne chuna): hard navy nahi,
/// teal bhi nahi. Primary fresh halka hara, accent garam orange
/// (logo se mel), background halka cream, safed cards, soft shadows.
class AppColors {
  static const Color primary = Color(0xFF1E9E4A); // fresh halka hara
  static const Color primaryLight = Color(0xFF4CC96F); // gradient ka halka sira
  static const Color primaryDark =
      Color(0xFF147A38); // gradient ka gehra sira (navy nahi)
  static const Color logoNavy =
      Color(0xFF062158); // logo ka exact navy (sample kiya)
  static const Color orange = Color(0xFFFF7A00); // garam amber-orange accent
  static const Color accentSoft = Color(0xFFFFEEDD);
  static const Color background = Color(0xFFF6FBF3); // halka cream
  static const Color mintSoft = Color(0xFFE3F5E5);
  static const Color textDark = Color(0xFF1B3320);
  static const Color textGrey = Color(0xFF5F7263);
  static const Color green = Color(0xFF16A34A);
  static const Color border = Color(0xFFDCEEDC);
  static const Color shadow = Color(0x141E9E4A);
}

ThemeData buildAppTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.orange,
    surface: Colors.white,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.primary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: AppColors.primary,
        fontSize: 19,
        fontWeight: FontWeight.w800,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.mintSoft.withValues(alpha: 0.65),
      hintStyle: const TextStyle(color: AppColors.textGrey, fontSize: 14),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.orange, width: 1.6),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.red),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(54),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary,
      labelStyle: const TextStyle(color: AppColors.primary, fontSize: 13),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
  );
}
