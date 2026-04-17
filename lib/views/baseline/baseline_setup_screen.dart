import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/baseline_tile.dart';
import 'baseline_quiz_screen.dart';

class BaselineSetupScreen extends StatelessWidget {
  const BaselineSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              '3.2 Baseline Setup',
              style: AppFonts.headingMedium.copyWith(
                color: AppColors.accentTeal.withValues(alpha: 0.6),
                fontSize: 14,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Select a Profile',
              style: AppFonts.headingHero.copyWith(
                fontSize: 32,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set your group for personalized assessment.',
              style: AppFonts.bodyRegular.copyWith(
                color: AppColors.textWhite.withValues(alpha: 0.7),
              ),
            ),

            const SizedBox(height: 48),

            // The Four Tiles (Rule: 3.2 Baseline Setup)
            BaselineTile(
              title: 'Kids',
              subtitle: '7 to 10 years old',
              onTap: () => _handleTileTap(context, 'Kids'),
            ),
            BaselineTile(
              title: 'Youth',
              subtitle: '11 to 14 years old',
              onTap: () => _handleTileTap(context, 'Youth'),
            ),
            BaselineTile(
              title: 'Teens',
              subtitle: '15 to 17 years old',
              onTap: () => _handleTileTap(context, 'Teens'),
            ),
            BaselineTile(
              title: 'Adult',
              subtitle: '18+ years old',
              onTap: () => _handleTileTap(context, 'Adult'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTileTap(BuildContext context, String quizType) {
    // Rule: Navigate to Baseline Quiz with parameter quizType
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BaselineQuizScreen(quizType: quizType),
      ),
    );
  }
}
