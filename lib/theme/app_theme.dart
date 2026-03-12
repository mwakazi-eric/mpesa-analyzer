import 'package:flutter/material.dart';

class AppTheme {
  static const Color background = Color(0xFF0F172A); // Deep slate dark
  static const Color cardColor = Color(0xFF1E293B); // Lighter slate for cards
  static const Color primaryAccent = Color(0xFF10B981); // Vibrant Emerald Green (Income)
  static const Color secondaryAccent = Color(0xFFEF4444); // Vibrant Red (Expense)
  static const Color feeAccent = Color(0xFFF59E0B); // Amber (Fees)
  static const Color textMain = Color(0xFFF8FAFC); // Almost white
  static const Color textSub = Color(0xFF94A3B8); // Slate gray

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primaryAccent,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccent,
        secondary: secondaryAccent,
        surface: cardColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: textMain,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.1,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(color: textMain, fontSize: 32, fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(color: textMain, fontSize: 24, fontWeight: FontWeight.w600),
        titleLarge: TextStyle(color: textMain, fontSize: 18, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(color: textMain, fontSize: 16),
        bodyMedium: TextStyle(color: textSub, fontSize: 14),
      ),
      cardTheme: const CardThemeData(
        color: cardColor,
        elevation: 8,
        shadowColor: Colors.black45,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    );
  }
}
