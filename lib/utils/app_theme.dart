import 'package:flutter/material.dart';

class AppTheme {
  // ── 메인 컬러 (스타일 2: 컬러풀 오션) ──
  static const Color deepOcean = Color(0xFF0D2137);
  static const Color oceanBlue = Color(0xFF1A3A5C);
  static const Color teal = Color(0xFF0E7490);
  static const Color lightTeal = Color(0xFF06B6D4);
  static const Color amber = Color(0xFFF6AD55);
  static const Color amberDark = Color(0xFFED8936);

  // 행 배경
  static const Color pastBg = Color(0xFF2D3748);
  static const Color pastBgLight = Color(0xFF4A5568);
  static const Color todayBg = Color(0xFFFFFFFF);
  static const Color forecastBg = Color(0xFFE0F7FA);
  static const Color forecastBg2 = Color(0xFFB2EBF2);

  // 상태 컬러
  static const Color good = Color(0xFF38A169);
  static const Color warning = Color(0xFFD69E2E);
  static const Color danger = Color(0xFFE53E3E);
  static const Color info = Color(0xFF3182CE);

  // 텍스트
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF1A202C);
  static const Color textGray = Color(0xFF718096);
  static const Color textLight = Color(0xFFE2E8F0);

  static ThemeData get theme => ThemeData(
        colorScheme: const ColorScheme.dark(
          primary: lightTeal,
          secondary: amber,
          surface: oceanBlue,
        ),
        scaffoldBackgroundColor: deepOcean,
        fontFamily: 'sans-serif',
        appBarTheme: const AppBarTheme(
          backgroundColor: oceanBlue,
          foregroundColor: textWhite,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: textWhite,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: amber,
            foregroundColor: textDark,
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            padding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: textWhite, fontSize: 16),
          bodyMedium: TextStyle(color: textLight, fontSize: 14),
          titleLarge: TextStyle(
              color: textWhite, fontSize: 22, fontWeight: FontWeight.bold),
          titleMedium: TextStyle(
              color: textWhite, fontSize: 18, fontWeight: FontWeight.w600),
        ),
      );
}
