import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'gdg_colors.dart';

/// GDG Material 3 Theme definition with Google Fonts (Plus Jakarta Sans)
class GDGTheme {
  GDGTheme._();

  static ThemeData lightTheme() {
    final baseTextTheme = Typography.material2021().black;
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: GDGColors.surfaceLight,
      colorScheme: const ColorScheme.light(
        primary: GDGColors.googleBlue,
        onPrimary: Colors.white,
        secondary: GDGColors.googleGreen,
        onSecondary: Colors.white,
        tertiary: GDGColors.googleYellow,
        onTertiary: Colors.black87,
        error: GDGColors.googleRed,
        onError: Colors.white,
        surface: GDGColors.surfaceCardLight,
        onSurface: GDGColors.textPrimaryLight,
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: GDGColors.textPrimaryLight,
          letterSpacing: -0.5,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: GDGColors.textPrimaryLight,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: GDGColors.textPrimaryLight,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: GDGColors.textPrimaryLight,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          color: GDGColors.textPrimaryLight,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: GDGColors.textSecondaryLight,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: GDGColors.surfaceCardLight,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GDGColors.surfaceBorderLight, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: GDGColors.surfaceLight,
        foregroundColor: GDGColors.textPrimaryLight,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: GDGColors.surfaceCardLight,
        selectedItemColor: GDGColors.googleBlue,
        unselectedItemColor: GDGColors.textTertiaryLight,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }

  static ThemeData darkTheme() {
    final baseTextTheme = Typography.material2021().white;
    final textTheme = GoogleFonts.plusJakartaSansTextTheme(baseTextTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: GDGColors.surfaceDark,
      colorScheme: const ColorScheme.dark(
        primary: GDGColors.googleBlue,
        onPrimary: Colors.white,
        secondary: GDGColors.googleGreen,
        onSecondary: Colors.white,
        tertiary: GDGColors.googleYellow,
        onTertiary: Colors.black87,
        error: GDGColors.googleRed,
        onError: Colors.white,
        surface: GDGColors.surfaceCardDark,
        onSurface: GDGColors.textPrimaryDark,
      ),
      textTheme: textTheme.copyWith(
        displayLarge: textTheme.displayLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: GDGColors.textPrimaryDark,
          letterSpacing: -0.5,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: GDGColors.textPrimaryDark,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: GDGColors.textPrimaryDark,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: GDGColors.textPrimaryDark,
        ),
        bodyLarge: textTheme.bodyLarge?.copyWith(
          color: GDGColors.textPrimaryDark,
          fontSize: 16,
          height: 1.5,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: GDGColors.textSecondaryDark,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      cardTheme: CardThemeData(
        color: GDGColors.surfaceCardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: GDGColors.surfaceBorderDark, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: GDGColors.surfaceDark,
        foregroundColor: GDGColors.textPrimaryDark,
        elevation: 0,
        centerTitle: false,
        scrolledUnderElevation: 0,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: GDGColors.surfaceCardDark,
        selectedItemColor: GDGColors.googleBlue,
        unselectedItemColor: GDGColors.textTertiaryDark,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
