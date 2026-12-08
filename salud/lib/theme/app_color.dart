import 'package:flutter/material.dart';

/// Colors sampled from the Diary design.
class AppColors {
  AppColors._();

  static const teal = Color(0xFF65D7BE);
  static const background = Color(0xFFF2F2F7);
  static const card = Colors.white;
  static const ink = Color(0xFF111114);
  static const secondaryText = Color(0xFF8E8E93);
  static const divider = Color(0xFFE5E5EA);
  static const ringTrack = Color(0xFFD9D9D9);

  static const orange = Color(0xFFFF9500);
  static const orangeSoft = Color(0xFFFFEBDC);
  static const green = Color(0xFF34C759);
  static const greenSoft = Color(0xFFD8F4E0);

  /// Foreground / background for a health-score band
  /// (Poor 0–39, Fair 40–59, Good 60–79, Excellent 80–100).
  static ({Color fg, Color bg}) band(String band) {
    switch (band) {
      case 'Excellent':
        return (fg: const Color(0xFF34C759), bg: const Color(0xFFD8F4E0));
      case 'Good':
        return (fg: const Color(0xFF8CC63F), bg: const Color(0xFFE3F4D2));
      case 'Fair':
        return (fg: const Color(0xFFFF9F0A), bg: const Color(0xFFFFEFD3));
      default: // Poor
        return (fg: const Color(0xFFFF3B30), bg: const Color(0xFFFFDFE1));
    }
  }
}
