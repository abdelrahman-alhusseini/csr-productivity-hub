import 'package:flutter/material.dart';

class AppColors {
  static const deepNavy = Color(0xFF0B111D);
  static const navy = Color(0xFF111927);
  static const navy2 = Color(0xFF151F2E);
  static const card = Color(0xFF182334);
  static const cardSoft = Color(0xFF202D41);
  static const cardHover = Color(0xFF24364F);
  static const yellow = Color(0xFFFACC15);
  static const yellow2 = Color(0xFFEAB308);
  static const yellowSoft = Color(0xFF3B3007);
  static const blue = Color(0xFF3B82F6);
  static const blue2 = Color(0xFF2563EB);
  static const blueSoft = Color(0xFF14305D);
  static const cyan = Color(0xFF38BDF8);
  static const green = Color(0xFF22C55E);
  static const greenSoft = Color(0xFF0D3B2A);
  static const orange = Color(0xFFF59E0B);
  static const orangeSoft = Color(0xFF3B2A0D);
  static const red = Color(0xFFEF4444);
  static const redSoft = Color(0xFF3B1118);
  static const purple = Color(0xFF8B5CF6);
  static const purpleSoft = Color(0xFF291B4A);
  static const background = Color(0xFF080E17);
  static const text = Color(0xFFF8FAFC);
  static const muted = Color(0xFFA8B3C7);
  static const muted2 = Color(0xFF68758A);
  static const border = Color(0xFF273449);
  static const borderBright = Color(0xFFFACC15);
}

class AppTheme {
  static ThemeData get lightTheme => darkTheme;

  static ThemeData get darkTheme {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.yellow,
        secondary: AppColors.blue,
        surface: AppColors.card,
        error: AppColors.red,
      ),
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
      ),
      dividerColor: AppColors.border,
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.navy,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.navy2,
        hintStyle: const TextStyle(color: AppColors.muted2),
        labelStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.yellow, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.yellow,
          foregroundColor: AppColors.deepNavy,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.text,
          side: const BorderSide(color: AppColors.border),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: AppColors.cardSoft,
        contentTextStyle: TextStyle(color: AppColors.text),
      ),
    );
  }
}
