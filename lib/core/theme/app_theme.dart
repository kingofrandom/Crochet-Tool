import 'package:flutter/material.dart';

class AppTheme {
  static const Color primarySageGreen = Color(0xFF748873);
  static const Color secondaryTerracotta = Color(0xFFB87C4C);
  static const Color surfaceWarmCream = Color(0xFFF3E8DA);
  static const Color textDarkCharcoal = Color(0xFF2F2F2F);

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: primarySageGreen,
    colorScheme: const ColorScheme.light(
      primary: primarySageGreen,
      secondary: secondaryTerracotta,
      surface: surfaceWarmCream,
      onSurface: textDarkCharcoal,
    ),
    scaffoldBackgroundColor: surfaceWarmCream,
    appBarTheme: const AppBarTheme(
      backgroundColor: surfaceWarmCream,
      foregroundColor: textDarkCharcoal,
    ),
    textTheme: const TextTheme(
      // Define text styles using GoogleFonts later
    ),
    buttonTheme: ButtonThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primarySageGreen,
        foregroundColor: surfaceWarmCream,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    ),
  );
}
