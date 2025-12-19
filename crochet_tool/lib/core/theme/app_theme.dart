import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
    appBarTheme: AppBarTheme(
      backgroundColor: surfaceWarmCream,
      foregroundColor: textDarkCharcoal,
      titleTextStyle: GoogleFonts.vollkorn(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: textDarkCharcoal,
      ),
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.vollkorn(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: textDarkCharcoal,
      ),
      displayMedium: GoogleFonts.vollkorn(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: textDarkCharcoal,
      ),
      displaySmall: GoogleFonts.vollkorn(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: textDarkCharcoal,
      ),
      headlineMedium: GoogleFonts.vollkorn(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: textDarkCharcoal,
      ),
      titleLarge: GoogleFonts.vollkorn(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textDarkCharcoal,
      ),
      titleMedium: GoogleFonts.vollkorn(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: textDarkCharcoal,
      ),
      bodyLarge: GoogleFonts.mulish(
        fontSize: 16,
        color: textDarkCharcoal,
      ),
      bodyMedium: GoogleFonts.mulish(
        fontSize: 14,
        color: textDarkCharcoal,
      ),
      bodySmall: GoogleFonts.mulish(
        fontSize: 12,
        color: textDarkCharcoal,
      ),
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
        textStyle: GoogleFonts.mulish(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    ),
  );
}
