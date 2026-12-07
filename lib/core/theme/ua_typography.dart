import 'package:flutter/material.dart';

/// Manrope typography scale per the Unreleased Audio brand guideline.
abstract final class UATypography {
  static const String fontFamily = 'Manrope';

  static TextStyle displayCompact(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 48,
        height: 1.0625,
        letterSpacing: -1.44,
        color: color,
      );

  static TextTheme textTheme(Color ink) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 64,
        height: 1.0625,
        letterSpacing: -1.92,
        color: ink,
      ),
      displayMedium: displayCompact(ink),
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 44,
        height: 1.18,
        letterSpacing: -0.88,
        color: ink,
      ),
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w700,
        fontSize: 44,
        height: 1.18,
        letterSpacing: -0.88,
        color: ink,
      ),
      headlineMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 32,
        height: 1.25,
        letterSpacing: -0.48,
        color: ink,
      ),
      headlineSmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.33,
        letterSpacing: -0.24,
        color: ink,
      ),
      titleLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 24,
        height: 1.33,
        letterSpacing: -0.24,
        color: ink,
      ),
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 18,
        height: 1.44,
        letterSpacing: 0,
        color: ink,
      ),
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0,
        color: ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 18,
        height: 1.56,
        letterSpacing: 0,
        color: ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 16,
        height: 1.625,
        letterSpacing: 0,
        color: ink,
      ),
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w400,
        fontSize: 13,
        height: 1.38,
        letterSpacing: 0.13,
        color: ink,
      ),
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0,
        color: ink,
      ),
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 13,
        height: 1.38,
        letterSpacing: 0.13,
        color: ink,
      ),
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontWeight: FontWeight.w600,
        fontSize: 12,
        height: 1.33,
        letterSpacing: 1.68,
        color: ink,
      ),
    );
  }
}
