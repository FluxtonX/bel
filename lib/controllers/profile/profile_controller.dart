import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/auth/user_model.dart';

class ProfileController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  UserModel? _user;
  UserModel? get user => _user;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  StreamSubscription<DocumentSnapshot>? _userSubscription;

  int _daysUntilRetake = 0;
  int get daysUntilRetake => _daysUntilRetake;

  bool _isRetakeAvailable = false;
  bool get isRetakeAvailable => _isRetakeAvailable;

  Future<void> fetchUserProfile() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) return;

    // Avoid multiple listeners
    if (_userSubscription != null) return;

    _isLoading = true;
    notifyListeners();

    _userSubscription = _firestore
        .collection('users')
        .doc(currentUser.uid)
        .snapshots()
        .listen(
          (doc) {
            if (doc.exists) {
              _user = UserModel.fromDocument(doc);
              _calculateRetakeEligibility();
            }
            _isLoading = false;
            notifyListeners();
          },
          onError: (e) {
            debugPrint("Error listening to profile: $e");
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _userSubscription?.cancel();
    super.dispose();
  }

  void _calculateRetakeEligibility() {
    if (_user == null) {
      _isRetakeAvailable = true;
      _daysUntilRetake = 0;
      return;
    }

    // If quiz never taken, retake is "available" (first time)
    if (!_user!.baselineCompleted) {
      _isRetakeAvailable = true;
      _daysUntilRetake = 0;
      return;
    }

    // Prefer retakeEligibleAt from Firestore (saved at submission time)
    // Fallback: baselineCompletedAt + 90 days
    DateTime? eligibleAt;
    if (_user!.retakeEligibleAt != null) {
      eligibleAt = _user!.retakeEligibleAt!.toDate();
    } else if (_user!.baselineCompletedAt != null) {
      eligibleAt = _user!.baselineCompletedAt!.toDate().add(
        const Duration(days: 90),
      );
    }

    if (eligibleAt == null) {
      // No date info at all — lock for safety
      _isRetakeAvailable = false;
      _daysUntilRetake = 90;
      return;
    }

    final now = DateTime.now();
    if (now.isAfter(eligibleAt)) {
      _isRetakeAvailable = true;
      _daysUntilRetake = 0;
    } else {
      _isRetakeAvailable = false;
      _daysUntilRetake = eligibleAt.difference(now).inDays + 1;
    }
  }

  String getChannelDescription(String channel) {
    switch (channel.toLowerCase()) {
      case 'breathing':
        return 'Regulates via paced exhale and vagal tone.';
      case 'movement':
        return 'Discharges energy through physical motion.';
      case 'touch & pressure':
        return 'Grounds systems via sensory input.';
      case 'temperature':
        return 'Resets nervous system with cooling stimulus.';
      case 'mental structure':
        return 'Organizes systems via focus and plan.';
      case 'connection':
        return 'Stabilizes via co-regulation with others.';
      default:
        return 'System regulation protocol.';
    }
  }
}
