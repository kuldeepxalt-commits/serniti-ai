import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette (Calm Forest & Sage)
  static const Color primary = Color(0xFF4A6D5C); // Premium Earthy Sage
  static const Color primaryLight = Color(0xFF8EAC9B);
  static const Color primaryDark = Color(0xFF2C4137);
  static const Color accent = Color(0xFFD4AF37); // Subtle Gold Accent
  
  // Neutral Palette (Mist & Deep Forest)
  static const Color background = Color(0xFFF8F9F8); // Soft Mist
  static const Color darkBackground = Color(0xFF121A16); // Deep Night Forest
  static const Color surface = Colors.white;
  static const Color darkSurface = Color(0xFF1D2923); // Muted Pine Surface
  
  // Text Palette
  static const Color textMain = Color(0xFF1A1F1C); // Dark Moss
  static const Color textSecondary = Color(0xFF5F6B65); // Slate Moss
  static const Color textOnDark = Color(0xFFE3E8E5); // Off-white Mist
  
  // Glow & Elevation
  static const Color glowColor = Color(0x334A6D5C);
  static const List<BoxShadow> premiumShadow = [
    BoxShadow(
      color: Color(0x0F000000),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  // Specific category colors
  static const Color sleepCategory = Color(0xFF2C3E50);
  static const Color relaxCategory = Color(0xFF8EAC99);
  static const Color focusCategory = Color(0xFF5D6D7E);

  // Gradients
  static const List<Color> zenGradient = [Color(0xFF4A6D5C), Color(0xFF8EAC9B)];
  static const List<Color> skyGradient = [Color(0xFF85C1E9), Color(0xFF3498DB)];
  static const List<Color> forestGradient = [Color(0xFF121A16), Color(0xFF1D2923)];

  // Status Colors
  static const Color error = Color(0xFFD63031);
  static const Color success = Color(0xFF00B894);

  // Reel Detox Palette
  static const Color detoxPrimary = Color(0xFF4A6D5C); // Aligning with main theme
  static const Color detoxAccent = Color(0xFF8EAC9B);
  static const Color detoxWarning = Color(0xFFFF9800);
  static const Color detoxDanger = Color(0xFFF44336);
  static const List<Color> detoxGradient = [Color(0xFF4A6D5C), Color(0xFF2C4137)];
}
