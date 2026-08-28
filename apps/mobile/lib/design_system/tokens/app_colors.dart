import 'package:flutter/material.dart';

class AppColors {
  // Backgrounds
  static const Color backgroundBase = Color(0xFF070708);
  static const Color backgroundSurface = Color(0xFF0B2A1A);
  static const Color backgroundSurfaceElevated = Color(0xFF0B2A1A);
  static const Color backgroundGrid = Color(0x22FFFFFF);

  // Borders
  static const Color borderSubtle = Color(0x18FFFFFF);
  static const Color borderBrand = Color(0xFF135C3A);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xBFD8E6DF);
  static const Color textDisabled = Color(0x59FFFFFF);
  static const Color textOnBrand = Color(0xFF070708);

  // Brand
  static const Color brandPrimary = Color(0xFF2FA36A);
  static const Color brandSecondary = Color(0xFF135C3A);
  static const Color brandTint = Color(0xFF0B2A1A);

  // States
  static const Color stateSuccess = Color(0xFF2FA36A);
  static const Color stateWarning = Color(0xFFE8A33D);
  static const Color stateError = Color(0xFFE5484D);
  static const Color recording = Color(0xFFE5484D);

  // Glow
  static const Color glowBrand = Color(0x402FA36A);
}

class AppOpacity {
  static const double surface = 0.5;
  static const double surfaceElevated = 1.0;
  static const double borderSubtle = 0.10;
  static const double textSecondary = 0.85;
  static const double textDisabled = 0.35;
  static const double grid = 0.04;
  static const double glow = 0.25;
}
