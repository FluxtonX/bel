import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class BrandHeader extends StatelessWidget {
  final double fontSize;
  final double letterSpacing;

  const BrandHeader({super.key, this.fontSize = 32, this.letterSpacing = 4});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // BELˣROS with superscript 'x' using a handwritten style
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: GoogleFonts.caveat(
              fontSize:
                  fontSize *
                  1.4, // Increased size to compensate for handwritten font scale
              height: 1.1,
              letterSpacing: 2,
              color: AppColors.accentTeal,
              fontWeight: FontWeight.bold,
              shadows: [
                Shadow(
                  color: AppColors.accentTeal.withValues(
                    alpha: 0.22,
                  ), // Reduced from 0.3
                  blurRadius: 15,
                ),
              ],
            ),
            children: [
              const TextSpan(text: 'BEL'),
              WidgetSpan(
                alignment:
                    PlaceholderAlignment.top, // Start positioning from the top
                child: Transform.translate(
                  offset: Offset(0, (fontSize * 0.1)), // Fine-tune position
                  child: Text(
                    'x',
                    style: GoogleFonts.caveat(
                      fontSize: fontSize * 0.7,
                      color: AppColors.accentTeal,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ),
              const TextSpan(text: 'ROS'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Readiness Architecture',
          style: AppFonts.bodySmall.copyWith(
            fontSize: fontSize * 0.35, // Scales with the main header
            color: AppColors.accentTeal,
            letterSpacing: letterSpacing, // Matches the header's spacing feel
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
