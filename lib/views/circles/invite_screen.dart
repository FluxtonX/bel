import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_button.dart';
import '../../controllers/circles/circle_controller.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:share_plus/share_plus.dart';
import '../widgets/brand_header.dart';

class InviteScreen extends StatefulWidget {
  const InviteScreen({super.key});

  @override
  State<InviteScreen> createState() => _InviteScreenState();
}

class _InviteScreenState extends State<InviteScreen> {
  final CircleController _circleController = CircleController();
  String _selectedType = 'family'; // Default circle type
  String _firstName = "User";

  @override
  void initState() {
    super.initState();
    _loadUserName();
  }

  Future<void> _loadUserName() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();
      if (mounted) {
        setState(() {
          _firstName = doc.data()?['firstName'] ?? "User";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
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
              Text(
                'Hello $_firstName,',
                style: AppFonts.headingHero.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 8),
              Text(
                'Expand your circle to share alerts and support.',
                style: AppFonts.bodyRegular.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: 40),

              // 1. SELECT CIRCLE TYPE
              _buildSectionHeader('SELECT CIRCLE TYPE'),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _buildTypeToggle(
                      label: 'Family',
                      type: 'family',
                      icon: Icons.groups_rounded,
                      subtitle: 'Up to 8 members',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTypeToggle(
                      label: 'Partner',
                      type: 'partner',
                      icon: Icons.favorite_rounded,
                      subtitle: '2 members max',
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 60),

              // 2. INVITE LINK AREA
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.link_rounded,
                      color: AppColors.accentTeal,
                      size: 64,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Share an invite link with your ${_selectedType == 'family' ? 'Family' : 'Partner'}',
                      style: AppFonts.bodyRegular.copyWith(
                        color: Colors.white60,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 60),

                    // COPY LINK BUTTON
                    ListenableBuilder(
                      listenable: _circleController,
                      builder: (context, _) {
                        return CoreButton(
                          text: 'SHARE INVITE LINK',
                          width: double.infinity,
                          height: 60,
                          fontSize: 16,
                          letterSpacing: 2,
                          isLoading: _circleController.isLoading,
                          onTap: () async {
                            // 1. Check Limits & Get Circle ID
                            final result = await _circleController
                                .getOrCreateCircleForInvite(
                                  '$_firstName\'s ${_selectedType == 'family' ? 'Family' : 'Partner'} Team',
                                  _selectedType,
                                );

                            if (result.containsKey('error') && mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(result['error']),
                                  backgroundColor: Colors.redAccent,
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                              return;
                            }

                            final String? cId = result['circleId'];

                            if (cId != null) {
                              String? code = await _circleController
                                  .generateInviteCode(cId);
                              if (code != null) {
                                // 2. Generate Link String
                                final String inviteLink =
                                    'https://slayapp.com/join/$code';

                                // 3. Share via OS Native Share Sheet
                                try {
                                  await Share.share(
                                    'Join my $_selectedType circle on BEL App. Click the link to accept my invite:\n$inviteLink',
                                  );
                                } catch (e) {
                                  debugPrint("Share error: $e");
                                  // Fallback: Copy to clipboard if native share fails (e.g., on Windows/Emulator)
                                  await Clipboard.setData(
                                    ClipboardData(text: inviteLink),
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Link copied to clipboard!\n$inviteLink',
                                        ),
                                        backgroundColor: AppColors.accentTeal,
                                        duration: const Duration(seconds: 4),
                                      ),
                                    );
                                  }
                                }
                              }
                            }
                          },
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppFonts.bodySmall.copyWith(
        color: Colors.white60, // Increased from white38
        letterSpacing: 2,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildTypeToggle({
    required String label,
    required String type,
    required IconData icon,
    required String subtitle,
  }) {
    bool isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentTeal.withValues(alpha: 0.1)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected
                ? AppColors.accentTeal
                : Colors.white.withValues(alpha: 0.1),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.accentTeal : Colors.white24,
              size: 32,
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: AppFonts.headingSemiBold.copyWith(
                fontSize: 18,
                color: isSelected
                    ? Colors.white
                    : Colors.white60, // Increased from white38
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isSelected
                    ? AppColors.accentTeal.withValues(alpha: 0.7)
                    : Colors.white.withValues(
                        alpha: 0.5,
                      ), // Increased from white24 (0.24)
              ),
            ),
          ],
        ),
      ),
    );
  }
}
