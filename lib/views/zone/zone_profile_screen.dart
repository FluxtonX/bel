import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_reactor.dart';
import '../widgets/core_button.dart';
import '../../models/zone/zone_content.dart';
import '../home/home_reactor_screen.dart';

class ZoneProfileScreen extends StatelessWidget {
  final int zoneId;
  final String primaryRegChannel;

  const ZoneProfileScreen({
    super.key,
    required this.zoneId,
    this.primaryRegChannel = "Vagal Response",
  });

  @override
  Widget build(BuildContext context) {
    final zone = ZoneContent.zones.firstWhere((z) => z.id == zoneId);

    return BackgroundWrapper(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.arrow_back,
                    color: AppColors.accentTeal,
                  ),
                ),
                Text(
                  'Zone Profile',
                  style: AppFonts.headingMedium.copyWith(
                    color: AppColors.accentTeal,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Render Reactor in zone mode
            // Render Reactor in zone mode
            CoreReactor(
              size: 220,
              statusText: zone.name.split(':').first,
              crs: zoneId == 1
                  ? 95
                  : (zoneId == 2
                        ? 78
                        : (zoneId == 3 ? 62 : (zoneId == 4 ? 48 : 30))),
              isAlert: zone.id >= 4,
            ),

            const SizedBox(height: 20),

            // Show 4 static messages
            _buildStaticMessages(zone),

            const SizedBox(height: 20),

            // Assist Action list
            _buildAssistActionList(),

            const SizedBox(height: 20),

            // Rule 3.5.5: Continue to Home
            CoreButton(
              text: 'CONTINUE TO HOME',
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
    );
  }

  Widget _buildStaticMessages(ZoneContent zone) {
    return Column(
      children: zone.messages
          .map(
            (msg) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.accentTeal,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(msg, style: AppFonts.bodyRegular)),
                  ],
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildAssistActionList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assist Actions ($primaryRegChannel)',
          style: AppFonts.headingMedium.copyWith(color: AppColors.accentTeal),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.accentTeal.withValues(alpha: 0.1),
            ),
          ),
          child: const Column(
            children: [
              _AssistActionItem(
                title: "Rhythmic Breathing Phase",
                icon: Icons.air,
              ),
              Divider(color: Colors.white24),
              _AssistActionItem(
                title: "Peripheral Vision Soften",
                icon: Icons.visibility_outlined,
              ),
              Divider(color: Colors.white24),
              _AssistActionItem(
                title: "System Calming Protocols",
                icon: Icons.bolt,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AssistActionItem extends StatelessWidget {
  final String title;
  final IconData icon;
  const _AssistActionItem({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white70, size: 20),
              const SizedBox(width: 12),
              Text(title, style: AppFonts.bodyRegular),
            ],
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 14),
        ],
      ),
    );
  }
}
