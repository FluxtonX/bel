import 'package:alarm/alarm.dart';
import 'package:flutter/material.dart';

class AlarmService {
  /// Initialize the alarm service
  static Future<void> initialize() async {
    await Alarm.init();
    debugPrint('✅ Alarm Service Initialized');
  }

  /// Set a one-time alarm
  static Future<bool> setAlarm({
    required int id,
    required DateTime dateTime,
    String? assetAudioPath,
    required String title,
    required String body,
    bool loopAudio = true,
    bool vibrate = true,
    double volume = 0.2,
    bool warningNotificationOnKill = true,
  }) async {
    final alarmSettings = AlarmSettings(
      id: id,
      dateTime: dateTime,
      assetAudioPath: assetAudioPath,
      loopAudio: loopAudio,
      vibrate: vibrate,
      volumeSettings: VolumeSettings.fixed(volume: volume),
      notificationSettings: NotificationSettings(title: title, body: body),
      warningNotificationOnKill: warningNotificationOnKill,
    );

    try {
      await Alarm.set(alarmSettings: alarmSettings);
      debugPrint('✅ Alarm set for ${dateTime.toString()}');
      return true;
    } catch (e) {
      debugPrint('❌ Error setting alarm: $e');
      return false;
    }
  }

  /// Stop an alarm
  static Future<bool> stopAlarm(int id) async {
    try {
      await Alarm.stop(id);
      debugPrint('✅ Alarm $id stopped');
      return true;
    } catch (e) {
      debugPrint('❌ Error stopping alarm: $e');
      return false;
    }
  }

  /// Check if an alarm is ringing
  static Future<bool> isRinging(int id) async {
    return await Alarm.isRinging(id);
  }

  /// Stop all alarms
  static Future<void> stopAll() async {
    await Alarm.stopAll();
  }
}
