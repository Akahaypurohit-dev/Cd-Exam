/// User Information Model
///
/// Represents detailed user information and preferences
class UserInfo {
  final String id;
  final String firebaseUid;
  final String? displayName;
  final String? examId;
  final DateTime? examTargetDate;
  final Map<String, dynamic>? practiceSchedule;
  final Map<String, dynamic>? subjectMastery;
  final List<String>? subjectsToFocus;
  final double? confidenceLevel; // 1-10
  final bool isOnboardingComplete;
  final Map<String, dynamic>? preferences;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserInfo({
    required this.id,
    required this.firebaseUid,
    this.displayName,
    this.examId,
    this.examTargetDate,
    this.practiceSchedule,
    this.subjectMastery,
    this.subjectsToFocus,
    this.confidenceLevel,
    this.isOnboardingComplete = false,
    this.preferences,
    required this.createdAt,
    required this.updatedAt,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      firebaseUid: json['firebaseUid']?.toString() ?? '',
      displayName: json['displayName']?.toString(),
      examId: json['examId']?.toString(),
      examTargetDate: json['examTargetDate'] != null
          ? DateTime.tryParse(json['examTargetDate'].toString())
          : null,
      practiceSchedule: json['practiceSchedule'] as Map<String, dynamic>?,
      subjectMastery: json['subjectMastery'] as Map<String, dynamic>?,
      subjectsToFocus: (json['subjectsToFocus'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      confidenceLevel: json['confidenceLevel'] != null
          ? (json['confidenceLevel'] as num).toDouble()
          : null,
      isOnboardingComplete: json['isOnboardingComplete'] as bool? ?? json['isOnboardingCompleted'] as bool? ?? false,
      preferences: json['preferences'] as Map<String, dynamic>?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'firebaseUid': firebaseUid,
      if (displayName != null) 'displayName': displayName,
      if (examId != null) 'examId': examId,
      if (examTargetDate != null)
        'examTargetDate': examTargetDate!.toIso8601String(),
      if (practiceSchedule != null) 'practiceSchedule': practiceSchedule,
      if (subjectMastery != null) 'subjectMastery': subjectMastery,
      if (subjectsToFocus != null) 'subjectsToFocus': subjectsToFocus,
      if (confidenceLevel != null) 'confidenceLevel': confidenceLevel,
      'isOnboardingComplete': isOnboardingComplete,
      if (preferences != null) 'preferences': preferences,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  @override
  String toString() =>
      'UserInfo(id: $id, displayName: $displayName, examId: $examId)';

  UserInfo copyWith({
    String? id,
    String? firebaseUid,
    String? displayName,
    String? examId,
    DateTime? examTargetDate,
    Map<String, dynamic>? practiceSchedule,
    Map<String, dynamic>? subjectMastery,
    List<String>? subjectsToFocus,
    double? confidenceLevel,
    bool? isOnboardingComplete,
    Map<String, dynamic>? preferences,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserInfo(
      id: id ?? this.id,
      firebaseUid: firebaseUid ?? this.firebaseUid,
      displayName: displayName ?? this.displayName,
      examId: examId ?? this.examId,
      examTargetDate: examTargetDate ?? this.examTargetDate,
      practiceSchedule: practiceSchedule ?? this.practiceSchedule,
      subjectMastery: subjectMastery ?? this.subjectMastery,
      subjectsToFocus: subjectsToFocus ?? this.subjectsToFocus,
      confidenceLevel: confidenceLevel ?? this.confidenceLevel,
      isOnboardingComplete: isOnboardingComplete ?? this.isOnboardingComplete,
      preferences: preferences ?? this.preferences,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

