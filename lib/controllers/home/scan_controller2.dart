import 'dart:async';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ScanController2 extends ChangeNotifier {
  CameraController? cameraController;
  bool isInitializing = false;
  bool isScanning = false;

  double progress = 0.0;
  int bpm = 0;
  int hrv = 0; // Heart Rate Variability (ms)
  int stressLevel = 0; // 0-100 scale
  int energyLevel = 0; // 0-100 scale
  String healthStatus = "Analyzing...";
  bool hasError = false;

  List<double> _measurementData = [];
  DateTime? _scanStartTime;
  DateTime? _fingerRemovedStartTime;

  // To detect peaks
  bool _isAscending = false;
  double _lastValue = 0;
  List<int> _peakTimes = [];

  /// Initialize Camera
  Future<void> initCamera() async {
    isInitializing = true;
    notifyListeners();

    try {
      final cameras = await availableCameras();

      // Use back camera for finger scan
      final backCamera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      cameraController = CameraController(
        backCamera,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420, // Better for fast processing
      );

      await cameraController!.initialize();
      // Turn on Torch (Flash)
      await cameraController!.setFlashMode(FlashMode.torch);
    } catch (e) {
      debugPrint("Camera Error: $e");
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  /// Start 30-second Scan
  Future<void> startScan() async {
    if (cameraController == null || !cameraController!.value.isInitialized) {
      return;
    }

    isScanning = true;
    progress = 0.0;
    _measurementData.clear();
    _peakTimes.clear();
    bpm = 0;
    hrv = 0;
    hasError = false;
    healthStatus = "Detecting pulse...";
    _scanStartTime = DateTime.now();
    _fingerRemovedStartTime =
        DateTime.now(); // Start paused, assuming no finger initially
    notifyListeners();

    // Start image stream
    cameraController!.startImageStream((CameraImage image) {
      if (!isScanning) return;
      _processImageFrame(image);
    });

    // 30 Seconds timer to complete scan
    Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!isScanning) {
        timer.cancel();
        return;
      }

      // Only advance progress if the finger is actually present
      if (_fingerRemovedStartTime == null) {
        final elapsed = DateTime.now()
            .difference(_scanStartTime!)
            .inMilliseconds;
        progress = (elapsed / 30000.0).clamp(0.0, 1.0);
      } else {
        // Shift start time forward so progress pauses
        _scanStartTime = _scanStartTime!.add(const Duration(milliseconds: 100));
      }

      if (progress >= 1.0) {
        timer.cancel();
        _completeScan();
      } else {
        notifyListeners();
      }
    });
  }

  /// Process individual frame to detect brightness (proxy for blood pulse)
  void _processImageFrame(CameraImage image) {
    // We only process 1 out of every 2 frames to save CPU if needed, but for PPG every frame is good.
    // In YUV420, plane 0 is Y (Luminance). Since finger covers lens & flash is ON,
    // Luminance variations equal blood flow variations (pulse).
    // Plane 0 = Y (Luminance), Plane 1 = U (Blue), Plane 2 = V (Red)
    final yBytes = image.planes[0].bytes;
    final uBytes = image.planes[1].bytes;
    final vBytes = image.planes[2].bytes;

    double avgY = 0;
    double avgU = 0;
    double avgV = 0;

    // Fast sampling
    int step = 40;
    int sumY = 0, sumU = 0, sumV = 0;
    int count = 0;

    for (int i = 0; i < yBytes.length; i += step) {
      sumY += yBytes[i];
      if (i < uBytes.length) sumU += uBytes[i];
      if (i < vBytes.length) sumV += vBytes[i];
      count++;
    }

    avgY = sumY / count;
    avgU = sumU / count;
    avgV = sumV / count;

    // DEEP HARDWARE CHECK:
    // Blood-red finger on flash produces extremely high Red (V) and extremely low Blue (U).
    // Most room lights or reflections have balanced U and V.
    bool isFingerPresent = (avgV > avgU * 1.5) && (avgY > 50);

    if (!isFingerPresent) {
      healthStatus = "Place finger firmly on lens";
      _measurementData.clear();

      if (_fingerRemovedStartTime == null) {
        _fingerRemovedStartTime = DateTime.now();
      } else {
        final removedSeconds = DateTime.now()
            .difference(_fingerRemovedStartTime!)
            .inSeconds;
        if (removedSeconds >= 8) {
          _failScanWithNoFinger();
          return; // Stop processing further
        }
      }

      notifyListeners();
      return;
    } else {
      _fingerRemovedStartTime = null; // Reset if finger is back
    }

    _measurementData.add(avgY);

    if (_measurementData.length > 5) {
      // Noise filter: ensure change is more than a tiny shimmer
      if ((avgY - _lastValue).abs() > 0.08) {
        _detectPeak(avgY);
      }
    }
    _lastValue = avgY;
  }

  void _failScanWithNoFinger() {
    isScanning = false;
    hasError = true;
    progress = 1.0; // Triggers the listener in UI
    healthStatus = "Scan Failed";
    cameraController?.stopImageStream();
    cameraController?.setFlashMode(FlashMode.off);
    notifyListeners();
  }

  void _detectPeak(double currentValue) {
    if (currentValue > _lastValue) {
      _isAscending = true;
    } else if (currentValue < _lastValue && _isAscending) {
      // Possible peak
      _isAscending = false;
      final nowMs = DateTime.now().millisecondsSinceEpoch;

      // Prevent double counting peaks too close together (< 400ms = 150 BPM limit)
      if (_peakTimes.isEmpty || (nowMs - _peakTimes.last) > 400) {
        _peakTimes.add(nowMs);

        // Update live BPM estimate based on recent peaks (last 5 intervals)
        if (_peakTimes.length >= 2) {
          int intervals = 0;
          int totalTime = 0;
          int startIndex = _peakTimes.length > 6 ? _peakTimes.length - 6 : 0;

          for (int i = _peakTimes.length - 1; i > startIndex; i--) {
            totalTime += (_peakTimes[i] - _peakTimes[i - 1]);
            intervals++;
          }

          if (intervals > 0) {
            double avgInterval = totalTime / intervals;
            int currentBpm = (60000 / avgInterval).round();

            // Only update if it's a realistic human heart rate
            if (currentBpm > 40 && currentBpm < 200) {
              bpm = currentBpm;
              healthStatus = "Reading pulse... ($bpm BPM)";
            }
          }
        }
      }
    }
  }

  /// Complete Scan and Calculate Final Results
  Future<void> _completeScan() async {
    isScanning = false;
    await cameraController?.stopImageStream();
    await cameraController?.setFlashMode(FlashMode.off);

    // Final calculations
    if (_peakTimes.length > 5) {
      hasError = false;
      // Calculate final BPM from all peaks
      final totalDuration = _peakTimes.last - _peakTimes.first;
      final totalBeats = _peakTimes.length - 1;
      bpm = (totalBeats / (totalDuration / 60000.0)).round();

      // Calculate HRV (RMSSD - Root Mean Square of Successive Differences)
      double sumOfSquares = 0;
      int validDifferences = 0;

      for (int i = 1; i < _peakTimes.length - 1; i++) {
        int diff1 = _peakTimes[i] - _peakTimes[i - 1];
        int diff2 = _peakTimes[i + 1] - _peakTimes[i];
        int successiveDiff = diff2 - diff1;
        sumOfSquares += (successiveDiff * successiveDiff);
        validDifferences++;
      }

      if (validDifferences > 0) {
        hrv = (sumOfSquares / validDifferences).round();
        // Since this is a simple mobile proxy, map to a reasonable HRV range (20-100) if too high/low
        hrv = hrv.clamp(20, 120);
      }
      _calculateAndSaveData(); // Only save if data is valid
    } else {
      // PULSE NOT DETECTED (USER FINGER PROBABLY NOT ON LENS)
      hasError = true;
      notifyListeners();
    }
  }

  void _calculateAndSaveData() async {
    // 1. Calculate Stress Level (Inverse of HRV)
    // More dynamic calculation to avoid sticking at 5%
    double stressFactor = (130 - hrv) / 100;
    stressLevel = (stressFactor * 100).clamp(8, 98).round();

    // 2. Calculate Energy Level (Battery)
    // High HRV + Stable BPM (60-75) = High Energy
    double hrvScore = (hrv / 120);
    double bpmScore = (1.0 - ((bpm - 65).abs() / 40)).clamp(0.0, 1.0);
    energyLevel = ((hrvScore * 0.7 + bpmScore * 0.3) * 100)
        .clamp(10, 100)
        .round();

    // 3. Health Status based on combined metrics
    double crsBoost = 0;
    if (hrv > 70 && stressLevel < 30) {
      healthStatus = "Peak Performance";
      crsBoost = 15;
    } else if (hrv > 40 && stressLevel < 60) {
      healthStatus = "Balanced System";
      crsBoost = 5;
    } else {
      healthStatus = "High System Load";
      crsBoost = -10;
    }

    notifyListeners();

    // Save to Firestore with new metrics
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('healthScans').add({
        'uid': user.uid,
        'bpm': bpm,
        'hrv': hrv,
        'stressLevel': stressLevel,
        'energyLevel': energyLevel,
        'status': healthStatus,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Update User CRS
      final userDoc = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid);
      final docSnap = await userDoc.get();
      if (docSnap.exists) {
        double currentCrs = (docSnap.data()!['crs'] ?? 50.0).toDouble();
        double newCrs = (currentCrs + crsBoost).clamp(0.0, 100.0);
        await userDoc.update({'crs': newCrs});
      }
    }
  }

  @override
  void dispose() {
    isScanning = false;
    if (cameraController != null && cameraController!.value.isInitialized) {
      cameraController?.setFlashMode(FlashMode.off);
      // Attempt to stop stream if it was active
      try {
        cameraController?.stopImageStream();
      } catch (_) {}
      cameraController?.dispose();
    }
    super.dispose();
  }
}
