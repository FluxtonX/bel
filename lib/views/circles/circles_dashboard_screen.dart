import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../../controllers/circles/circle_controller.dart';
import '../../models/circles/circle_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/core_button.dart';

class CirclesDashboardScreen extends StatefulWidget {
  const CirclesDashboardScreen({super.key});

  @override
  State<CirclesDashboardScreen> createState() => _CirclesDashboardScreenState();
}

class _CirclesDashboardScreenState extends State<CirclesDashboardScreen> {
  final CircleController _controller = CircleController();
  String _activeTab = 'family'; // 'family' or 'partner'
  final String _currentUid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Text(
              'My Circles',
              style: AppFonts.headingHero.copyWith(fontSize: 32),
            ),
            const SizedBox(height: 32),

            Row(
              children: [
                Expanded(child: _buildTabButton('Family', 'family')),
                const SizedBox(width: 12),
                Expanded(child: _buildTabButton('Partner', 'partner')),
              ],
            ),

            // MEMBERS LIST
            Expanded(
              child: StreamBuilder<List<CircleModel>>(
                stream: _controller.myCirclesStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentTeal,
                      ),
                    );
                  }

                  final circles = snapshot.data ?? [];
                  // Filter circles by active tab and find members (excluding self)
                  final activeCircles = circles
                      .where((c) => c.circleType == _activeTab)
                      .toList();

                  List<String> memberUids = [];
                  for (var c in activeCircles) {
                    memberUids.addAll(
                      c.memberUids.where((id) => id != _currentUid),
                    );
                  }
                  memberUids = memberUids.toSet().toList(); // Remove duplicates

                  if (memberUids.isEmpty) {
                    return _buildEmptyState();
                  }

                  return _buildMembersGrid(memberUids);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String label, String type) {
    bool isActive = _activeTab == type;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = type),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFF070B0C)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive
                ? AppColors.accentTeal
                : Colors.white.withValues(alpha: 0.1),
            width: isActive ? 1.5 : 1.0,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppColors.accentTeal.withValues(alpha: 0.4),
                    blurRadius: 25,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label.toUpperCase(),
            style: AppFonts.headingSemiBold.copyWith(
              fontSize: 14,
              color: isActive ? Colors.white : Colors.white60, // Increased from white38
              letterSpacing: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.group_outlined,
            color: Colors.white.withValues(alpha: 0.1),
            size: 80,
          ),
          const SizedBox(height: 20),
          Text(
            'No members yet',
            style: AppFonts.headingMedium.copyWith(color: Colors.white24),
          ),
          const SizedBox(height: 8),
          Text(
            'Click the + button to invite someone',
            style: AppFonts.bodyRegular.copyWith(color: Colors.white12),
          ),
        ],
      ),
    );
  }

  // Find which circle contains this member to get circleId
  Future<String?> _getCircleIdForMember(String memberUid) async {
    final circles = await _controller.myCirclesStream.first;
    for (var c in circles) {
      if (c.memberUids.contains(memberUid) && c.circleType == _activeTab) {
        return c.id;
      }
    }
    return null;
  }

  void _showError(String message) {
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
              color: AppColors.accentTeal.withValues(alpha: 0.38),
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
                    color: AppColors.accentTeal.withValues(alpha: 0.22),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.info_outline_rounded,
                  color: AppColors.accentTeal,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppFonts.bodyRegular.copyWith(
                  color: Colors.white,
                  height: 1.5,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 32),
              CoreButton(
                text: 'CANCEL',
                width: double.infinity,
                height: 50,
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPermissionSettings(Map<String, dynamic> member) async {
    try {
      final String? circleId = await _getCircleIdForMember(member['uid']);
      if (circleId == null) {
        _showError("Circle not found for this member.");
        return;
      }

      // Fetch all links for this circle to find the one between current user and member
      final linkQuery = await FirebaseFirestore.instance
          .collection('circleLinks')
          .where('circleId', isEqualTo: circleId)
          .get();

      if (linkQuery.docs.isEmpty) {
        _showError("No connection data found in this circle.");
        return;
      }

      // Find the specific link between me and this member
      final linkDoc = linkQuery.docs.cast<QueryDocumentSnapshot<Map<String, dynamic>>?>().firstWhere(
        (doc) {
          if (doc == null) return false;
          final data = doc.data();
          final String uA = data['uidA'] ?? '';
          final String uB = data['uidB'] ?? '';
          return (uA == _currentUid && uB == member['uid']) ||
                 (uA == member['uid'] && uB == _currentUid);
        },
        orElse: () => null,
      );

      if (linkDoc == null) {
        _showError("Connection link missing between you and ${member['firstName']}.");
        return;
      }

      final linkData = linkDoc.data();
      bool currentVal = false;
      if (linkData['uidA'] == _currentUid) {
        currentVal = linkData['permissionsAtoB']?['shareDashboard'] ?? false;
      } else {
        currentVal = linkData['permissionsBtoA']?['shareDashboard'] ?? false;
      }

      if (!mounted) return;

      // Now show the sheet
      showModalBottomSheet(
        context: context,
        backgroundColor: const Color(0xFF0A0F11),
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        builder: (context) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              return Padding(
                padding: EdgeInsets.only(
                  left: 32.0, 
                  right: 32.0, 
                  top: 32.0, 
                  bottom: MediaQuery.of(context).viewInsets.bottom + 40
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text(
                      'SHARING PERMISSIONS',
                      style: AppFonts.headingSemiBold.copyWith(
                        fontSize: 12,
                        letterSpacing: 2,
                        color: AppColors.accentTeal,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Share status with ${member['firstName']}?',
                      style: AppFonts.headingMedium.copyWith(fontSize: 20),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Enable this to let ${member['firstName']} see your heart rate zone and scan history on their main screen.',
                      style: AppFonts.bodySmall.copyWith(
                        color: Colors.white.withValues(alpha: 0.6),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.accentTeal.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.accentTeal.withValues(alpha: 0.15),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Share My Dashboard',
                                style: AppFonts.bodyRegular.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                currentVal ? 'LIVE DATA SHARING ON' : 'SHARING IS OFF',
                                style: AppFonts.bodySmall.copyWith(
                                  fontSize: 10,
                                  color: currentVal ? AppColors.accentTeal : Colors.white24,
                                ),
                              ),
                            ],
                          ),
                          Switch(
                            value: currentVal,
                            activeColor: AppColors.accentTeal,
                            onChanged: (bool value) async {
                              setModalState(() => currentVal = value);
                              await _controller.updatePermission(
                                circleId: circleId,
                                targetMemberUid: member['uid'],
                                permissionKey: 'shareDashboard',
                                value: value,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      debugPrint("Settings error: $e");
      if (mounted) {
        _showError("Unable to open settings: $e");
      }
    }
  }

  Widget _buildMembersGrid(List<String> uids) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _controller.getMemberDetails(uids),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox();
        final members = snapshot.data!;

        return ListView.separated(
          padding: const EdgeInsets.only(top: 24, bottom: 40),
          itemCount: members.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final member = members[index];
            return _buildMemberCard(member);
          },
        );
      },
    );
  }

  Widget _buildMemberCard(Map<String, dynamic> member) {
    int zoneId = member['currentZoneId'] ?? 1;
    Color zoneColor;
    String statusLabel;

    switch (zoneId) {
      case 1:
        zoneColor = AppColors.accentTeal;
        statusLabel = 'REGULATED';
        break;
      case 2:
        zoneColor = AppColors.accentTeal.withValues(alpha: 0.7);
        statusLabel = 'OPTIMAL';
        break;
      case 3:
        zoneColor = Colors.orangeAccent;
        statusLabel = 'STEADY';
        break;
      case 4:
        zoneColor = Colors.redAccent.withValues(alpha: 0.8);
        statusLabel = 'DRIFTING';
        break;
      default:
        zoneColor = Colors.redAccent;
        statusLabel = 'STRAINED';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: zoneColor.withValues(alpha: 0.25),
          width: 1.5,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            zoneColor.withValues(alpha: 0.08),
            Colors.transparent,
          ],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Member Avatar with Zone Border - Larger and cleaner
              Container(
                width: 72,
                height: 72,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: zoneColor.withValues(alpha: 0.6),
                    width: 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: zoneColor.withValues(alpha: 0.15),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: const CircleAvatar(
                  backgroundImage: NetworkImage('https://i.pravatar.cc/150'),
                  backgroundColor: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(width: 24),
              // Name and Status
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member['firstName'],
                      style: AppFonts.headingSemiBold.copyWith(
                        fontSize: 22, // Size increased
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: zoneColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: zoneColor,
                                blurRadius: 8,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            statusLabel,
                            style: AppFonts.bodySmall.copyWith(
                              color: zoneColor.withValues(alpha: 0.9),
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Zone Badge moved slightly
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: zoneColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: zoneColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  'ZONE $zoneId',
                  style: TextStyle(
                    color: zoneColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Actions Area - Full width button for sharing
          CoreButton(
            text: 'MANAGE SHARING PERMISSIONS',
            width: double.infinity,
            height: 48,
            fontSize: 12,
            letterSpacing: 1,
            onTap: () => _showPermissionSettings(member),
          ),
        ],
      ),
    );
  }
}
