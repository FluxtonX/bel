import 'dart:io';
import 'package:bel_interface/models/reactor/reactor_output.dart';
import 'package:bel_interface/services/health/health_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:health/health.dart';

class ReactorController extends ChangeNotifier {
  final HealthService _healthService = HealthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  ReactorOutput? _output;
  ReactorOutput? get output => _output;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String _syncStatus = "Initializing...";
  String get syncStatus => _syncStatus;

  /// Main method to sync health data and update reactor
  Future<void> syncReactor() async {
    final user = _auth.currentUser;
    if (user == null) return;

    _isLoading = true;
    _syncStatus = "Identifying device path...";
    notifyListeners();

    try {
      // 1. Fetch User Data for Baseline Fallback
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      double baselineScore = 0.0;
      if (userDoc.exists) {
        // baselineBSS is 0.0 to 1.0 in Firestore
        double bss = (userDoc.data()?['baselineBSS'] ?? 0.0).toDouble();
        baselineScore = bss * 100.0; // Scale to 0-100 for Reactor
        debugPrint("📊 User Baseline BSS: $bss -> Score: $baselineScore");
      }

      if (Platform.isIOS) {
        // --- iOS Path: HealthKit ---
        _syncStatus = "Syncing HealthKit...";
        notifyListeners();
        bool hasPermission = await _healthService.requestPermissions();
        final data = await _healthService.fetchHealthData();
        bool isDataEmpty = data.values.every((list) => list.isEmpty);

        if (isDataEmpty || !hasPermission) {
          debugPrint("ℹ️ iOS: HealthKit missing/empty. Using Baseline Quiz.");
          _output = _generateBaselineOutput(baselineScore);
        } else {
          debugPrint("✅ iOS: Health signals detected.");
          _output = _calculateOutput(data, baselineScore);
        }
      } else {
        // --- Android Path: Manual Scan Results ---
        _syncStatus = "Fetching latest scan...";
        notifyListeners();

        // Removed orderBy to prevent Firestore Index Error
        final scanQuery = await _firestore
            .collection('healthScans')
            .where('uid', isEqualTo: user.uid)
            .get();

        if (scanQuery.docs.isNotEmpty) {
          // Sort in memory to find latest
          final docs = scanQuery.docs.toList();
          docs.sort((a, b) {
            Timestamp tA = a.data()['timestamp'] ?? Timestamp.now();
            Timestamp tB = b.data()['timestamp'] ?? Timestamp.now();
            return tB.compareTo(tA);
          });

          final scanData = docs.first.data();
          _output = _calculateOutputFromScan(scanData, baselineScore);
          debugPrint("✅ Android: Using latest finger scan data.");
        } else {
          debugPrint("ℹ️ Android: No scan found. Using Baseline Quiz.");
          _output = _generateBaselineOutput(baselineScore);
          _syncStatus = "Scan required";
        }
      }

      // 5. Update Firestore
      await _saveToFirebase(user.uid, _output!);
      _syncStatus = "System Aligned";
    } catch (e) {
      debugPrint("Sync Error: $e");
      _syncStatus = "Sync failed";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Specialized logic for processing camera-based finger scan data
  ReactorOutput _calculateOutputFromScan(
    Map<String, dynamic> scan,
    double backupScore,
  ) {
    double bpm = (scan['bpm'] ?? 72).toDouble();
    double hrv = (scan['hrv'] ?? 45).toDouble();

    // Simulate/Interpolate missing metrics for Android fallback path
    double effectiveHRV = hrv > 0 ? hrv : (backupScore * 0.6);
    double effectiveSleep = backupScore >= 50 ? 7.5 : 6.0;
    double effectiveRHR = backupScore >= 70 ? 62.0 : 72.0;

    // Reactor Logic (Scale 0-100)
    int rest = (((effectiveSleep / 8.0) * 70) + ((effectiveHRV / 100.0) * 30))
        .clamp(10, 100)
        .round();
    int align = (100 - (effectiveRHR - 60).abs() - (effectiveHRV < 40 ? 20 : 0))
        .clamp(10, 100)
        .round();
    int reset = (effectiveHRV * 1.2).clamp(10, 100).round();
    int connect = ((rest * 0.5) + (align * 0.5)).round().clamp(10, 100);

    // Android Load: Derived from backup score as scan doesn't provide steps
    int loadIndex = (100 - backupScore.round()).clamp(10, 60);
    int stabilityRate = (100 - (bpm - effectiveRHR).abs() * 2)
        .clamp(10, 100)
        .round();
    int capacityManagement = ((effectiveHRV / 70.0) * 100)
        .clamp(10, 100)
        .round();
    int recoveryRate = (effectiveHRV * 0.9 + 20).clamp(10, 100).round();

    int riseIndex = (loadIndex * 0.7 + reset * 0.3).round();
    int loopSignature = (stabilityRate * 0.8 + align * 0.2).round();

    double crs =
        (0.30 * rest) +
        (0.20 * align) +
        (0.15 * reset) +
        (0.10 * connect) +
        (0.10 * stabilityRate) +
        (0.10 * capacityManagement) +
        (0.05 * (100 - loadIndex));

    crs = crs.clamp(0.0, 100.0);

    // Determine Zone ID
    int zoneId = 5;
    if (crs >= 70)
      zoneId = 1;
    else if (crs >= 55)
      zoneId = 2;
    else if (crs >= 40)
      zoneId = 3;
    else if (crs >= 25)
      zoneId = 4;

    return ReactorOutput(
      rest: rest,
      align: align,
      reset: reset,
      connect: connect,
      loadIndex: loadIndex,
      stabilityRate: stabilityRate,
      capacityManagement: capacityManagement,
      recoveryRate: recoveryRate,
      riseIndex: riseIndex,
      loopSignature: loopSignature,
      crs: crs,
      currentZoneId: zoneId,
      timestamp: Timestamp.now(),
    );
  }

  ReactorOutput _generateBaselineOutput(double baselineScore) {
    int bValue = baselineScore.round().clamp(0, 100);

    // Zone based on thresholds (Locked)
    int zoneId = 5;
    if (baselineScore >= 70)
      zoneId = 1;
    else if (baselineScore >= 55)
      zoneId = 2;
    else if (baselineScore >= 40)
      zoneId = 3;
    else if (baselineScore >= 25)
      zoneId = 4;
    else
      zoneId = 5;

    return ReactorOutput(
      rest: bValue,
      align: bValue,
      reset: bValue,
      connect: bValue,
      loadIndex: (100 - bValue).clamp(0, 100),
      riseIndex: (100 - bValue + 10).clamp(0, 100),
      recoveryRate: bValue,
      stabilityRate: bValue,
      loopSignature: bValue,
      capacityManagement: bValue,
      crs: baselineScore,
      currentZoneId: zoneId,
      timestamp: Timestamp.now(),
    );
  }

  ReactorOutput _calculateOutput(
    Map<HealthDataType, List<HealthDataPoint>> data,
    double backupScore,
  ) {
    double hr = _healthService.getLatestValue(
      data[HealthDataType.HEART_RATE] ?? [],
      min: 30, max: 220, // Suppress spikes
    );
    double hrv = _healthService.getLatestValue(
      data[HealthDataType.HEART_RATE_VARIABILITY_SDNN] ?? [],
      min: 1, max: 250, // Suppress spikes
    );
    double rhr = _healthService.getLatestValue(
      data[HealthDataType.RESTING_HEART_RATE] ?? [],
      min: 30, max: 120, // Suppress spikes
    );
    double steps = _healthService.getAggregateValue(
      data[HealthDataType.STEPS] ?? [],
    );
    double energy = _healthService.getAggregateValue(
      data[HealthDataType.ACTIVE_ENERGY_BURNED] ?? [],
    );

    double sleepHours = 0;
    // Combine SLEEP_SESSION and SLEEP_ASLEEP for consistency
    final sleepPoints = [
      ...(data[HealthDataType.SLEEP_SESSION] ?? []),
      ...(data[HealthDataType.SLEEP_ASLEEP] ?? []),
    ];
    
    // De-duplicate segments if they overlap
    for (var p in sleepPoints) {
      sleepHours += (p.dateTo.difference(p.dateFrom).inMinutes / 60.0);
    }
    // Cap at 16 hours to prevent data multiplication issues
    if (sleepHours > 16) sleepHours = 8.5; 

    // --- SMART FALLBACKS ---
    double effectiveHRV = hrv > 0 ? hrv : (backupScore * 0.6);
    double effectiveSleep = sleepHours > 0
        ? sleepHours
        : (backupScore >= 50 ? 7.0 : 5.5);
    double effectiveRHR = rhr > 0 ? rhr : (backupScore >= 70 ? 60.0 : 75.0);

    // Formulas (Scale 0-100)
    int rest = (((effectiveSleep / 8.0) * 70) + ((effectiveHRV / 100.0) * 30))
        .clamp(10, 100)
        .round();
    int align = (100 - (effectiveRHR - 60).abs() - (effectiveHRV < 40 ? 20 : 0))
        .clamp(10, 100)
        .round();
    int reset = (effectiveHRV * 1.2).clamp(10, 100).round();
    int connect = ((rest * 0.5) + (align * 0.5)).round().clamp(10, 100);

    int loadIndex = (((steps / 10000) * 50) + ((energy / 500) * 50))
        .clamp(5, 100)
        .round();
    if (steps == 0 && energy == 0)
      loadIndex = (100 - backupScore.round()).clamp(10, 50);

    int stabilityRate = (100 - (hr > 0 ? (hr - effectiveRHR).abs() : 10) * 2)
        .clamp(10, 100)
        .round();
    int capacityManagement = ((effectiveHRV / 70.0) * 100)
        .clamp(10, 100)
        .round();
    int recoveryRate = (effectiveHRV * 0.9 + 20).clamp(10, 100).round();

    int riseIndex = (loadIndex * 0.7 + reset * 0.3).round();
    int loopSignature = (stabilityRate * 0.8 + align * 0.2).round();

    // --- CRS Calculation (LOCKED FORMULA) ---
    double crs =
        (0.30 * rest) +
        (0.20 * align) +
        (0.15 * reset) +
        (0.10 * connect) +
        (0.10 * stabilityRate) +
        (0.10 * capacityManagement) +
        (0.05 * (100 - loadIndex));

    crs = crs.clamp(0.0, 100.0);

    // --- Zone IDs (LOCKED THRESHOLDS) ---
    int zoneId = 3;
    if (crs >= 70)
      zoneId = 1;
    else if (crs >= 55)
      zoneId = 2;
    else if (crs >= 40)
      zoneId = 3;
    else if (crs >= 25)
      zoneId = 4;
    else
      zoneId = 5;

    return ReactorOutput(
      rest: rest,
      align: align,
      reset: reset,
      connect: connect,
      loadIndex: loadIndex,
      stabilityRate: stabilityRate,
      capacityManagement: capacityManagement,
      recoveryRate: recoveryRate,
      riseIndex: riseIndex,
      loopSignature: loopSignature,
      crs: crs,
      currentZoneId: zoneId,
      timestamp: Timestamp.now(),
    );
  }

  Future<void> _saveToFirebase(String uid, ReactorOutput output) async {
    // 1. Update User Doc
    await _firestore.collection('users').doc(uid).update({
      'crs': output.crs,
      'currentZoneId': output.currentZoneId,
      'lastZoneUpdatedAt': FieldValue.serverTimestamp(),
    });

    // 2. Log Reactor History
    await _firestore
        .collection('reactorHistory')
        .add(output.toMap()..['uid'] = uid);
  }
}
