import 'package:cloud_firestore/cloud_firestore.dart';

class InviteModel {
  final String id;
  final String circleId;
  final String circleType;
  final String invitedByUid;
  final String invitedByName;
  final String? invitedByPhotoUrl;
  final String? inviteeEmail;
  final String? inviteePhone;
  final String? inviteeUid;
  final String? inviteCode;
  final String status; // pending, accepted, declined, revoked, expired
  final Timestamp createdAt;
  final Timestamp expiresAt;
  final Timestamp? acceptedAt;
  final Timestamp? declinedAt;
  final Timestamp? revokedAt;

  InviteModel({
    required this.id,
    required this.circleId,
    required this.circleType,
    required this.invitedByUid,
    required this.invitedByName,
    this.invitedByPhotoUrl,
    this.inviteeEmail,
    this.inviteePhone,
    this.inviteeUid,
    this.inviteCode,
    required this.status,
    required this.createdAt,
    required this.expiresAt,
    this.acceptedAt,
    this.declinedAt,
    this.revokedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'circleId': circleId,
      'circleType': circleType,
      'invitedByUid': invitedByUid,
      'invitedByName': invitedByName,
      'invitedByPhotoUrl': invitedByPhotoUrl,
      'inviteeEmail': inviteeEmail,
      'inviteePhone': inviteePhone,
      'inviteeUid': inviteeUid,
      'inviteCode': inviteCode,
      'status': status,
      'createdAt': createdAt,
      'expiresAt': expiresAt,
      'acceptedAt': acceptedAt,
      'declinedAt': declinedAt,
      'revokedAt': revokedAt,
    };
  }

  factory InviteModel.fromMap(String id, Map<String, dynamic> map) {
    return InviteModel(
      id: id,
      circleId: map['circleId'] ?? '',
      circleType: map['circleType'] ?? '',
      invitedByUid: map['invitedByUid'] ?? '',
      invitedByName: map['invitedByName'] ?? '',
      invitedByPhotoUrl: map['invitedByPhotoUrl'],
      inviteeEmail: map['inviteeEmail'],
      inviteePhone: map['inviteePhone'],
      inviteeUid: map['inviteeUid'],
      inviteCode: map['inviteCode'],
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      expiresAt: map['expiresAt'] ?? Timestamp.now(),
      acceptedAt: map['acceptedAt'],
      declinedAt: map['declinedAt'],
      revokedAt: map['revokedAt'],
    );
  }
}
