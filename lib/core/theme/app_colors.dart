import 'package:flutter/material.dart';

/// App color palette following the Tadoba Forest Guardian brand identity
class AppColors {
  AppColors._();

  // Primary Colors
  static const Color forestGreen = Color(0xFF1B5E20);
  static const Color wildlifeOrange = Color(0xFFFF6D00);
  static const Color alertRed = Color(0xFFC62828);

  // Secondary Palette
  static const Color natureLightGreen = Color(0xFF4CAF50);
  static const Color earthBrown = Color(0xFF5D4037);
  static const Color skyBlue = Color(0xFF1976D2);

  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFF9800);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1976D2);

  // Alert Severity Levels
  static const Color severityLow = Color(0xFF4CAF50);
  static const Color severityMedium = Color(0xFFFF9800);
  static const Color severityHigh = Color(0xFFFF6D00);
  static const Color severityCritical = Color(0xFF9C27B0);

  // Camera Status Colors
  static const Color cameraActive = Color(0xFF4CAF50);
  static const Color cameraOffline = Color(0xFFC62828);
  static const Color cameraMaintenance = Color(0xFFFF9800);

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // Gradient Colors
  static const LinearGradient forestGradient = LinearGradient(
    colors: [forestGreen, natureLightGreen],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient alertGradient = LinearGradient(
    colors: [alertRed, wildlifeOrange],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient skyGradient = LinearGradient(
    colors: [skyBlue, Color(0xFF64B5F6)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Opacity variants
  static Color forestGreenLight = forestGreen.withOpacity(0.1);
  static Color wildlifeOrangeLight = wildlifeOrange.withOpacity(0.1);
  static Color alertRedLight = alertRed.withOpacity(0.1);
}
