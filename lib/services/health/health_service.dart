import 'package:health/health.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';

class HealthService {
  final Health _health = Health();

  // Define the types to read
  final List<HealthDataType> types = [
    HealthDataType.HEART_RATE,
    HealthDataType.HEART_RATE_VARIABILITY_SDNN,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.STEPS,
    HealthDataType.ACTIVE_ENERGY_BURNED,
    HealthDataType.SLEEP_SESSION,
    HealthDataType.SLEEP_ASLEEP,
  ];

  Future<bool> requestPermissions() async {
    // Requesting mobile permissions first via permission_handler
    if (await Permission.activityRecognition.request().isGranted) {
      bool authorized = await _health.requestAuthorization(types);
      
      // If authorized, try to request background authorization if available
      if (authorized) {
        try {
          bool isBackgroundAvailable = await _health.isHealthDataInBackgroundAvailable() ?? false;
          if (isBackgroundAvailable) {
            await _health.requestHealthDataInBackgroundAuthorization();
            debugPrint("📡 Background health authorization requested.");
          }
        } catch (e) {
          debugPrint("⚠️ Could not request background authorization: $e");
        }
      }
      return authorized;
    }
    return false;
  }

  Future<Map<HealthDataType, List<HealthDataPoint>>> fetchHealthData() async {
    DateTime now = DateTime.now();
    DateTime yesterday = now.subtract(const Duration(hours: 24));

    try {
      List<HealthDataPoint> healthData = await _health.getHealthDataFromTypes(
        startTime: yesterday,
        endTime: now,
        types: types,
      );

      // Group data by type
      Map<HealthDataType, List<HealthDataPoint>> groupedData = {};
      for (var type in types) {
        groupedData[type] = healthData.where((p) => p.type == type).toList();
      }
      return groupedData;
    } catch (e) {
      debugPrint("Error fetching health data: $e");
      return {};
    }
  }

  /// Helper to get latest value of a specific type with spike filtering
  double getLatestValue(List<HealthDataPoint> points, {double min = 0, double max = 300}) {
    if (points.isEmpty) return 0.0;
    
    // Filter out unrealistic spikes (outliers)
    final validPoints = points.where((p) {
      if (p.value is NumericHealthValue) {
        double val = (p.value as NumericHealthValue).numericValue.toDouble();
        return val >= min && val <= max;
      }
      return false;
    }).toList();

    if (validPoints.isEmpty) return 0.0;

    // Latest is usually the last point
    final latest = validPoints.last.value as NumericHealthValue;
    return latest.numericValue.toDouble();
  }

  /// Helper to get aggregate sum (e.g., for steps)
  double getAggregateValue(List<HealthDataPoint> points) {
    double sum = 0;
    for (var p in points) {
      if (p.value is NumericHealthValue) {
        sum += (p.value as NumericHealthValue).numericValue.toDouble();
      }
    }
    return sum;
  }
}
