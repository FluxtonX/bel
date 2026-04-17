import 'package:cloud_firestore/cloud_firestore.dart';

class ContactAlertModel {
  final String id;
  final String fromUid;
  final String toUid;
  final String circleId;
  final String
  alertType; // zone4Sustained, zone5Sustained, emergencyShare, spikeCluster
  final Timestamp createdAt;
  final Map<String, dynamic> payload;
  final int zoneId;
  final int durationMinutes;
  final String shortCopy;
  final bool delivered;
  final Timestamp? deliveredAt;

  ContactAlertModel({
    required this.id,
    required this.fromUid,
    required this.toUid,
    required this.circleId,
    required this.alertType,
    required this.createdAt,
    required this.payload,
    required this.zoneId,
    required this.durationMinutes,
    required this.shortCopy,
    this.delivered = false,
    this.deliveredAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'fromUid': fromUid,
      'toUid': toUid,
      'circleId': circleId,
      'alertType': alertType,
      'createdAt': createdAt,
      'payload': payload,
      'zoneId': zoneId,
      'durationMinutes': durationMinutes,
      'shortCopy': shortCopy,
      'delivered': delivered,
      'deliveredAt': deliveredAt,
    };
  }

  factory ContactAlertModel.fromMap(String id, Map<String, dynamic> map) {
    return ContactAlertModel(
      id: id,
      fromUid: map['fromUid'] ?? '',
      toUid: map['toUid'] ?? '',
      circleId: map['circleId'] ?? '',
      alertType: map['alertType'] ?? '',
      createdAt: map['createdAt'] ?? Timestamp.now(),
      payload: Map<String, dynamic>.from(map['payload'] ?? {}),
      zoneId: map['zoneId'] ?? 0,
      durationMinutes: map['durationMinutes'] ?? 0,
      shortCopy: map['shortCopy'] ?? '',
      delivered: map['delivered'] ?? false,
      deliveredAt: map['deliveredAt'],
    );
  }
}
