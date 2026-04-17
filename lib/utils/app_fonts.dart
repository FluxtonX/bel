import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppFonts {
  // Main Font Family
  static String? get fontFamily => GoogleFonts.inter().fontFamily;

  // Heading Styles
  static TextStyle headingHero = GoogleFonts.inter(
    fontSize: 52,
    fontWeight: FontWeight.bold,
    color: AppColors.accentTeal,
    letterSpacing: 4,
  );

  static TextStyle headingMedium = GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    color: AppColors.textWhite,
    letterSpacing: 1.2,
  );

  static TextStyle headingSemiBold = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.neutralBlack,
    letterSpacing: 1.5,
  );

  // Body Styles
  static TextStyle bodyRegular = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textWhite.withValues(alpha: 0.85), // Increased from 0.7
  );

  static TextStyle bodySmall = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w300,
    color: AppColors.textWhite.withValues(alpha: 0.75), // Increased from 0.5
  );

  // Input Styles
  static TextStyle inputHint = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: Colors.white.withValues(alpha: 0.3),
  );

  static TextStyle inputText = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: Colors.white,
  );
}
