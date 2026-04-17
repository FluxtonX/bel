import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../../controllers/profile/profile_controller.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_button.dart';
import '../../controllers/auth/auth_controller.dart';
import '../baseline/baseline_setup_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ProfileController _controller = ProfileController();

  @override
  void initState() {
    super.initState();
    _controller.fetchUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          if (_controller.isLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accentTeal),
            );
          }

          final user = _controller.user;
          if (user == null) {
            return const Center(
              child: Text(
                "Unable to load profile",
                style: TextStyle(color: Colors.white70, fontSize: 16),
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                // 1. Identity Header (More Prominent)
                _buildProminentHeader(user),
                const SizedBox(height: 32),

                // 2. Baseline Status (Hero Style)
                _buildSectionHeader('BASELINE CALIBRATION'),
                const SizedBox(height: 16),
                _buildHeroStatsCard(user),
                const SizedBox(height: 32),

                // 3. Regulation Section (Vertical for better detail)
                _buildSectionHeader('REGULATION PROFILE'),
                const SizedBox(height: 16),
                _buildRegulationList(user),
                const SizedBox(height: 32),

                // 4. Retake Eligibility (Bold & Clear)
                _buildRetakeHeroCard(),
                const SizedBox(height: 32),

                // 5. Logout Button (Clean & Explicit)
                _buildLogoutButton(),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        title,
        style: AppFonts.bodySmall.copyWith(
          color: Colors.white.withValues(alpha: 0.65), // Increased from 0.4
          letterSpacing: 2.2,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildProminentHeader(dynamic user) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Row(
        children: [
          // Large Avatar
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.accentTeal, width: 2),
              image: const DecorationImage(
                image: NetworkImage('https://i.pravatar.cc/150?u=mark'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 20),
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.firstName,
                  style: AppFonts.headingHero.copyWith(
                    fontSize: 32,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                _buildLargerTag(user.baselineQuizType),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLargerTag(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: Colors.white.withValues(alpha: 0.8), // Increased from 0.6
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildHeroStatsCard(dynamic user) {
    String dateStr = user.baselineCompletedAt != null
        ? DateFormat('MMMM dd, yyyy').format(user.baselineCompletedAt!.toDate())
        : 'Not Completed';

    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.accentTeal.withValues(alpha: 0.12),
            AppColors.accentTeal.withValues(alpha: 0.04),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.accentTeal.withValues(alpha: 0.15)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBigHeroStat('ZONE ID', user.currentZoneId.toString()),
              Container(
                width: 1,
                height: 50,
                color: AppColors.accentTeal.withValues(alpha: 0.1),
              ),
              _buildBigHeroStat(
                'BSS SCORE',
                ((user.baselineBSS ?? 0.0) * 100).toStringAsFixed(0),
              ),
            ],
          ),
          const SizedBox(height: 30),
          Divider(color: AppColors.accentTeal.withValues(alpha: 0.08)),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.verified_user_outlined,
                color: AppColors.accentTeal,
                size: 18,
              ),
              const SizedBox(width: 10),
              Text(
                'Baseline active since $dateStr',
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white.withValues(alpha: 0.75), // Increased from 0.5
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBigHeroStat(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white60, // Increased from white38
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppFonts.headingHero.copyWith(
            fontSize: 44,
            color: Colors.white,
            letterSpacing: -1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildRegulationList(dynamic user) {
    return Column(
      children: [
        _buildRegulationCard('PRIMARY', user.primaryRegChannel, true),
        const SizedBox(height: 16),
        _buildRegulationCard('SECONDARY', user.secondaryRegChannel, false),
      ],
    );
  }

  Widget _buildRegulationCard(String type, String name, bool isPrimary) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isPrimary
            ? AppColors.accentTeal.withValues(alpha: 0.06)
            : Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isPrimary
              ? AppColors.accentTeal.withValues(alpha: 0.2)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isPrimary
                  ? AppColors.accentTeal.withValues(alpha: 0.1)
                  : Colors.white.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isPrimary ? Icons.bolt_rounded : Icons.layers_rounded,
              color: isPrimary ? AppColors.accentTeal : Colors.white30,
              size: 24,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$type CHANNEL',
                  style: TextStyle(
                    color: isPrimary ? AppColors.accentTeal : Colors.white60, // Increased from white38
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  name.isEmpty ? 'NOT ANALYZED' : name,
                  style: AppFonts.headingSemiBold.copyWith(
                    fontSize: 20,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                Text(
                  _controller.getChannelDescription(name),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7), // Increased from 0.45
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRetakeHeroCard() {
    bool available = _controller.isRetakeAvailable;
    int days = _controller.daysUntilRetake;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: available
            ? AppColors.accentTeal.withValues(alpha: 0.08)
            : Colors.black38,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: available
              ? AppColors.accentTeal.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.06),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                available ? Icons.auto_awesome : Icons.lock_clock_outlined,
                color: available ? AppColors.accentTeal : Colors.white24,
                size: 24,
              ),
              const SizedBox(width: 14),
              Text(
                'RETUNE BASELINE',
                style: TextStyle(
                  color: available ? Colors.white : Colors.white60, // Increased from white38
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            available
                ? 'Your system is ready for a precision re-calibration. Start your 90-day cycle now.'
                : 'Calibration is locked for rhythm stability. The next window opens in $days days.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.75), // Increased from 0.5
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          CoreButton(
            text: available
                ? 'START RE-CALIBRATION'
                : '$days DAYS UNTIL UNLOCK',
            width: double.infinity,
            height: 60,
            fontSize: 16,
            letterSpacing: 2,
            showGlow: available,
            onTap: available
                ? () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const BaselineSetupScreen(),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.8),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 40),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: const Color(0xFF070B0C),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.redAccent.withValues(alpha: 0.38),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.redAccent.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.logout_rounded,
                  color: Colors.redAccent,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Are you sure you want to logout?',
                textAlign: TextAlign.center,
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white,
                  height: 1.5,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 50,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Text(
                          'CANCEL',
                          style: AppFonts.bodySmall.copyWith(
                            color: Colors.white60,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CoreButton(
                      text: 'LOGOUT',
                      height: 50,
                      onTap: () {
                        Navigator.pop(context); // Close dialog
                        AuthController().logout(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.redAccent.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.15)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _showLogoutConfirmation,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.logout_rounded,
                    color: Colors.redAccent, size: 20),
                const SizedBox(width: 12),
                Text(
                  'LOGOUT ACCOUNT',
                  style: AppFonts.bodyRegular.copyWith(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
