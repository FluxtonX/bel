import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ContactDashboardController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Stream to get the primary circle's members with permission info
  Stream<List<Map<String, dynamic>>> get primaryCircleContactsStream {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    // 1. Get the current user's circleIds
    return _firestore.collection('users').doc(user.uid).snapshots().asyncMap((userDoc) async {
      final List<dynamic> circleIds = userDoc.data()?['circleIds'] ?? [];
      if (circleIds.isEmpty) return [];

      // 2. Take the first circle as Primary
      final String primaryCircleId = circleIds.first;
      
      // 3. Get the circle members
      final circleDoc = await _firestore.collection('circles').doc(primaryCircleId).get();
      final List<dynamic> memberUids = circleDoc.data()?['memberUids'] ?? [];
      
      // Filter out self
      final List<String> otherMemberUids = memberUids
          .where((uid) => uid != user.uid)
          .cast<String>()
          .toList();

      if (otherMemberUids.isEmpty) return [];

      // 4. For each member, get their Link permissions and User Data
      List<Map<String, dynamic>> contacts = [];
      
      for (String memberUid in otherMemberUids) {
        // Find the link between current user and this member
        // In our architecture, uidA is always the person who joined first or random, 
        // but we need to find the specific doc where both exist.
        final linkQuery = await _firestore.collection('circleLinks')
            .where('circleId', isEqualTo: primaryCircleId)
            .where('uidA', whereIn: [user.uid, memberUid])
            .get();

        // Filter for exactly those two uids
        final linkDoc = linkQuery.docs.firstWhere(
          (doc) {
            final data = doc.data();
            final String uA = data['uidA'];
            final String uB = data['uidB'];
            return (uA == user.uid && uB == memberUid) || (uA == memberUid && uB == user.uid);
          }
        );

        final linkData = linkDoc.data();
        bool hasPermission = false;

        // Check permission: If current user is uidA, we look at permissionsBtoA (what B shares with A)
        if (linkData['uidA'] == user.uid) {
          hasPermission = linkData['permissionsBtoA']?['shareDashboard'] ?? false;
        } else {
          hasPermission = linkData['permissionsAtoB']?['shareDashboard'] ?? false;
        }

        // 5. Fetch Member Data
        final memberDoc = await _firestore.collection('users').doc(memberUid).get();
        final memberData = memberDoc.data() ?? {};

        contacts.add({
          'uid': memberUid,
          'firstName': memberData['firstName'] ?? 'Member',
          'currentZoneId': memberData['currentZoneId'] ?? 1,
          'lastZoneUpdatedAt': memberData['lastZoneUpdatedAt'],
          'hasPermission': hasPermission,
        });
      }

      return contacts;
    });
  }
}
