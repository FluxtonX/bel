import 'package:cloud_firestore/cloud_firestore.dart';

class ReactorOutput {
  // Core Panels
  final int rest;
  final int align;
  final int reset;
  final int connect;

  // Supporting Diagnostic Panels
  final int loadIndex;
  final int riseIndex;
  final int recoveryRate;
  final int stabilityRate;
  final int loopSignature;
  final int capacityManagement;

  // Meta Scores
  final double crs;
  final int currentZoneId;
  final Timestamp timestamp;

  ReactorOutput({
    this.rest = 0,
    this.align = 0,
    this.reset = 0,
    this.connect = 0,
    this.loadIndex = 0,
    this.riseIndex = 0,
    this.recoveryRate = 0,
    this.stabilityRate = 0,
    this.loopSignature = 0,
    this.capacityManagement = 0,
    this.crs = 50.0,
    this.currentZoneId = 3,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'rest': rest,
      'align': align,
      'reset': reset,
      'connect': connect,
      'loadIndex': loadIndex,
      'riseIndex': riseIndex,
      'recoveryRate': recoveryRate,
      'stabilityRate': stabilityRate,
      'loopSignature': loopSignature,
      'capacityManagement': capacityManagement,
      'crs': crs,
      'currentZoneId': currentZoneId,
      'timestamp': timestamp,
    };
  }

  factory ReactorOutput.fromMap(Map<String, dynamic> map) {
    return ReactorOutput(
      rest: map['rest'] ?? 0,
      align: map['align'] ?? 0,
      reset: map['reset'] ?? 0,
      connect: map['connect'] ?? 0,
      loadIndex: map['loadIndex'] ?? 0,
      riseIndex: map['riseIndex'] ?? 0,
      recoveryRate: map['recoveryRate'] ?? 0,
      stabilityRate: map['stabilityRate'] ?? 0,
      loopSignature: map['loopSignature'] ?? 0,
      capacityManagement: map['capacityManagement'] ?? 0,
      crs: (map['crs'] ?? 50.0).toDouble(),
      currentZoneId: map['currentZoneId'] ?? 3,
      timestamp: map['timestamp'] ?? Timestamp.now(),
    );
  }
}
