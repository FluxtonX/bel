import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../models/circles/circle_model.dart';
import '../../models/circles/circle_link_model.dart';

class CircleController extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Check or Create Circle for Invite (Limits: Family=8, Partner=2)
  Future<Map<String, dynamic>> getOrCreateCircleForInvite(
    String name,
    String type,
  ) async {
    final user = _auth.currentUser;
    if (user == null) return {'error': 'User not logged in.'};

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Check if user already has a circle of this type where they are the owner
      final querySnapshot = await _firestore
          .collection('circles')
          .where('createdBy', isEqualTo: user.uid)
          .where('circleType', isEqualTo: type)
          .limit(1)
          .get();

      String circleId;
      int memberCount = 0;

      if (querySnapshot.docs.isNotEmpty) {
        circleId = querySnapshot.docs.first.id;
        final data = querySnapshot.docs.first.data();
        memberCount = (data['memberUids'] as List<dynamic>?)?.length ?? 1;
      } else {
        // Create new circle
        final docRef = await _firestore.collection('circles').add({
          'circleName': name,
          'circleType': type,
          'createdBy': user.uid,
          'memberUids': [user.uid],
          'supporterUids': [],
          'maxMembers': type == 'family' ? 8 : 2,
          'defaultPermissions': {
            'shareDashboard': true,
            'shareAlerts': false,
            'shareSpikes': false,
            'shareTrendGraphs': true,
            'emergencyShare': false,
            'allowProximityCoReg': true,
            'allowProximityPing': true,
            'quietHoursEnabled': true,
            'quietHoursStart': '21:00',
            'quietHoursEnd': '07:00',
            'alertCooldownMinutes': 60,
          },
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });

        circleId = docRef.id;
        memberCount = 1;

        // Update user document
        await _firestore.collection('users').doc(user.uid).update({
          'circleIds': FieldValue.arrayUnion([circleId]),
        });
      }

      // 2. Check limits
      if (type == 'family' && memberCount >= 8) {
        return {'error': 'Your Family invite limit is full.'};
      } else if (type == 'partner' && memberCount >= 2) {
        return {'error': 'Your Partner/Friend invite limit is full.'};
      }

      return {'circleId': circleId};
    } catch (e) {
      debugPrint("Error in getOrCreateCircleForInvite: $e");
      return {'error': 'An error occurred while creating/fetching circle.'};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Stream to get all circles current user belongs to
  Stream<List<CircleModel>> get myCirclesStream {
    final user = _auth.currentUser;
    if (user == null) return Stream.value([]);

    return _firestore
        .collection('circles')
        .where('memberUids', arrayContains: user.uid)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => CircleModel.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  // Fetch details for specific member UIDs (for showing logos/names)
  Future<List<Map<String, dynamic>>> getMemberDetails(List<String> uids) async {
    if (uids.isEmpty) return [];

    try {
      final snapshot = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: uids)
          .get();

      return snapshot.docs
          .map(
            (doc) => {
              'uid': doc.id,
              'firstName': doc.data()['firstName'] ?? 'User',
              'currentZoneId': doc.data()['currentZoneId'] ?? 1,
            },
          )
          .toList();
    } catch (e) {
      debugPrint("Error fetching member details: $e");
      return [];
    }
  }

  // Generate an Invite Code (Section 9.7.3)
  Future<String?> generateInviteCode(String circleId) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      // Fetch current user details for the invite
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final invitedByName = userDoc.data()?['firstName'] ?? 'User';
      final invitedByPhotoUrl = userDoc.data()?['photoUrl'];

      // Fetch circle type
      final circleDoc = await _firestore
          .collection('circles')
          .doc(circleId)
          .get();
      final circleType = circleDoc.data()?['circleType'] ?? 'family';

      // Standard 6-digit alphanum code
      final String code =
          (100000 + (900000 * (DateTime.now().millisecond / 1000)))
              .toInt()
              .toString();

      await _firestore.collection('circleInvites').add({
        'circleId': circleId,
        'circleType': circleType,
        'invitedByUid': user.uid,
        'invitedByName': invitedByName,
        'invitedByPhotoUrl': invitedByPhotoUrl,
        'inviteCode': code,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(days: 7)),
        ),
      });
      return code;
    } catch (e) {
      debugPrint("Error generating code: $e");
      return null;
    }
  }

  // Join a circle using an invite code
  Future<bool> joinCircle(String code) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      // 1. Find the invite with this code
      final inviteSnapshot = await _firestore
          .collection('circleInvites')
          .where('inviteCode', isEqualTo: code)
          .where('status', isEqualTo: 'pending')
          .limit(1)
          .get();

      if (inviteSnapshot.docs.isEmpty) {
        debugPrint("Invite code not found or not pending.");
        return false;
      }

      final inviteDoc = inviteSnapshot.docs.first;
      final inviteData = inviteDoc.data();
      final Timestamp expiresAt = inviteData['expiresAt'];

      // SECURITY NOTE: Do not allow an invite to be accepted unless status is pending and now is before expiresAt.
      if (DateTime.now().isAfter(expiresAt.toDate())) {
        debugPrint("Invite has expired.");
        // Optionally update status to 'expired' here
        await inviteDoc.reference.update({'status': 'expired'});
        return false;
      }

      final String circleId = inviteData['circleId'];

      // 2. Fetch existing members to create pairwise links
      final circleDoc = await _firestore
          .collection('circles')
          .doc(circleId)
          .get();
      final List<String> existingMembers = List<String>.from(
        circleDoc.data()?['memberUids'] ?? [],
      );

      // 3. Add user to circle's member list
      await _firestore.collection('circles').doc(circleId).update({
        'memberUids': FieldValue.arrayUnion([user.uid]),
      });

      // 4. Update user's own circle list
      await _firestore.collection('users').doc(user.uid).update({
        'circleIds': FieldValue.arrayUnion([circleId]),
      });

      // 5. Create CircleLinks for each existing member and the new user
      final WriteBatch batch = _firestore.batch();
      final defaultPerms = CircleLinkModel.getDefaultPermissions();

      for (String memberUid in existingMembers) {
        if (memberUid != user.uid) {
          final linkRef = _firestore.collection('circleLinks').doc();
          batch.set(linkRef, {
            'circleId': circleId,
            'uidA': memberUid,
            'uidB': user.uid,
            'roleA': memberUid == circleDoc.data()?['createdBy']
                ? 'owner'
                : 'member',
            'roleB': 'member',
            'permissionsAtoB': defaultPerms,
            'permissionsBtoA': defaultPerms,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      await batch.commit();

      // 6. Mark invite as accepted
      await inviteDoc.reference.update({
        'status': 'accepted',
        'inviteeUid': user.uid,
        'acceptedAt': FieldValue.serverTimestamp(),
      });

      return true;
    } catch (e) {
      debugPrint("Error joining circle: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Log a circle alert (Section 4.6.5)
  Future<void> logContactAlert({
    required String fromUid,
    required String toUid,
    required String circleId,
    required String alertType,
    required int zoneId,
    required int durationMinutes,
    required String shortCopy,
    Map<String, dynamic> payload = const {},
  }) async {
    try {
      await _firestore.collection('contactAlerts').add({
        'fromUid': fromUid,
        'toUid': toUid,
        'circleId': circleId,
        'alertType': alertType,
        'createdAt': FieldValue.serverTimestamp(),
        'payload': payload,
        'zoneId': zoneId,
        'durationMinutes': durationMinutes,
        'shortCopy': shortCopy,
        'delivered': false,
      });
    } catch (e) {
      debugPrint("Error logging contact alert: $e");
    }
  }

  // Update sharing permission (Section 9.7.7)
  Future<bool> updatePermission({
    required String circleId,
    required String targetMemberUid,
    required String permissionKey,
    required bool value,
  }) async {
    final user = _auth.currentUser;
    if (user == null) return false;

    try {
      // Find the link doc
      final linkQuery = await _firestore
          .collection('circleLinks')
          .where('circleId', isEqualTo: circleId)
          .where('uidA', whereIn: [user.uid, targetMemberUid])
          .get();

      final linkDoc = linkQuery.docs.firstWhere((doc) {
        final data = doc.data();
        final String uA = data['uidA'];
        final String uB = data['uidB'];
        return (uA == user.uid && uB == targetMemberUid) ||
            (uA == targetMemberUid && uB == user.uid);
      });

      final String linkId = linkDoc.id;
      final data = linkDoc.data();

      // If current user is uidA, they control 'permissionsAtoB' (what A shares with B)
      if (data['uidA'] == user.uid) {
        await _firestore.collection('circleLinks').doc(linkId).update({
          'permissionsAtoB.$permissionKey': value,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // If current user is uidB, they control 'permissionsBtoA' (what B shares with A)
        await _firestore.collection('circleLinks').doc(linkId).update({
          'permissionsBtoA.$permissionKey': value,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      return true;
    } catch (e) {
      debugPrint("Error updating permission: $e");
      return false;
    }
  }
}
