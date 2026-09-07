import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Modern purple/lavender theme matching My Stitch Addiction beta design
class AppTheme {
  // Primary Colors - Purple/Lavender Palette
  static const Color primary = Color(0xFFC8A8E0);
  static const Color primaryLight = Color(0xFFE8D5F2);
  static const Color primaryDark = Color(0xFFA67BC8);
  static const Color secondary = Color(0xFFB8A8D8);
  static const Color accent = Color(0xFFE8B8E8);

  // Background Colors
  static const Color background = Color(0xFFFAFBFF);
  static const Color backgroundGradientStart = Color(0xFFF5F3FF);
  static const Color backgroundGradientEnd = Color(0xFFEFE9FF);

  // Surface Colors
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceGlass =
      Color(0xB3FFFFFF); // rgba(255, 255, 255, 0.7)
  static const Color surfaceGlassStrong =
      Color(0xD9FFFFFF); // rgba(255, 255, 255, 0.85)
  static const Color surfaceVariant = Color(0xFFF8F5FF);
  static const Color surfacePurple =
      Color(0x1AC8A8E0); // rgba(200, 168, 224, 0.1)

  // Text Colors
  static const Color textPrimary = Color(0xFF2D2D3A);
  static const Color textSecondary = Color(0xFF6B6B7E);
  static const Color textMuted = Color(0xFFA8A8B8);
  static const Color textLight = Color(0xFFD4D4E0);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Border Colors
  static const Color border = Color(0x26C8A8E0); // rgba(200, 168, 224, 0.15)
  static const Color borderLight =
      Color(0x14C8A8E0); // rgba(200, 168, 224, 0.08)

  // Status Colors
  static const Color success = Color(0xFF98D4A4);
  static const Color warning = Color(0xFFFFD19A);
  static const Color error = Color(0xFFFFB4AB);
  static const Color info = Color(0xFFB8C8E8);

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 12.0;
  static const double spacingLG = 16.0;
  static const double spacingXL = 20.0;
  static const double spacingXXL = 24.0;
  static const double spacingXXXL = 32.0;

  // Border Radius
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radiusXXL = 24.0;

  // Gradient Colors
  static const Color cardGradientStart =
      Color(0x4DE8D5F2); // rgba(232, 213, 242, 0.3)
  static const Color cardGradientEnd =
      Color(0x33D4B5E8); // rgba(212, 181, 232, 0.2)

  // Legacy color names for backward compatibility (deprecated)
  @Deprecated('Use primary instead')
  static const Color primarySageGreen = primary;
  @Deprecated('Use secondary instead')
  static const Color secondaryTerracotta = secondary;
  @Deprecated('Use background instead')
  static const Color surfaceWarmCream = background;
  @Deprecated('Use textPrimary instead')
  static const Color textDarkCharcoal = textPrimary;

  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primaryColor: primary,
    colorScheme: const ColorScheme.light(
      primary: primary,
      secondary: secondary,
      surface: surface,
      onSurface: textPrimary,
      error: error,
    ),
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: textPrimary,
      titleTextStyle: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: -0.2,
      ),
    ),
    textTheme: TextTheme(
      displayLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.5,
        height: 1.25,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: textPrimary,
        letterSpacing: -0.3,
        height: 1.29,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: -0.2,
        height: 1.33,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.4,
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.4,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 18,
        fontWeight: FontWeight.w500,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.44,
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: textPrimary,
        letterSpacing: 0,
        height: 1.43,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textPrimary,
        letterSpacing: 0.3,
        height: 1.33,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w400,
        color: textSecondary,
        letterSpacing: 0.2,
        height: 1.27,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusLG),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceVariant,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMD),
        borderSide: const BorderSide(color: border, width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMD),
        borderSide: const BorderSide(color: border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMD),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radiusMD),
        borderSide: const BorderSide(color: error, width: 1),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: spacingLG,
        vertical: spacingMD,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: textOnPrimary,
        elevation: 4,
        shadowColor: primary.withValues(alpha: 0.3),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXXL,
          vertical: spacingMD + 2,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: textSecondary,
        side: const BorderSide(color: border, width: 1),
        textStyle: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: spacingXXL,
          vertical: spacingMD,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusMD),
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceVariant,
      labelStyle: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: textSecondary,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: spacingSM,
        vertical: spacingXS,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusSM),
      ),
    ),
  );

  /// Box shadow for cards (small)
  static List<BoxShadow> get shadowSM => [
        BoxShadow(
          color: primary.withValues(alpha: 0.08),
          offset: const Offset(0, 2),
          blurRadius: 4,
          spreadRadius: 0,
        ),
      ];

  /// Box shadow for cards (medium)
  static List<BoxShadow> get shadowMD => [
        BoxShadow(
          color: primary.withValues(alpha: 0.12),
          offset: const Offset(0, 4),
          blurRadius: 8,
          spreadRadius: 0,
        ),
      ];

  /// Box shadow for cards (large)
  static List<BoxShadow> get shadowLG => [
        BoxShadow(
          color: primary.withValues(alpha: 0.15),
          offset: const Offset(0, 8),
          blurRadius: 16,
          spreadRadius: 0,
        ),
      ];

  /// Box shadow for cards (extra large)
  static List<BoxShadow> get shadowXL => [
        BoxShadow(
          color: primary.withValues(alpha: 0.2),
          offset: const Offset(0, 12),
          blurRadius: 24,
          spreadRadius: 0,
        ),
      ];

  /// Glass morphism shadow
  static List<BoxShadow> get shadowGlass => [
        const BoxShadow(
          color: Color(0x0D000000),
          offset: Offset(0, 4),
          blurRadius: 12,
          spreadRadius: 0,
        ),
      ];
}
