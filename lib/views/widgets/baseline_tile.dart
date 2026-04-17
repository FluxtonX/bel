import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class BaselineTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const BaselineTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppColors.panelElevated.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.accentTeal.withValues(alpha: 0.15),
            width: 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Colors.white.withValues(alpha: 0.05), Colors.transparent],
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppFonts.headingMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle.isNotEmpty)
                  Text(
                    subtitle,
                    style: AppFonts.bodyRegular.copyWith(
                      fontSize: 14,
                      color: AppColors.textWhite.withValues(alpha: 0.6),
                    ),
                  ),
              ],
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.accentTeal.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
