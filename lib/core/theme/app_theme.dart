import 'package:flutter/material.dart';

/// 앱 전체 테마 정의 (Organic Healing Concept)
class AppTheme {
  // ---------------------------------------------------------------------------
  // Color Palette
  // ---------------------------------------------------------------------------
  static const Color background = Color(0xFFF7F5F0); // Soft Beige
  static const Color textInk = Color(0xFF4A5D4F); // Sage Green (Text)
  static const Color primaryGreen = Color(0xFF6B8E78); // Leaf Green (Primary)
  static const Color checkSuccess = Color(0xFFA8B5AB); // Muted Green
  static const Color warningRose = Color(0xFFD4A5A5); // Dried Rose
  static const Color cardSurface = Colors.white; // Card Background

  // ---------------------------------------------------------------------------
  // Text Styles (Typography)
  // ---------------------------------------------------------------------------
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      color: textInk,
      fontFamily: 'KoPubBatang', // 추후 폰트 에셋 추가 필요
      fontWeight: FontWeight.bold,
      fontSize: 32,
    ),
    displayMedium: TextStyle(
      color: textInk,
      fontFamily: 'KoPubBatang',
      fontWeight: FontWeight.bold,
      fontSize: 24,
    ),
    bodyLarge: TextStyle(
      color: textInk,
      fontFamily: 'GowunDodum', // 추후 폰트 에셋 추가 필요
      fontSize: 18,
    ),
    bodyMedium: TextStyle(
      color: textInk,
      fontFamily: 'GowunDodum',
      fontSize: 16,
    ),
    labelLarge: TextStyle(
      color: Colors.white,
      fontFamily: 'GowunDodum',
      fontWeight: FontWeight.bold,
      fontSize: 16,
    ),
  );

  // ---------------------------------------------------------------------------
  // Theme Data Builder
  // ---------------------------------------------------------------------------
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.light(
        primary: primaryGreen,
        secondary: checkSuccess,
        surface: cardSurface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textInk,
        error: warningRose,
        onError: Colors.white,
      ),
      textTheme: _textTheme,

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        foregroundColor: textInk,
        elevation: 0,
        centerTitle: false,
      ),

      // Card Theme (Organic Shape & Shadow)
      // Card Theme (Organic Shape & Shadow)
      // cardTheme: CardTheme(
      //   color: cardSurface,
      //   elevation: 4,
      //   shadowColor: textInk.withValues(alpha: 0.05),
      //   margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      // ),

      // Floating Action Button
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(), // 완전한 원형
      ),

      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return checkSuccess;
          }
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        shape: const CircleBorder(), // 원형 체크박스
        side: const BorderSide(color: checkSuccess, width: 1.5), // 테두리 두께 조정
        splashRadius: 20,
      ),
    );
  }
}
