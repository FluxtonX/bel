import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String firstName;
  final String ageGroup;
  final bool baselineCompleted;
  final String baselineQuizType;
  final int baselineZoneId;
  final double baselineBSS;
  final Timestamp? baselineCompletedAt;
  final Timestamp?
  retakeEligibleAt; // Saved at quiz submission = completedAt + 90 days

  // Internal only counts
  final int secureCount;
  final int anxiousCount;
  final int avoidantCount;
  final double securePercent;
  final double anxiousPercent;
  final double avoidantPercent;

  final String primaryRegChannel;
  final String secondaryRegChannel;
  final bool isCalibrating;
  final Timestamp? calibrationStartAt;
  final Timestamp? calibrationEndsAt;

  final int currentZoneId;
  final int selectedMessageIndex; // Added to store question-based message
  final Timestamp? lastZoneUpdatedAt;

  final Map<String, dynamic> selectedPanels;
  final Map<String, dynamic> notificationSettings;
  final String? linkedUid;
  final bool shareDashboard;
  final bool shareAlerts;
  final bool? emergencyShare;
  final String? fcmToken; // Added for Push Notifications

  UserModel({
    required this.uid,
    required this.firstName,
    this.ageGroup = 'Baseline',
    this.baselineCompleted = false,
    this.baselineQuizType = 'Baseline',
    this.baselineZoneId = 1,
    this.baselineBSS = 0.0,
    this.baselineCompletedAt,
    this.retakeEligibleAt,
    this.secureCount = 0,
    this.anxiousCount = 0,
    this.avoidantCount = 0,
    this.securePercent = 0.0,
    this.anxiousPercent = 0.0,
    this.avoidantPercent = 0.0,
    this.primaryRegChannel = '',
    this.secondaryRegChannel = '',
    this.isCalibrating = false,
    this.calibrationStartAt,
    this.calibrationEndsAt,
    this.currentZoneId = 1,
    this.selectedMessageIndex = 0,
    this.lastZoneUpdatedAt,
    this.selectedPanels = const {},
    this.notificationSettings = const {},
    this.linkedUid,
    this.shareDashboard = false,
    this.shareAlerts = false,
    this.emergencyShare,
    this.fcmToken,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'firstName': firstName,
      'ageGroup': ageGroup,
      'baselineCompleted': baselineCompleted,
      'baselineQuizType': baselineQuizType,
      'baselineZoneId': baselineZoneId,
      'baselineBSS': baselineBSS,
      'baselineCompletedAt': baselineCompletedAt,
      'retakeEligibleAt': retakeEligibleAt,
      'secureCount': secureCount,
      'anxiousCount': anxiousCount,
      'avoidantCount': avoidantCount,
      'securePercent': securePercent,
      'anxiousPercent': anxiousPercent,
      'avoidantPercent': avoidantPercent,
      'primaryRegChannel': primaryRegChannel,
      'secondaryRegChannel': secondaryRegChannel,
      'isCalibrating': isCalibrating,
      'calibrationStartAt': calibrationStartAt,
      'calibrationEndsAt': calibrationEndsAt,
      'currentZoneId': currentZoneId,
      'selectedMessageIndex': selectedMessageIndex,
      'lastZoneUpdatedAt': lastZoneUpdatedAt ?? FieldValue.serverTimestamp(),
      'selectedPanels': selectedPanels,
      'notificationSettings': notificationSettings,
      'linkedUid': linkedUid,
      'shareDashboard': shareDashboard,
      'shareAlerts': shareAlerts,
      'emergencyShare': emergencyShare,
      'fcmToken': fcmToken,
    };
  }

  factory UserModel.fromDocument(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      firstName: data['firstName'] ?? '',
      ageGroup: data['ageGroup'] ?? 'Adult',
      baselineCompleted: data['baselineCompleted'] ?? false,
      baselineQuizType: data['baselineQuizType'] ?? 'Standard',
      baselineZoneId: data['baselineZoneId'] ?? 1,
      baselineBSS: (data['baselineBSS'] ?? 0.0).toDouble(),
      baselineCompletedAt: data['baselineCompletedAt'],
      retakeEligibleAt: data['retakeEligibleAt'],
      secureCount: data['secureCount'] ?? 0,
      anxiousCount: data['anxiousCount'] ?? 0,
      avoidantCount: data['avoidantCount'] ?? 0,
      securePercent: (data['securePercent'] ?? 0.0).toDouble(),
      anxiousPercent: (data['anxiousPercent'] ?? 0.0).toDouble(),
      avoidantPercent: (data['avoidantPercent'] ?? 0.0).toDouble(),
      primaryRegChannel: data['primaryRegChannel'] ?? '',
      secondaryRegChannel: data['secondaryRegChannel'] ?? '',
      isCalibrating: data['isCalibrating'] ?? false,
      calibrationStartAt: data['calibrationStartAt'],
      calibrationEndsAt: data['calibrationEndsAt'],
      currentZoneId: data['currentZoneId'] ?? 1,
      selectedMessageIndex: data['selectedMessageIndex'] ?? 0,
      lastZoneUpdatedAt: data['lastZoneUpdatedAt'],
      selectedPanels: data['selectedPanels'] ?? {},
      notificationSettings: data['notificationSettings'] ?? {},
      linkedUid: data['linkedUid'],
      shareDashboard: data['shareDashboard'] ?? false,
      shareAlerts: data['shareAlerts'] ?? false,
      emergencyShare: data['emergencyShare'],
      fcmToken: data['fcmToken'],
    );
  }
}
