import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class MiniStatusRing extends StatelessWidget {
  final String label;
  final double percentage; // 0.0 to 1.0
  final bool isActive;

  const MiniStatusRing({
    super.key,
    required this.label,
    required this.percentage,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer soft glow
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accentTeal.withValues(alpha: isActive ? 0.1 : 0.0),
                    blurRadius: 10,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
            // The Progress Ring
            SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                value: percentage,
                strokeWidth: 2.5,
                backgroundColor: Colors.white.withValues(alpha: 0.05),
                valueColor: AlwaysStoppedAnimation<Color>(
                  isActive ? AppColors.accentTeal.withValues(alpha: 0.9) : Colors.white24,
                ),
              ),
            ),
            // Inner Circle with percentage text or dot
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.2),
              ),
              child: Center(
                child: Text(
                  '${(percentage * 100).toInt()}',
                  style: AppFonts.bodySmall.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isActive ? Colors.white : Colors.white24,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          label.toUpperCase(),
          style: AppFonts.bodySmall.copyWith(
            fontSize: 9,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w600,
            color: isActive ? Colors.white70 : Colors.white24,
          ),
        ),
      ],
    );
  }
}
