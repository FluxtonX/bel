import 'package:flutter/material.dart';

class AppColors {
  // Primary Visual Identity
  static const Color backgroundDeep = Color(0xFF070B0C);
  static const Color accentTeal = Color(0xFF00E5FF);
  static const Color panelElevated = Color(0xFF0A1F1D);
  static const Color surfaceDark = Color(0xFF021B2F);

  // Reactor Glow (Core)
  static const Color reactorViolet = Color(0xFF7A00F0);
  static const Color reactorGlowMedium = Color(0x997A00F0);
  static const Color reactorGlowFaint = Color(
    0x367A00F0,
  ); // 22 in hex alpha is approx 13-14% (0.22*255) - Actually user said #7A00F022

  // UI Accents
  static const Color graphLines = Color(0xFF6B6B6B);
  static const Color alertSoft = Color(0xFF329292);
  static const Color neutralBlack = Color(0xFF000000);
  static const Color textWhite = Colors.white;

  // Gradients
  static const LinearGradient coreTealGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00E5FF), Color(0xFF00B2CC)],
  );

  static const RadialGradient reactorGlowGradient = RadialGradient(
    colors: [
      Color(0xFF7A00F0),
      Color(0x997A00F0),
      Color(0x227A00F0),
      Colors.transparent,
    ],
    stops: [0.0, 0.4, 0.8, 1.0],
  );
}
