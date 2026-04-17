import 'package:cloud_firestore/cloud_firestore.dart';

class CircleModel {
  final String id;
  final String circleName;
  final String circleType; // 'family' or 'partner'
  final String createdBy;
  final List<String> memberUids;
  final List<String> supporterUids;
  final int? maxMembers;
  final Map<String, dynamic> defaultPermissions;
  final Timestamp createdAt;
  final bool isActive;

  CircleModel({
    required this.id,
    required this.circleName,
    required this.circleType,
    required this.createdBy,
    required this.memberUids,
    this.supporterUids = const [],
    this.maxMembers,
    this.defaultPermissions = const {},
    required this.createdAt,
    this.isActive = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'circleName': circleName,
      'circleType': circleType,
      'createdBy': createdBy,
      'memberUids': memberUids,
      'supporterUids': supporterUids,
      'maxMembers': maxMembers,
      'defaultPermissions': defaultPermissions,
      'createdAt': createdAt,
      'isActive': isActive,
    };
  }

  factory CircleModel.fromMap(String id, Map<String, dynamic> map) {
    return CircleModel(
      id: id,
      circleName: map['circleName'] ?? '',
      circleType: map['circleType'] ?? 'family',
      createdBy: map['createdBy'] ?? map['ownerUid'] ?? '',
      memberUids: List<String>.from(map['memberUids'] ?? []),
      supporterUids: List<String>.from(map['supporterUids'] ?? []),
      maxMembers: map['maxMembers'],
      defaultPermissions: Map<String, dynamic>.from(
        map['defaultPermissions'] ?? {},
      ),
      createdAt: map['createdAt'] ?? Timestamp.now(),
      isActive: map['isActive'] ?? true,
    );
  }
}
