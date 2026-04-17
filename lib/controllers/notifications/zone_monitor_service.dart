import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'alarm_service.dart';
import 'notification_service.dart';

class ZoneMonitorService {
  static FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  static FirebaseAuth get _auth => FirebaseAuth.instance;

  // Keeps track of active Firestore listeners
  static final List<StreamSubscription> _subscriptions = [];

  // Tracks last alert time per member (cooldown logic)
  static final Map<String, DateTime> _lastAlertTime = {};

  // Tracks previous zone to detect transitions
  static final Map<String, int> _previousZones = {};

  // Flag to skip initial data load alerts
  static bool _isInitialLoad = true;

  // Cooldown duration - 60 minutes
  static const Duration _cooldownDuration = Duration(minutes: 60);

  /// Start monitoring all circle members' zones
  static Future<void> startMonitoring() async {
    final user = _auth.currentUser;
    if (user == null) {
      debugPrint('❌ ZoneMonitor: No user logged in.');
      return;
    }

    // Stop any existing listeners first
    await stopMonitoring();

    _isInitialLoad = true;
    // Reset initial load flag after a small delay to allow first snapshots to pass
    Future.delayed(const Duration(seconds: 5), () {
      _isInitialLoad = false;
      debugPrint(
        '🛡️ ZoneMonitor: Initial silence period ended. Alerts active.',
      );
    });

    debugPrint('🔍 ZoneMonitor: Starting zone monitoring...');

    // Listen to circles where this user is a member
    final circlesSub = _firestore
        .collection('circles')
        .where('memberUids', arrayContains: user.uid)
        .snapshots()
        .listen((circleSnapshot) {
          // Collect all unique member UIDs (excluding self)
          final Set<String> allMemberUids = {};
          for (final doc in circleSnapshot.docs) {
            final List<dynamic> uids = doc.data()['memberUids'] ?? [];
            for (final uid in uids) {
              if (uid != user.uid) {
                allMemberUids.add(uid as String);
              }
            }
          }

          // Monitor each member's zone
          _watchMemberZones(allMemberUids.toList());
        });

    _subscriptions.add(circlesSub);
  }

  /// Watch zone changes for a list of member UIDs
  static void _watchMemberZones(List<String> memberUids) {
    if (memberUids.isEmpty) return;

    // Firestore 'whereIn' supports max 30 UIDs
    final chunks = _chunkList(memberUids, 30);

    for (final chunk in chunks) {
      final sub = _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: chunk)
          .snapshots()
          .listen((snapshot) {
            for (final doc in snapshot.docs) {
              final String memberUid = doc.id;
              final int zoneId = (doc.data()['currentZoneId'] ?? 1) as int;
              final String firstName =
                  (doc.data()['firstName'] ?? 'Member') as String;

              // Only alert if not in initial load
              if (!_isInitialLoad) {
                // Alert if in danger zone (cooldown inside _handleZoneAlert handles repeat timing)
                if (zoneId >= 4) {
                  _handleZoneAlert(
                    memberUid: memberUid,
                    firstName: firstName,
                    zoneId: zoneId,
                  );
                }
              }

              // Update tracked zone
              _previousZones[memberUid] = zoneId;
            }
          });

      _subscriptions.add(sub);
    }
  }

  /// Handle zone alert - check cooldown then fire alarm + notification
  static Future<void> _handleZoneAlert({
    required String memberUid,
    required String firstName,
    required int zoneId,
  }) async {
    final now = DateTime.now();
    final lastAlert = _lastAlertTime[memberUid];

    // Check cooldown - skip if already alerted within 60 minutes
    if (lastAlert != null && now.difference(lastAlert) < _cooldownDuration) {
      debugPrint(
        '⏳ ZoneMonitor: Cooldown active for $firstName. Skipping alert.',
      );
      return;
    }

    // Update last alert time
    _lastAlertTime[memberUid] = now;

    debugPrint('🚨 ZoneMonitor: Zone $zoneId alert for $firstName!');

    // Build notification message based on zone
    String title;
    String body;

    if (zoneId == 4) {
      title = '⚠️ Circle Alert: $firstName';
      body = '$firstName is in Zone 4 (Drifting). Reach out and offer support.';
    } else {
      title = '🚨 Urgent Alert: $firstName';
      body =
          '$firstName is in Zone 5 (Strained). Immediate care may be needed!';
    }

    // 1. Show local notification (works when app is open/background)
    await NotificationService.showNotification(
      id: memberUid.hashCode.abs(),
      title: title,
      body: body,
    );

    // 2. Trigger alarm sound (works when app is open/background)
    await AlarmService.setAlarm(
      id: memberUid.hashCode.abs() + 1000,
      dateTime: DateTime.now().add(const Duration(seconds: 2)),
      title: title,
      body: body,
      loopAudio: false,
      vibrate: true,
      volume: 0.8,
    );

    debugPrint('✅ ZoneMonitor: Alert sent for $firstName (Zone $zoneId)');
  }

  /// Stop all active Firestore listeners
  static Future<void> stopMonitoring() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    _subscriptions.clear();
    debugPrint('🛑 ZoneMonitor: Monitoring stopped.');
  }

  /// Helper: split a list into chunks of a given size
  static List<List<T>> _chunkList<T>(List<T> list, int chunkSize) {
    final chunks = <List<T>>[];
    for (var i = 0; i < list.length; i += chunkSize) {
      chunks.add(
        list.sublist(
          i,
          i + chunkSize > list.length ? list.length : i + chunkSize,
        ),
      );
    }
    return chunks;
  }
}
