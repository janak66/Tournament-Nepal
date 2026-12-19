import 'package:flutter/material.dart';

/// Tournament Nepal esports color palette.
/// Inspired by premium dark esports aesthetics: black/deep navy surfaces,
/// neon red primary accent, gold prize indicators, and crisp white/grey text.
class AppColors {
  AppColors._();

  // Backgrounds & Surfaces
  static const Color background = Color(0xFF090A10);
  static const Color surface = Color(0xFF121521);
  static const Color surfaceElevated = Color(0xFF191D2E);
  static const Color surfaceHighlight = Color(0xFF22283E);
  static const Color border = Color(0xFF262C42);

  // Brand Accents
  static const Color neonRed = Color(0xFFFF2A4B);
  static const Color neonRedDark = Color(0xFFB8122E);
  static const Color gold = Color(0xFFFFC107);
  static const Color goldLight = Color(0xFFFFE066);
  static const Color goldDark = Color(0xFFD99B00);
  static const Color royalPurple = Color(0xFF7B2CBF);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9BA3B8);
  static const Color textMuted = Color(0xFF636B82);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Gradients
  static const LinearGradient primaryRedGradient = LinearGradient(
    colors: [Color(0xFFFF2A4B), Color(0xFFB8122E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFD54F), Color(0xFFFFA000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroBannerGradient = LinearGradient(
    colors: [Color(0xFF2D1047), Color(0xFF121521), Color(0xFF3A0C1E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF171B2B), Color(0xFF10131F)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
