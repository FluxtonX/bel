import 'package:cloud_firestore/cloud_firestore.dart';

class CircleLinkModel {
  final String id;
  final String circleId;
  final String uidA;
  final String uidB;
  final String roleA;
  final String roleB;
  final Map<String, dynamic> permissionsAtoB;
  final Map<String, dynamic> permissionsBtoA;
  final Timestamp createdAt;
  final Timestamp updatedAt;

  CircleLinkModel({
    required this.id,
    required this.circleId,
    required this.uidA,
    required this.uidB,
    required this.roleA,
    required this.roleB,
    required this.permissionsAtoB,
    required this.permissionsBtoA,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'circleId': circleId,
      'uidA': uidA,
      'uidB': uidB,
      'roleA': roleA,
      'roleB': roleB,
      'permissionsAtoB': permissionsAtoB,
      'permissionsBtoA': permissionsBtoA,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  factory CircleLinkModel.fromMap(String id, Map<String, dynamic> map) {
    return CircleLinkModel(
      id: id,
      circleId: map['circleId'] ?? '',
      uidA: map['uidA'] ?? '',
      uidB: map['uidB'] ?? '',
      roleA: map['roleA'] ?? 'member',
      roleB: map['roleB'] ?? 'member',
      permissionsAtoB: Map<String, dynamic>.from(map['permissionsAtoB'] ?? {}),
      permissionsBtoA: Map<String, dynamic>.from(map['permissionsBtoA'] ?? {}),
      createdAt: map['createdAt'] ?? Timestamp.now(),
      updatedAt: map['updatedAt'] ?? Timestamp.now(),
    );
  }

  static Map<String, dynamic> getDefaultPermissions() {
    return {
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
    };
  }
}
