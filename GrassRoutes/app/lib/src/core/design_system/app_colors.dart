import 'package:flutter/material.dart';

/// GrassRoutes Core Design System - Color Palette
/// "Warm neutrals, earthy organic greens, and sleek modern dark mode."
class AppColors {
  AppColors._();

  // === Earthy Greens ===
  static const Color greenPrimary = Color(0xFF4A7C59);
  static const Color greenLight = Color(0xFF86A873);
  static const Color greenDark = Color(0xFF2E4D38);
  static const Color greenAccent = Color(0xFFC7D9B7);

  // === Warm Neutrals (Light Mode) ===
  static const Color neutralBackground = Color(0xFFF9F7F3);
  static const Color neutralSurface = Color(0xFFFFFFFF);
  static const Color neutralTextPrimary = Color(0xFF2C2A29);
  static const Color neutralTextSecondary = Color(0xFF7A7571);
  static const Color borderLight = Color(0xFFE5E0D8);

  // === Sleek Modern Dark Mode ===
  static const Color darkBackground = Color(0xFF121212);
  static const Color darkSurface = Color(0xFF1E1E1E);
  static const Color darkSurfaceElevated = Color(0xFF2C2C2C);
  static const Color darkTextPrimary = Color(0xFFF5F5F5);
  static const Color darkTextSecondary = Color(0xFFA0A0A0);
  static const Color borderDark = Color(0xFF3A3A3A);

  // === UI Highlights ===
  static const Color errorRed = Color(0xFFD9534F);
  static const Color warningOrange = Color(0xFFF0AD4E);
  static const Color infoBlue = Color(0xFF5BC0DE);
  
  // === Glassmorphism Opacities ===
  static const double glassOpacityLight = 0.75;
  static const double glassOpacityDark = 0.85;
}
