import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

class CoreReactor extends StatelessWidget {
  final double size;
  final String statusText;
  final double crs;
  final bool isAlert;
  final int? forcedZone;

  const CoreReactor({
    super.key,
    this.size = 280,
    required this.statusText,
    required this.crs,
    this.isAlert = false,
    this.forcedZone,
  });

  int get _zone {
    if (forcedZone != null) return forcedZone!;
    if (crs >= 85) return 1;
    if (crs >= 70) return 2;
    if (crs >= 55) return 3;
    if (crs >= 40) return 4;
    return 5;
  }

  @override
  Widget build(BuildContext context) {
    final zone = _zone;

    // Zone-based config
    double tealGlowOpacity = 0.0;
    bool showRedDispersion = false;
    bool showRedOutline = false;
    bool showParticles = true;
    double redOutlineOpacity = 0.0;
    Color coreBorderColor;
    Color zoneColor; // Base zone color for inner radial gradient + dots

    switch (zone) {
      case 1:
        tealGlowOpacity = 0.75; // Reduced from 1.0
        coreBorderColor = AppColors.accentTeal.withValues(
          alpha: 0.64,
        ); // Reduced from 0.85
        zoneColor = AppColors.accentTeal;
        break;
      case 2:
        tealGlowOpacity = 0.3; // Reduced from 0.4
        coreBorderColor = AppColors.accentTeal.withValues(
          alpha: 0.3,
        ); // Reduced from 0.4
        zoneColor = AppColors.accentTeal;
        break;
      case 3:
        showRedDispersion = true;
        coreBorderColor = Colors.redAccent.withValues(alpha: 0.18);
        zoneColor = Colors.redAccent;
        break;
      case 4:
        showRedOutline = true;
        showParticles = false; // No particles in higher risk
        redOutlineOpacity = 0.45;
        coreBorderColor = Colors.white.withValues(alpha: 0.08);
        zoneColor = Colors.redAccent;
        break;
      default: // Zone 5
        showRedOutline = true;
        showParticles = false; // No particles in higher risk
        redOutlineOpacity = 0.85;
        coreBorderColor = Colors.white.withValues(alpha: 0.06);
        zoneColor = Colors.redAccent;
        break;
    }

    // Inner glow strength per zone (all reduced by ~25%)
    final double innerGlowStrength = zone == 1
        ? 0.22 // Reduced from 0.30
        : zone == 2
        ? 0.10 // Reduced from 0.14
        : zone == 3
        ? 0.10 // Reduced from 0.13
        : zone == 4
        ? 0.09 // Reduced from 0.12
        : 0.14; // Reduced from 0.18 (Zone 5)

    return SizedBox(
      width: size * 1.3,
      height: size * 1.3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // 1. OUTER TEAL AURA RING (Zone 1 full, Zone 2 reduced)
          if (tealGlowOpacity > 0)
            Container(
              width: size * 1.18,
              height: size * 1.18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.transparent,
                    AppColors.accentTeal.withValues(
                      alpha: tealGlowOpacity * 0.41, // Reduced from 0.55
                    ),
                    AppColors.accentTeal.withValues(
                      alpha: tealGlowOpacity * 0.09, // Reduced from 0.12
                    ),
                    Colors.transparent,
                  ],
                  stops: const [0.5, 0.72, 0.88, 1.0],
                ),
              ),
            ),

          // 2. RED DISPERSION RING (Zone 3)
          if (showRedDispersion)
            Container(
              width: size * 1.1,
              height: size * 1.1,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.transparent,
                    Colors.redAccent.withValues(alpha: 0.13),
                    Colors.transparent,
                  ],
                  stops: const [0.48, 0.70, 1.0],
                ),
              ),
            ),

          // 3. RED CIRCULAR OUTLINE (Zone 4 normal, Zone 5 bright)
          if (showRedOutline)
            Container(
              width: size * 0.99,
              height: size * 0.99,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.redAccent.withValues(alpha: redOutlineOpacity),
                  width: 2.0,
                ),
                boxShadow: zone == 5
                    ? []
                    : [
                        BoxShadow(
                          color: Colors.redAccent.withValues(
                            alpha: redOutlineOpacity * 0.3, // Reduced from 0.4
                          ),
                          blurRadius: 18,
                          spreadRadius: 2,
                        ),
                      ],
              ),
            ),

          // 4. OUTER DOTS — outside the core circle, soft & faded
          if (showParticles)
            SizedBox(
              width: size * 1.3,
              height: size * 1.3,
              child: CustomPaint(
                painter: _OuterDotsPainter(
                  zoneColor: zoneColor,
                  coreRadius: (size * 0.86) / 2,
                ),
              ),
            ),

          // 5. THE REACTOR CORE
          Container(
            width: size * 0.86,
            height: size * 0.86,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF030505),
              border: Border.all(color: coreBorderColor, width: 1.2),
            ),
            child: ClipOval(
              child: Stack(
                children: [
                  // Backdrop blur
                  BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(color: Colors.transparent),
                  ),

                  // Inner radial gradient: zone color starts CENTER → fades outward
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          center: Alignment.center,
                          colors: [
                            zoneColor.withValues(alpha: innerGlowStrength),
                            zoneColor.withValues(
                              alpha: innerGlowStrength * 0.4,
                            ),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.45, 1.0],
                        ),
                      ),
                    ),
                  ),

                  // 5.1 Inner Shadow/Glow (Move outside shadow inside for Zone 5)
                  if (zone == 5)
                    Positioned.fill(
                      child: Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.transparent,
                              Colors.redAccent.withValues(
                                alpha: 0.08,
                              ), // Reduced from 0.1
                              Colors.redAccent.withValues(
                                alpha: 0.26,
                              ), // Reduced from 0.35
                            ],
                            stops: const [0.7, 0.9, 1.0],
                          ),
                        ),
                      ),
                    ),

                  // Dots: perimeter only, lighter at edges (soft/faded)
                  if (showParticles)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _PerimeterDotsPainter(zoneColor: zoneColor),
                      ),
                    ),

                  // Text content — sits on top
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ZONE label — medium, teal
                        Text(
                          'ZONE $zone',
                          style: AppFonts.headingMedium.copyWith(
                            fontSize: size * 0.07,
                            color: AppColors.accentTeal,
                            letterSpacing: 3,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Status name — biggest, white bold
                        Text(
                          statusText,
                          style: AppFonts.headingHero.copyWith(
                            fontSize: size * 0.12,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 15),
                        // Percentage — prominent, hero style
                        Text(
                          '${crs.toStringAsFixed(0)}%',
                          style: AppFonts.headingHero.copyWith(
                            fontSize: size * 0.14,
                            color: Colors.white,
                            letterSpacing: -1.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dots in perimeter ring only — lighter (softer) near the outer edge
class _PerimeterDotsPainter extends CustomPainter {
  final Color zoneColor;
  _PerimeterDotsPainter({required this.zoneColor});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxR = size.width / 2.05;
    final minR = maxR * 0.58; // Ring starts at 58% of radius

    for (int i = 0; i < 60; i++) {
      final double angle = random.nextDouble() * 2 * math.pi;
      final double t = random.nextDouble(); // 0 = inner, 1 = outer
      final double radius = minR + t * (maxR - minR);

      // Dots closer to edge are lighter (soft), inner ring more visible
      final double alpha = (0.45 - t * 0.38).clamp(0.05, 0.5);
      final paint = Paint()..color = zoneColor.withValues(alpha: alpha);

      final double dx = cx + radius * math.cos(angle);
      final double dy = cy + radius * math.sin(angle);
      final double dotSize = (1.3 - t * 0.7).clamp(0.4, 1.4);
      canvas.drawCircle(Offset(dx, dy), dotSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Dots OUTSIDE the core circle — in the gap between core and aura ring
class _OuterDotsPainter extends CustomPainter {
  final Color zoneColor;
  final double coreRadius; // Radius of the reactor core

  _OuterDotsPainter({required this.zoneColor, required this.coreRadius});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(77);
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Dots appear in ring: just outside core → edge of widget
    final double minR = coreRadius + 4; // Just outside the core border
    final double maxR = size.width / 2.0; // Up to widget edge

    for (int i = 0; i < 150; i++) {
      final double angle = random.nextDouble() * 2 * math.pi;
      final double t = random.nextDouble(); // 0 = near core, 1 = far edge
      final double radius = minR + t * (maxR - minR);

      // Color variety: mix of zone color, soft white, and secondary glow
      Color dotColor = zoneColor;
      if (i % 7 == 0) {
        dotColor = Colors.white;
      } else if (i % 4 == 0) {
        dotColor = AppColors.accentTeal.withValues(alpha: 0.8);
      }

      // Closer to core = slightly more visible, near edge = very soft
      final double alpha = (0.32 - t * 0.28).clamp(0.02, 0.4);
      final paint = Paint()..color = dotColor.withValues(alpha: alpha);

      final double dx = cx + radius * math.cos(angle);
      final double dy = cy + radius * math.sin(angle);
      final double dotSize = (1.3 - t * 0.8).clamp(0.3, 1.5);
      canvas.drawCircle(Offset(dx, dy), dotSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
