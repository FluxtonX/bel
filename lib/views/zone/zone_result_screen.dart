import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_button.dart';
import '../../models/zone/zone_content.dart';
import 'zone_profile_screen.dart';
import '../home/home_reactor_screen.dart';
import '../widgets/brand_header.dart';

class ZoneResultScreen extends StatelessWidget {
  final int zoneId;
  final String firstName;
  final String primaryRegChannel;

  const ZoneResultScreen({
    super.key,
    this.zoneId = 1,
    this.firstName = "Guest",
    this.primaryRegChannel = "Vagal Response",
  });

  @override
  Widget build(BuildContext context) {
    final zone = ZoneContent.zones.firstWhere((z) => z.id == zoneId);

    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: BrandHeader()),
              const SizedBox(height: 32),
              // Welcome Text
              Text(
                'Assessment Complete',
                style: AppFonts.bodySmall.copyWith(
                  color: AppColors.accentTeal.withValues(alpha: 0.6),
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Hello, $firstName',
                style: AppFonts.headingMedium.copyWith(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 40),

              // Zone Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      zone.themeColor.withValues(alpha: 0.15),
                      zone.themeColor.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: zone.themeColor.withValues(alpha: 0.2),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          zone.label.toUpperCase(),
                          style: AppFonts.bodySmall.copyWith(
                            color: zone.themeColor,
                            letterSpacing: 2.0,
                            fontWeight: FontWeight.w900,
                            fontSize: 14,
                          ),
                        ),
                        Icon(
                          Icons.radar,
                          color: zone.themeColor.withValues(alpha: 0.5),
                          size: 24,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      zone.name,
                      style: AppFonts.headingHero.copyWith(
                        fontSize: 48,
                        color: Colors.white,
                        height: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      zone.shortLine,
                      style: AppFonts.headingMedium.copyWith(
                        color: Colors.white70,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Divider(color: zone.themeColor.withValues(alpha: 0.1)),
                    const SizedBox(height: 24),
                    Text(
                      zone.detail,
                      style: AppFonts.bodyRegular.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                        height: 1.6,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Regulation Channel Section
              _buildChannelHighlight(zone),

              const SizedBox(height: 48),

              // Action Buttons
              _buildButton(
                context,
                'VIEW ZONE PROFILE',
                icon: Icons.person_outline,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ZoneProfileScreen(
                        zoneId: zoneId,
                        primaryRegChannel: primaryRegChannel,
                      ),
                    ),
                  );
                },
                isPrimary: true,
              ),
              const SizedBox(height: 16),
              _buildButton(
                context,
                'BACK TO HOME',
                icon: Icons.home_outlined,
                onTap: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const HomeReactorScreen(),
                    ),
                    (route) => false,
                  );
                },
                isPrimary: false,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChannelHighlight(ZoneContent zone) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.accentTeal.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bolt,
              color: AppColors.accentTeal,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PRIMARY REGULATION CHANNEL',
                  style: AppFonts.bodySmall.copyWith(
                    color: Colors.white38,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  primaryRegChannel,
                  style: AppFonts.headingSemiBold.copyWith(
                    color: AppColors.accentTeal,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButton(
    BuildContext context,
    String text, {
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return CoreButton(
      text: text,
      icon: icon,
      onTap: onTap,
      width: double.infinity, // Original value
      height: 58, // Original value
      showGlow: isPrimary,
      fontSize: 14,
      letterSpacing: 1.5, // Original value
    );
  }
}
