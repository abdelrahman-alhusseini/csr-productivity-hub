import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF061B33);
  static const deepNavy = Color(0xFF021022);
  static const blue = Color(0xFF2563EB);
  static const blueSoft = Color(0xFFEAF1FF);
  static const green = Color(0xFF12B76A);
  static const orange = Color(0xFFF79009);
  static const red = Color(0xFFF04438);
  static const purple = Color(0xFF7C3AED);
  static const background = Color(0xFFF5F7FB);
  static const card = Color(0xFFFFFFFF);
  static const text = Color(0xFF111827);
  static const muted = Color(0xFF667085);
  static const border = Color(0xFFE4E7EC);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      fontFamily: 'Arial',
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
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
          borderSide: const BorderSide(color: AppColors.blue, width: 1.4),
        ),
      ),
    );
  }
}
