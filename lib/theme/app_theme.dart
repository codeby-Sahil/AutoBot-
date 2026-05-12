import 'package:flutter/material.dart';

class AppTheme {
  static const Color bgColor = Color(0xFF0A0C10);
  static const Color surfaceColor = Color(0xFF12151C);
  static const Color cardColor = Color(0xFF1A1E28);
  static const Color borderColor = Color(0xFF252A36);
  static const Color greenColor = Color(0xFF00E676);
  static const Color redColor = Color(0xFFFF3D57);
  static const Color blueColor = Color(0xFF4FC3F7);
  static const Color amberColor = Color(0xFFFFB74D);
  static const Color textColor = Color(0xFFE8ECF4);
  static const Color mutedColor = Color(0xFF6B7280);

  static ThemeData get darkTheme => ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bgColor,
        colorScheme: const ColorScheme.dark(
          surface: surfaceColor,
          primary: greenColor,
          secondary: blueColor,
          error: redColor,
        ),
        fontFamily: 'SF Pro Display',
        appBarTheme: const AppBarTheme(
          backgroundColor: bgColor,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: textColor,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: textColor),
          bodyMedium: TextStyle(color: textColor),
          bodySmall: TextStyle(color: mutedColor),
        ),
      );
}
