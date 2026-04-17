import 'dart:ui';
import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/core_button.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_reactor.dart';
import '../profile/profile_screen.dart';
import '../circles/invite_screen.dart';
import '../circles/circles_dashboard_screen.dart';
import 'assist_screen.dart'; // Added import
import 'scan_instructions_screen.dart';
import '../../controllers/profile/profile_controller.dart';
import '../../controllers/notifications/zone_monitor_service.dart';
import '../../controllers/circles/contact_dashboard_controller.dart';
import '../widgets/brand_header.dart';
import '../widgets/contact_card.dart';
import '../widgets/mini_status_ring.dart';
import '../widgets/diagnostic_panel_card.dart';
import '../../controllers/reactor/reactor_controller.dart';

class HomeReactorScreen extends StatefulWidget {
  const HomeReactorScreen({super.key});

  @override
  State<HomeReactorScreen> createState() => _HomeReactorScreenState();
}

class _HomeReactorScreenState extends State<HomeReactorScreen> {
  int _currentIndex = 0;
  final ProfileController _profileController = ProfileController();
  final ContactDashboardController _contactController =
      ContactDashboardController();
  final ReactorController _reactorController = ReactorController();

  @override
  void initState() {
    super.initState();
    _profileController.fetchUserProfile();
    // Fetch real health data and update reactor
    _reactorController.syncReactor();
    // Start notification monitoring when reaching Home Screen
    ZoneMonitorService.startMonitoring();
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        // IndexedStack use karne se screen transition smooth hoti hai aur state save rehti hai
        body: SafeArea(
          child: IndexedStack(
            index: _currentIndex,
            children: [
              _buildHomeContent(), // Index 0
              //   const _PlaceholderScreen(title: 'Rose Search'),
              Center(child: const Text('Rose screen')), // Index 1
              const InviteScreen(), // Index 2 (+)
              const CirclesDashboardScreen(), // Index 3 (Circles)
              const ProfileScreen(), // Index 4 (Profile)
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomNavbar(),
      ),
    );
  }

  // --- 1. MAIN HOME CONTENT (REACTOR) ---
  Widget _buildHomeContent() {
    return ListenableBuilder(
      listenable: _profileController,
      builder: (context, _) {
        return ListenableBuilder(
          listenable: _reactorController,
          builder: (context, _) {
            if (_profileController.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.accentTeal),
              );
            }

            final user = _profileController.user;
            final output = _reactorController.output;

            // Use real CRS from ReactorController if available, otherwise fallback to profile
            double crs = output?.crs ?? (user?.baselineBSS ?? 0.0) * 100;
            int? zoneId = output?.currentZoneId ?? user?.currentZoneId;

            final String statusLabel = _getStatusLabel(crs, zoneId);

            return Stack(
              children: [
                Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24.0,
                      vertical: 10,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 20),
                        const BrandHeader(fontSize: 42, letterSpacing: 6),
                        const SizedBox(height: 32),
                        Text(
                          'Bio Emotional Language',
                          style: AppFonts.headingMedium.copyWith(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'A Biometric Operating System',
                          style: AppFonts.bodyRegular.copyWith(
                            fontSize: 14,
                            color: Colors.white.withValues(alpha: 0.6),
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 40),

                        // --- REACTOR CORE + 4 MINI RINGS ---
                        SizedBox(
                          height: 380,
                          width: double.infinity,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Central Reactor
                              CoreReactor(
                                size: 240,
                                crs: crs,
                                statusText: statusLabel,
                                forcedZone: zoneId,
                              ),

                              // Orbiting Mini Rings
                              // Top Left: Rest
                              Positioned(
                                top: 10,
                                left: 10,
                                child: MiniStatusRing(
                                  label: 'Rest',
                                  percentage: (output?.rest ?? 0) / 100,
                                ),
                              ),
                              // Top Right: Align
                              Positioned(
                                top: 10,
                                right: 10,
                                child: MiniStatusRing(
                                  label: 'Align',
                                  percentage: (output?.align ?? 0) / 100,
                                ),
                              ),
                              // Bottom Left: Reset
                              Positioned(
                                bottom: 20,
                                left: 10,
                                child: MiniStatusRing(
                                  label: 'Reset',
                                  percentage: (output?.reset ?? 0) / 100,
                                ),
                              ),
                              // Bottom Right: Connect
                              Positioned(
                                bottom: 20,
                                right: 10,
                                child: MiniStatusRing(
                                  label: 'Connect',
                                  percentage: (output?.connect ?? 0) / 100,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),
                        _buildContactDashboard(),
                        const SizedBox(height: 48),

                        // --- DIAGNOSTIC PANELS SECTION ---
                        _buildDiagnosticPanelsHeader(),
                        const SizedBox(height: 24),
                        if (_reactorController.isLoading && output == null)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Text(
                              _reactorController.syncStatus,
                              style: const TextStyle(
                                color: Colors.white38,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          )
                        else if (_reactorController.syncStatus ==
                                "Scan required" &&
                            output == null)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Text(
                              "No scan data found. Please perform a finger scan.",
                              style: TextStyle(
                                color: Colors.orangeAccent,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          )
                        else ...[
                          // 4 MAIN SUPPORTING PANELS (AS CARDS)
                          DiagnosticPanelCard(
                            title: 'Load Index',
                            description:
                                'Physical & Metabolic Demand of the system.',
                            value: output?.loadIndex ?? 0,
                            icon: Icons.speed_rounded,
                          ),
                          DiagnosticPanelCard(
                            title: 'Rise Index',
                            description:
                                'Internal system arousal and activation rate.',
                            value: output?.riseIndex ?? 0,
                            icon: Icons.trending_up_rounded,
                          ),
                          DiagnosticPanelCard(
                            title: 'Recovery rate',
                            description:
                                'System efficiency in returning to baseline.',
                            value: output?.recoveryRate ?? 0,
                            icon: Icons.battery_charging_full_rounded,
                          ),
                          DiagnosticPanelCard(
                            title: 'Stability Rate',
                            description:
                                'Coherence and consistency of biometric signals.',
                            value: output?.stabilityRate ?? 0,
                            icon: Icons.waves_rounded,
                          ),
                        ],

                        const SizedBox(height: 40),
                        _buildOutlinePill(
                          text: 'Preventive window  |  12 min',
                          onTap: () {},
                        ),
                        const SizedBox(height: 56),
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionPill(
                                label: 'Assist',
                                icon: Icons.local_fire_department,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const AssistScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 32),
                            Expanded(
                              child: _buildActionPill(
                                label: 'Scan',
                                icon: Icons.monitor_heart,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ScanInstructionsScreen(),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 40),
                        _buildHrvReadyIndicator(),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
                if (_reactorController.isLoading)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: 0.6),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(
                              color: AppColors.accentTeal,
                              strokeWidth: 2,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              _reactorController.syncStatus,
                              style: AppFonts.bodySmall.copyWith(
                                color: Colors.white70,
                                letterSpacing: 1.5,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }

  String _getStatusLabel(double crs, [int? zoneId]) {
    // Priority: If specific zoneId is provided (e.g. from Firebase currentZoneId)
    if (zoneId != null) {
      switch (zoneId) {
        case 1:
          return 'Regulated';
        case 2:
          return 'Optimal';
        case 3:
          return 'Steady';
        case 4:
          return 'Drifting';
        case 5:
          return 'Strained';
      }
    }

    // Fallback: Calculate based on BSS score
    if (crs >= 85) return 'Regulated'; // Zone 1
    if (crs >= 70) return 'Optimal'; // Zone 2
    if (crs >= 55) return 'Steady'; // Zone 3
    if (crs >= 40) return 'Drifting'; // Zone 4
    return 'Strained'; // Zone 5
  }

  // --- 2. BOTTOM NAVBAR ---
  Widget _buildBottomNavbar() {
    return Container(
      height: 95,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: Colors.white.withValues(alpha: 0.1),
            width: 0.5,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            color: Colors.black.withValues(alpha: 0.4),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.accentTeal,
              unselectedItemColor: Colors.white.withValues(alpha: 0.4),
              showSelectedLabels: true,
              showUnselectedLabels: true,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                  icon: Icon(Icons.search),
                  label: 'Rose',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.add_circle_outline, size: 32),
                  label: '',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.group),
                  label: 'Circles',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person),
                  label: 'Definioant',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- HELPER WIDGETS ---
  Widget _buildHrvReadyIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF070B0C),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: AppColors.accentTeal.withValues(alpha: 0.8),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentTeal.withValues(alpha: 0.15),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, color: AppColors.accentTeal, size: 16),
          const SizedBox(width: 12),
          Text(
            'HRV Ready',
            style: AppFonts.bodyRegular.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlinePill({
    required String text,
    required VoidCallback onTap,
  }) {
    return CoreButton(
      text: text,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
      fontSize: 16,
      letterSpacing: 0.5, // Original value
    );
  }

  Widget _buildActionPill({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return CoreButton(
      text: label,
      icon: icon,
      onTap: onTap,
      height: 50, // Reduced from 60 to make it more compact
      fontSize: 16, // Adjusted font size for compact look
    );
  }

  Widget _buildContactDashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 16),
          child: Text(
            'MY CIRCLE',
            style: AppFonts.headingSemiBold.copyWith(
              fontSize: 12,
              letterSpacing: 2,
              color: Colors.white, // Full Visibility (1.0 alpha)
            ),
          ),
        ),
        SizedBox(
          height: 90, // Height for the ContactCards
          child: StreamBuilder<List<Map<String, dynamic>>>(
            stream: _contactController.primaryCircleContactsStream,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return _buildEmptyContactDashboard();
              }

              final contacts = snapshot.data!;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: contacts.length,
                itemBuilder: (context, index) {
                  final contact = contacts[index];
                  return ContactCard(
                    name: contact['firstName'],
                    zoneId: contact['currentZoneId'],
                    lastUpdated: contact['lastZoneUpdatedAt'],
                    hasPermission: contact['hasPermission'],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyContactDashboard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
        ), // Brighter border
      ),
      child: Center(
        child: Text(
          'Invite family members to see their live status',
          style: AppFonts.bodySmall.copyWith(
            color: Colors.white.withValues(
              alpha: 0.9,
            ), // Near full visibility for italics
            fontStyle: FontStyle.italic,
          ),
        ),
      ),
    );
  }

  Widget _buildDiagnosticPanelsHeader() {
    return Column(
      children: [
        Divider(color: Colors.white.withValues(alpha: 0.1)),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DIAGNOSTIC PANELS',
              style: AppFonts.headingSemiBold.copyWith(
                fontSize: 12,
                letterSpacing: 2,
                color: Colors.white70,
              ),
            ),
            if (_reactorController.isLoading)
              const SizedBox(
                width: 12,
                height: 12,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.accentTeal,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
