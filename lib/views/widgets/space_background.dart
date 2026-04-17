import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated deep-space background — no images, pure code.
/// Base: near-black (70% black) | Dots: 0xFF21C0BD at ~50% opacity
class SpaceNebulaBackground extends StatefulWidget {
  final Widget child;
  const SpaceNebulaBackground({super.key, required this.child});

  @override
  State<SpaceNebulaBackground> createState() => _SpaceNebulaBackgroundState();
}

class _SpaceNebulaBackgroundState extends State<SpaceNebulaBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Star> _stars;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat();

    final rng = math.Random(42);
    _stars = List.generate(220, (_) {
      return _Star(
        x: rng.nextDouble(),
        y: rng.nextDouble(),
        radius: rng.nextDouble() * 1.2 + 0.4,
        phase: rng.nextDouble() * 2 * math.pi,
        speed: rng.nextDouble() * 1.5 + 0.5,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => CustomPaint(
        painter: _BgPainter(stars: _stars, t: _controller.value),
        child: widget.child,
      ),
    );
  }
}

class _Star {
  final double x, y, radius, phase, speed;
  const _Star({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.speed,
  });
}

class _BgPainter extends CustomPainter {
  final List<_Star> stars;
  final double t;

  const _BgPainter({required this.stars, required this.t});

  // Near-black background
  static const _base = Color(0xFF0A0A0A);
  // White dots for stars
  static const _starWhite = Colors.white;

  @override
  void paint(Canvas canvas, Size size) {
    // 1 ── Background
    canvas.drawRect(Offset.zero & size, Paint()..color = _base);

    // 2 ── Twinkling white stars
    final paint = Paint();
    for (int i = 0; i < stars.length; i++) {
      final s = stars[i];
      final twinkle = 0.5 + 0.5 * math.sin(t * 2 * math.pi * s.speed + s.phase);

      if (i % 3 == 0) {
        // Brightest stars
        paint.color = _starWhite.withValues(alpha: 0.4 + 0.3 * twinkle);
      } else if (i % 3 == 1) {
        // Medium stars
        paint.color = _starWhite.withValues(alpha: 0.2 + 0.2 * twinkle);
      } else {
        // Subtle distant stars
        paint.color = _starWhite.withValues(alpha: 0.05 + 0.1 * twinkle);
      }

      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BgPainter old) => old.t != t;
}
