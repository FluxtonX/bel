import 'package:flutter/material.dart';

/// Single wrapper used by every screen.
/// Just wrap your screen body with this widget — done.
class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  const BackgroundWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: const Color(0xFF0A0A0A), body: child);
  }
}
