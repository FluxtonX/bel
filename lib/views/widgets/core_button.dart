import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class CoreButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap;
  final bool isLoading;
  final double? width;
  final double? height;
  final bool showGlow;
  final IconData? icon;
  final double? fontSize;
  final double? letterSpacing;
  final EdgeInsetsGeometry? padding;

  const CoreButton({
    super.key,
    required this.text,
    this.onTap,
    this.isLoading = false,
    this.width,
    this.height,
    this.showGlow = true,
    this.icon,
    this.fontSize,
    this.letterSpacing,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final bool effectiveGlow = showGlow && onTap != null && !isLoading;

    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: width,
        height: height,
        padding: padding,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: const Color(0xFF070B0C),
          borderRadius: BorderRadius.circular(
            height != null ? height! / 2 : 30,
          ),
          border: Border.all(
            color: (onTap == null && !isLoading)
                ? Colors.white.withValues(alpha: 0.1) // Disabled state
                : AppColors.accentTeal.withValues(
                    alpha: 0.6,
                  ), // Reduced from 0.8
            width: 1.5,
          ),
          boxShadow: effectiveGlow
              ? [
                  BoxShadow(
                    color: AppColors.accentTeal.withValues(
                      alpha: 0.3,
                    ), // Reduced from 0.4 previously
                    blurRadius: 20, // Reduced from 25 to prevent overlap
                    spreadRadius: 1.3, // Reduced from 2
                  ),
                ]
              : [],
        ),
        child: isLoading
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: AppColors.accentTeal,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Colors.white, size: 24),
                    const SizedBox(width: 12),
                  ],
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: AppFonts.bodyRegular.copyWith(
                      color: (onTap == null)
                          ? Colors.white.withValues(alpha: 0.3)
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: fontSize ?? 16,
                      letterSpacing: letterSpacing ?? 1.2,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
