import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/zone/zone_content.dart'; // Added import

class AssistController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _firstName;
  String? _zoneName;
  String? _message;
  String? _directive;

  String? get firstName => _firstName;
  String? get zoneName => _zoneName;
  String? get message => _message;
  String? get directive => _directive;

  Future<void> fetchAssistData() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      // 1. Read user state from Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) throw Exception("User document not found");

      final userData = userDoc.data()!;
      _firstName = userData['firstName'] ?? 'User';
      final currentZoneId = userData['currentZoneId'] ?? 1;
      final selectedMessageIndex = userData['selectedMessageIndex'] ?? 0;
      final primaryRegChannel = userData['primaryRegChannel'] ?? 'breathing';

      // 2. Fetch Zone Content from LOCAL Model
      final zone = ZoneContent.zones.firstWhere(
        (z) => z.id == currentZoneId,
        orElse: () => ZoneContent.zones.first,
      );

      _zoneName = zone.name;

      // 3. Pick specific message based on QUESTION RESULTS (index stored in DB)
      if (selectedMessageIndex < zone.messages.length) {
        _message = zone.messages[selectedMessageIndex];
      } else {
        _message = zone.messages.first;
      }

      // 4. Fetch 1 directive from assistActions/{zone}/{primaryRegChannel}
      // Note: Directives still coming from Firebase as requested earlier
      final directiveSnap = await _firestore
          .collection('assistActions')
          .doc(_zoneName)
          .collection(primaryRegChannel)
          .limit(1)
          .get();

      if (directiveSnap.docs.isNotEmpty) {
        final dirData = directiveSnap.docs.first.data();
        _directive = dirData['text'] as String?;
      } else {
        _directive = "Take a moment to ground yourself.";
      }
    } catch (e) {
      debugPrint("Error fetching assist data: $e");
      _message = "Stay mindful and steady.";
      _directive = "Take a slow, deep breath.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
