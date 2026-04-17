import 'package:flutter/material.dart';

class HomeController extends ChangeNotifier {
  int currentZoneId = 1;
  double crsValue = 92.0; // Core Reactor State
  bool isHBXReady = true; // Heartbeat X-platform Ready
  bool isPreventiveActive = true; // Preventive Window Active

  // Method to shift zones for demo
  void shiftZone(int id) {
    currentZoneId = id;
    notifyListeners();
  }
}
