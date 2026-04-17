import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../../controllers/home/scan_controller2.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';
import '../widgets/background_wrapper.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'scan_result_screen.dart';

class CameraScanScreen extends StatefulWidget {
  const CameraScanScreen({super.key});

  @override
  State<CameraScanScreen> createState() => _CameraScanScreenState();
}

class _CameraScanScreenState extends State<CameraScanScreen> {
  final ScanController2 _scanController = ScanController2();

  @override
  void initState() {
    super.initState();
    _startScanProcess();
  }

  Future<void> _startScanProcess() async {
    await _scanController.initCamera();
    if (mounted && _scanController.cameraController != null) {
      _scanController.startScan();
    }

    // Listen for completion
    _scanController.addListener(() {
      if (!_scanController.isScanning && _scanController.progress >= 1.0) {
        if (mounted) {
          if (_scanController.hasError) {
            // Pulse not detected - Show alert instead of result
            showDialog(
              context: context,
              builder: (ctx) => AlertDialog(
                backgroundColor: AppColors.backgroundDeep,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: const BorderSide(color: Colors.redAccent, width: 1),
                ),
                title: const Text(
                  'Scan Failed',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: const Text(
                  'Could not detect a stable pulse. Please ensure your finger covers the camera lens and flashlight completely, and try again.',
                  style: TextStyle(color: Colors.white70),
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(ctx); // Close dialog
                      Navigator.pop(context); // Go back to start again
                    },
                    child: const Text(
                      'OK',
                      style: TextStyle(color: AppColors.accentTeal),
                    ),
                  ),
                ],
              ),
            );
          } else {
            // Success - Navigate to results
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ScanResultScreen(
                  bpm: _scanController.bpm,
                  hrv: _scanController.hrv,
                  stressLevel: _scanController.stressLevel,
                  energyLevel: _scanController.energyLevel,
                  status: _scanController.healthStatus,
                ),
              ),
            );
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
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
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          title: Text(
            'Scanning...',
            style: AppFonts.bodyRegular.copyWith(
              color: AppColors.accentTeal,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
          child: ListenableBuilder(
            listenable: _scanController,
            builder: (context, _) {
              if (_scanController.isInitializing) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SpinKitPulse(color: AppColors.accentTeal, size: 80),
                      SizedBox(height: 20),
                      Text(
                        "Initializing Camera...",
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                );
              }

              if (_scanController.cameraController == null ||
                  !_scanController.cameraController!.value.isInitialized) {
                return const Center(
                  child: Text(
                    "Failed to open camera. Please ensure permissions are granted.",
                    style: TextStyle(color: Colors.redAccent),
                    textAlign: TextAlign.center,
                  ),
                );
              }

              return Column(
                children: [
                  const SizedBox(height: 40),

                  // Dynamic Status
                  Text(
                    _scanController.healthStatus,
                    style: AppFonts.bodyRegular.copyWith(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "BPM: ${_scanController.bpm > 0 ? _scanController.bpm : '--'}",
                    style: AppFonts.bodyRegular.copyWith(
                      color: AppColors.accentTeal,
                      fontSize: 18,
                    ),
                  ),

                  const Spacer(),

                  // Live Progress & Camera Feed
                  Center(
                    child: SizedBox(
                      width: 250,
                      height: 250,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Soft glow background
                          Container(
                            width: 230,
                            height: 230,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentTeal.withValues(
                                    alpha: 0.2,
                                  ),
                                  blurRadius: 40,
                                  spreadRadius: 10,
                                ),
                              ],
                            ),
                          ),

                          // Live camera view (clipped as circle)
                          ClipOval(
                            child: SizedBox(
                              width: 200,
                              height: 200,
                              child: CameraPreview(
                                _scanController.cameraController!,
                              ),
                            ),
                          ),

                          // Circular Progress
                          SizedBox(
                            width: 250,
                            height: 250,
                            child: CircularProgressIndicator(
                              value: _scanController.progress,
                              strokeWidth: 8,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.accentTeal,
                              ),
                              backgroundColor: Colors.white.withValues(
                                alpha: 0.1,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const Spacer(),

                  Text(
                    "Keep your finger steady over the lens and flashlight.",
                    style: AppFonts.bodySmall.copyWith(color: Colors.white54),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 60),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
