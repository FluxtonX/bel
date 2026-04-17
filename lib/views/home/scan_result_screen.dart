import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_button.dart';
import '../widgets/brand_header.dart';
import 'home_reactor_screen.dart';

class ScanResultScreen extends StatelessWidget {
  final int bpm;
  final int hrv;
  final int stressLevel;
  final int energyLevel;
  final String status;

  const ScanResultScreen({
    super.key,
    required this.bpm,
    required this.hrv,
    required this.stressLevel,
    required this.energyLevel,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BrandHeader(fontSize: 40),
              const SizedBox(height: 12),
              Text(
                'The Human Operating System',
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white.withValues(alpha: 0.75), // Increased from 0.4
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 60),

              // Success Icon with Glow
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accentTeal, width: 2),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentTeal.withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.accentTeal,
                  size: 60,
                ),
              ),
              const SizedBox(height: 40),

              Text(
                'SCAN COMPLETE',
                style: AppFonts.headingHero.copyWith(
                  fontSize: 24,
                  letterSpacing: 4,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 48),

              // Metrics Panel
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: AppColors.panelElevated.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: AppColors.accentTeal.withValues(alpha: 0.15),
                  ),
                ),
                child: Column(
                  children: [
                    _buildResultRow(
                      Icons.favorite,
                      'Heart Rate (BPM)',
                      bpm.toString(),
                      AppColors.accentTeal,
                    ),
                    const Divider(color: Colors.white10, height: 40),
                    _buildResultRow(
                      Icons.bolt,
                      'Energy level',
                      '$energyLevel%',
                      Colors.orangeAccent,
                    ),
                    const Divider(color: Colors.white10, height: 40),
                    _buildResultRow(
                      Icons.psychology,
                      'Stress level',
                      '$stressLevel%',
                      stressLevel > 60 ? Colors.redAccent : Colors.greenAccent,
                    ),
                    const Divider(color: Colors.white10, height: 40),
                    _buildResultRow(
                      Icons.insights,
                      'System Status',
                      status,
                      Colors.white,
                      isSmallValue: true,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 60),

              CoreButton(
                text: 'RETURN TO DASHBOARD',
                width: double.infinity,
                height: 56,
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HomeReactorScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildResultRow(
    IconData icon,
    String label,
    String value,
    Color valueColor, {
    bool isSmallValue = false,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.accentTeal.withValues(alpha: 0.6),
          size: 28,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppFonts.bodySmall.copyWith(
                  color: Colors.white.withValues(alpha: 0.6), // Increased from ~0.38 (white38)
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppFonts.headingHero.copyWith(
                  fontSize: isSmallValue ? 20 : 32,
                  color: valueColor,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
