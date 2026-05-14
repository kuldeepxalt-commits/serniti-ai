import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppDesignSystem {
  // Spacing System (8px rhythm)
  static const double kSpace4 = 4.0;
  static const double kSpace8 = 8.0;
  static const double kSpace12 = 12.0;
  static const double kSpace16 = 16.0;
  static const double kSpace20 = 20.0;
  static const double kSpace24 = 24.0;
  static const double kSpace28 = 28.0;
  static const double kSpace32 = 32.0;
  static const double kSpace48 = 48.0;

  // Border Radius
  static const double kRadiusExtraSmall = 8.0;
  static const double kRadiusSmall = 16.0;
  static const double kRadiusMedium = 24.0;
  static const double kRadiusLarge = 32.0;
  static const double kRadiusCircular = 100.0;

  // Typography
  static TextStyle h1(BuildContext context) => GoogleFonts.outfit(
        fontSize: 32,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.headlineLarge?.color,
        letterSpacing: -0.5,
      );

  static TextStyle h2(BuildContext context) => GoogleFonts.outfit(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.headlineMedium?.color,
        letterSpacing: -0.3,
      );

  static TextStyle h3(BuildContext context) => GoogleFonts.outfit(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).textTheme.titleLarge?.color,
      );

  static TextStyle bodyLarge(BuildContext context) => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: Theme.of(context).textTheme.bodyLarge?.color,
        height: 1.5,
      );

  static TextStyle bodyMedium(BuildContext context) => GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).textTheme.bodyMedium?.color,
        height: 1.4,
      );

  static TextStyle caption(BuildContext context) => GoogleFonts.outfit(
        fontSize: 12,
        fontWeight: FontWeight.normal,
        color: Theme.of(context).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
      );

  static TextStyle buttonLabel() => GoogleFonts.outfit(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.5,
      );

  // Modern Colors (if theme is not enough)
  static const Color kNeutralGrey = Color(0xFFF3F4F6);
  static const Color kSoftGreen = Color(0xFFD1FAE5);
  static const Color kDeepNavy = Color(0xFF1E293B);
}
