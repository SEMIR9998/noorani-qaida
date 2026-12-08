import 'package:flutter/material.dart';

class AppColors {
  static const navy = Color(0xFF0B2B66);
  static const blue = Color(0xFF1685D8);
  static const gold = Color(0xFFD4AF37);
  static const background = Color(0xFFF7F9FC);
  static const white = Color(0xFFFFFFFF);
  static const darkBg = Color(0xFF0A1428);
  static const darkSurface = Color(0xFF13213F);
  static const ok = Color(0xFF2E9E5B);
  static const bad = Color(0xFFD64545);
}

class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.navy,
      secondary: AppColors.blue,
      tertiary: AppColors.gold,
      surface: AppColors.white,
      onSurface: const Color(0xFF14213D),
    );
    return _base(scheme, AppColors.background);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.blue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.blue,
      secondary: AppColors.blue,
      tertiary: AppColors.gold,
      surface: AppColors.darkSurface,
      onSurface: const Color(0xFFE8EEF9),
    );
    return _base(scheme, AppColors.darkBg);
  }

  static ThemeData _base(ColorScheme scheme, Color bg) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.brightness == Brightness.light
            ? AppColors.navy
            : AppColors.darkSurface,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }
}

/// Style used for every piece of Arabic text in the app.
class ArabicStyle {
  static const fallback = [
    'Noto Naskh Arabic',
    'Traditional Arabic',
    'Geeza Pro',
    'Segoe UI',
    'Arial',
  ];

  static TextStyle of(double size, {Color? color, bool bold = false}) =>
      TextStyle(
        fontFamily: 'Amiri',
        fontFamilyFallback: fallback,
        fontSize: size,
        height: 1.8,
        color: color,
        fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      );
}
