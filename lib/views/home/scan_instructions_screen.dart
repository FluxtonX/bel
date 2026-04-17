import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_button.dart';
import 'camera_scan_screen.dart';
import 'package:permission_handler/permission_handler.dart';

class ScanInstructionsScreen extends StatefulWidget {
  const ScanInstructionsScreen({super.key});

  @override
  State<ScanInstructionsScreen> createState() => _ScanInstructionsScreenState();
}

class _ScanInstructionsScreenState extends State<ScanInstructionsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _instructions = [
    {
      'title': 'Place Your Finger',
      'desc':
          'Gently place your index finger over the back camera lens. Make sure the lens is fully covered.',
      'icon': 'touch_app',
    },
    {
      'title': 'Flash Will Turn On',
      'desc':
          'The flashlight will turn on to illuminate the blood flow in your finger. Do not worry, this is safe.',
      'icon': 'flashlight_on',
    },
    {
      'title': 'Stay Still',
      'desc':
          'Hold your finger steady for 30-60 seconds. We will measure your Heart Rate Variability (HRV) and stress levels.',
      'icon': 'self_improvement',
    },
  ];

  Future<void> _checkPermissionAndProceed() async {
    final status = await Permission.camera.request();
    if (status.isGranted) {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CameraScanScreen()),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Camera permission is required to perform the scan.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.accentTeal),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Text(
                'Health Scan',
                style: AppFonts.headingHero.copyWith(fontSize: 32),
              ),
              const SizedBox(height: 40),

              // Page View for Instructions
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemCount: _instructions.length,
                  itemBuilder: (context, index) {
                    final item = _instructions[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            item['icon'] == 'touch_app'
                                ? Icons.touch_app
                                : item['icon'] == 'flashlight_on'
                                ? Icons.flashlight_on
                                : Icons.self_improvement,
                            size: 100,
                            color: AppColors.accentTeal.withValues(alpha: 0.8),
                          ),
                          const SizedBox(height: 40),
                          Text(
                            item['title']!,
                            style: AppFonts.headingMedium.copyWith(
                              fontSize: 24,
                              color: Colors.white,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            item['desc']!,
                            style: AppFonts.bodyRegular.copyWith(
                              color: Colors.white70,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Page Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _instructions.length,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentPage == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? AppColors.accentTeal
                          : Colors.white24,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _currentPage == _instructions.length - 1
                    ? CoreButton(
                        text: 'NOW',
                        width: double.infinity,
                        height: 60,
                        fontSize: 18,
                        letterSpacing: 2,
                        onTap: _checkPermissionAndProceed,
                      )
                    : CoreButton(
                        text: 'NEXT',
                        width: double.infinity,
                        height: 60,
                        fontSize: 18,
                        letterSpacing: 2,
                        onTap: () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                          );
                        },
                      ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
