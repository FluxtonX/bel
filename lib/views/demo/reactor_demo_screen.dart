import 'package:flutter/material.dart';
import '../widgets/background_wrapper.dart';
import '../widgets/core_reactor.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_fonts.dart';

/// ⚠️ TEMPORARY DEMO FILE — DELETE AFTER TESTING
class ReactorDemoScreen extends StatefulWidget {
  const ReactorDemoScreen({super.key});

  @override
  State<ReactorDemoScreen> createState() => _ReactorDemoScreenState();
}

class _ReactorDemoScreenState extends State<ReactorDemoScreen> {
  double _crs = 93.0;

  String get _statusText {
    if (_crs >= 85) return 'Regulated';
    if (_crs >= 70) return 'Optimal';
    if (_crs >= 55) return 'Steady';
    if (_crs >= 40) return 'Drifting';
    return 'Strained';
  }

  int get _zone {
    if (_crs >= 85) return 1;
    if (_crs >= 70) return 2;
    if (_crs >= 55) return 3;
    if (_crs >= 40) return 4;
    return 5;
  }

  Color get _zoneColor {
    return _zone <= 2 ? AppColors.accentTeal : Colors.redAccent;
  }

  @override
  Widget build(BuildContext context) {
    return BackgroundWrapper(
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back,
                      color: AppColors.accentTeal,
                    ),
                  ),
                  Text(
                    '⚠️ DEMOO — Reactor Test',
                    style: AppFonts.headingMedium.copyWith(
                      color: AppColors.accentTeal,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),

            const Spacer(),

            // CoreReactor Preview
            CoreReactor(size: 270, crs: _crs, statusText: _statusText),

            const SizedBox(height: 10),

            // Zone Info label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: _zoneColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _zoneColor.withValues(alpha: 0.4)),
              ),
              child: Text(
                'ZONE $_zone  —  CRS: ${_crs.toStringAsFixed(1)}%  —  $_statusText',
                style: AppFonts.bodySmall.copyWith(
                  color: _zoneColor,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),

            const Spacer(),

            // Slider
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    'Drag to change CRS score',
                    style: AppFonts.bodySmall.copyWith(
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: AppColors.accentTeal,
                      inactiveTrackColor: Colors.white12,
                      thumbColor: AppColors.accentTeal,
                      overlayColor: AppColors.accentTeal.withValues(alpha: 0.1),
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: _crs,
                      min: 0,
                      max: 100,
                      divisions: 100,
                      onChanged: (val) => setState(() => _crs = val),
                    ),
                  ),
                  // Zone range labels
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '0',
                        style: AppFonts.bodySmall.copyWith(
                          color: Colors.redAccent.withValues(alpha: 0.6),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '40',
                        style: AppFonts.bodySmall.copyWith(
                          color: Colors.redAccent.withValues(alpha: 0.6),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '55',
                        style: AppFonts.bodySmall.copyWith(
                          color: Colors.redAccent.withValues(alpha: 0.6),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '70',
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.accentTeal.withValues(alpha: 0.6),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '85',
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.accentTeal.withValues(alpha: 0.6),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        '100',
                        style: AppFonts.bodySmall.copyWith(
                          color: AppColors.accentTeal.withValues(alpha: 0.6),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
