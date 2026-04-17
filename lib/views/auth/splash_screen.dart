import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/background_wrapper.dart';
import 'login_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../home/home_reactor_screen.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    Timer(const Duration(seconds: 4), () {
      if (mounted) {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          // User is already logged in, go to Home
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const HomeReactorScreen()),
          );
        } else {
          // No user, go to Login
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
          );
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // THE GLOWING LOGO
                Hero(
                  tag: 'bel_logo',
                  child: ColorFiltered(
                    colorFilter: const ColorFilter.mode(
                      Colors.black,
                      BlendMode.screen,
                    ),
                    child: Image.asset(
                      'assets/images/bel_logo.PNG',
                      width: 200, // impact size
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // BELˣROS
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppFonts.headingHero.copyWith(
                      fontSize: 48,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                      color: AppColors.accentTeal,
                    ),
                    children: [
                      const TextSpan(text: 'BEL'),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.top,
                        child: Text(
                          'x',
                          style: AppFonts.headingHero.copyWith(
                            fontSize: 18,
                            color: AppColors.accentTeal,
                            letterSpacing: 0,
                          ),
                        ),
                      ),
                      const TextSpan(text: 'ROS'),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Readiness Architecture',
                  style: AppFonts.headingMedium.copyWith(
                    color: AppColors.accentTeal.withValues(
                      alpha: 0.95,
                    ), // Increased from 0.8
                    fontSize: 14,
                    letterSpacing: 6,
                    fontWeight: FontWeight.w300,
                  ),
                ),

                // Significant gap as seen in screenshot
                const SizedBox(height: 54),

                Text(
                  'The Human Operating System',
                  style: AppFonts.headingMedium.copyWith(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w400,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),

          // Bottom Footer
          Positioned(
            bottom: 70,
            child: Text(
              'Powered by the Readiness Operating System',
              style: AppFonts.bodySmall.copyWith(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 13,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
