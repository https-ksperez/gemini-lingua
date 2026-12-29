import 'package:flutter/material.dart';

/// Official Google Developer Groups (GDG) & Google Brand Design Colors
class GDGColors {
  GDGColors._();

  // Primary Google Brand Palette
  static const Color googleBlue = Color(0xFF4285F4);
  static const Color googleGreen = Color(0xFF34A853);
  static const Color googleYellow = Color(0xFFFBBC05);
  static const Color googleRed = Color(0xFFEA4335);

  // Surface & Neutral Colors
  static const Color surfaceLight = Color(0xFFF8F9FA);
  static const Color surfaceCardLight = Color(0xFFFFFFFF);
  static const Color surfaceBorderLight = Color(0xFFE8EAED);
  static const Color surfaceSubtleLight = Color(0xFFF1F3F4);

  static const Color surfaceDark = Color(0xFF121212);
  static const Color surfaceCardDark = Color(0xFF1E1E1E);
  static const Color surfaceBorderDark = Color(0xFF2D2D2D);
  static const Color surfaceSubtleDark = Color(0xFF282828);

  // Typography & Content Colors
  static const Color textPrimaryLight = Color(0xFF202124);
  static const Color textSecondaryLight = Color(0xFF5F6368);
  static const Color textTertiaryLight = Color(0xFF80868B);

  static const Color textPrimaryDark = Color(0xFFE8EAED);
  static const Color textSecondaryDark = Color(0xFF9AA0A6);
  static const Color textTertiaryDark = Color(0xFF80868B);

  // Gradients
  static const LinearGradient googleBrandGradient = LinearGradient(
    colors: [
      googleBlue,
      googleRed,
      googleYellow,
      googleGreen,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient voiceWaveformGradient = LinearGradient(
    colors: [
      googleBlue,
      Color(0xFF8AB4F8),
      googleGreen,
      Color(0xFF81C995),
      googleYellow,
      Color(0xFFFDD663),
      googleRed,
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
