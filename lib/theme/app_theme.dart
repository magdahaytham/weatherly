import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF3498DB);
  static const Color backgroundColor = Color(0xFFF5F9FC);
  static const Color headingColor = Color(0xFF1B2A41);
  static const Color bodyColor = Color(0xFF526477);
  static const Color weatherAccentColor = Color(0xFFFFB74D);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
      ),

      scaffoldBackgroundColor: backgroundColor,

      appBarTheme: const AppBarTheme(
        backgroundColor: backgroundColor,
        foregroundColor: headingColor,
        elevation: 0,
        centerTitle: true,
      ),

      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: headingColor,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: headingColor,
        ),

        displayLarge: TextStyle(
          fontSize: 64,
          fontWeight: FontWeight.bold,
          color: headingColor,
        ),

        titleLarge: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: headingColor,
        ),

        bodyMedium: TextStyle(fontSize: 16, color: bodyColor),
      ),
    );
  }
}
