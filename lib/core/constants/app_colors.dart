import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Palette
  static const Color primary = Color(0xFF4A6D5C); // Premium Earthy Green
  static const Color primaryLight = Color(0xFFDCE5E0);
  static const Color primaryDark = Color(0xFF2C4137);
  static const Color accent = Color(0xFFD4AF37); // Subtle Gold Accent
  
  // Neutral Palette
  static const Color background = Color(0xFFFBFBF9); // Off-white cream
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color surface = Colors.white;
  static const Color darkSurface = Color(0xFF1E293B);
  
  // Text Palette
  static const Color textMain = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);
  static const Color textOnDark = Colors.white;
  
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
  static const Color relaxCategory = Color(0xFFAAB8BB);
  static const Color focusCategory = Color(0xFF5D6D7E);

  // Gradients
  static const List<Color> zenGradient = [Color(0xFF4A6D5C), Color(0xFF8EAC9B)];
  static const List<Color> skyGradient = [Color(0xFF85C1E9), Color(0xFF3498DB)];
  static const List<Color> sunsetGradient = [Color(0xFFF39C12), Color(0xFFE67E22)];

  // Status Colors
  static const Color error = Color(0xFFD63031);
  static const Color success = Color(0xFF00B894);

  // Reel Detox Palette
  static const Color detoxPrimary = Color(0xFF1F3C88);
  static const Color detoxAccent = Color(0xFF4CAF50);
  static const Color detoxWarning = Color(0xFFFF9800);
  static const Color detoxDanger = Color(0xFFF44336);
  static const List<Color> detoxGradient = [Color(0xFF1F3C88), Color(0xFF4B79A1)];
}
