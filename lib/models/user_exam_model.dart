import 'exam_model.dart';

class UserExam {
  final String id;
  final String userId;
  final String examId;
  final bool isActive;
  final DateTime enrolledAt;
  final UserIdentity identity;
  final Exam? examDetails;
  final String? templateId;

  UserExam({
    required this.id,
    required this.userId,
    required this.examId,
    required this.isActive,
    required this.enrolledAt,
    required this.identity,
    this.examDetails,
    this.templateId,
  });

  factory UserExam.fromJson(Map<String, dynamic> json) {
    return UserExam(
      id: _toString(json['_id'] ?? json['id']),
      userId: _toString(json['userId']),
      examId: _toString(json['examId']),
      isActive: json['isActive'] as bool? ?? true,
      enrolledAt: json['enrolledAt'] != null
          ? DateTime.parse(json['enrolledAt'] as String)
          : DateTime.now(),
      identity: UserIdentity.fromJson(
          json['identity'] as Map<String, dynamic>? ?? {}),
      examDetails: json['exam'] != null
          ? Exam.fromJson(json['exam'] as Map<String, dynamic>)
          : null,
      templateId: json['templateId'] != null ? _toString(json['templateId']) : null,
    );
  }

  static String _toString(dynamic value) {
    if (value == null) return '';
    if (value is String) return value;
    if (value is Map) {
      // Handle MongoDB $oid objects or simple id/uuid fields
      if (value.containsKey('\$oid')) return value['\$oid'].toString();
      return value['id']?.toString() ??
          value['_id']?.toString() ??
          value.toString();
    }
    return value.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'examId': examId,
      'isActive': isActive,
      'enrolledAt': enrolledAt.toIso8601String(),
      'identity': identity.toJson(),
      if (examDetails != null) 'exam': examDetails!.toJson(),
      if (templateId != null) 'templateId': templateId,
    };
  }
}

class UserIdentity {
  final String provider;
  final String email;
  final String name;
  final String picture;

  UserIdentity({
    required this.provider,
    required this.email,
    required this.name,
    required this.picture,
  });

  factory UserIdentity.fromJson(Map<String, dynamic> json) {
    return UserIdentity(
      provider: UserExam._toString(json['provider']),
      email: UserExam._toString(json['email']),
      name: UserExam._toString(json['name']),
      picture: UserExam._toString(json['picture']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'provider': provider,
      'email': email,
      'name': name,
      'picture': picture,
    };
  }
}

class UserExamProfile {
  final String userExamId;
  final String? proficiencyLevel;
  final String? targetScoreGoal;
  final String? preferredStudyTime;
  final List<String>? focusAreas;
  final DateTime? examDate;
  final int dailyQuestionGoal;
  final bool onboardingCompleted;

  UserExamProfile({
    required this.userExamId,
    this.proficiencyLevel,
    this.targetScoreGoal,
    this.preferredStudyTime,
    this.focusAreas,
    this.examDate,
    this.dailyQuestionGoal = 0,
    this.onboardingCompleted = false,
  });

  factory UserExamProfile.fromJson(Map<String, dynamic> json) {
    return UserExamProfile(
      userExamId: UserExam._toString(json['userExamId'] ?? json['id']),
      proficiencyLevel: json['proficiencyLevel'] as String?,
      targetScoreGoal: json['targetScoreGoal'] as String?,
      preferredStudyTime: json['preferredStudyTime'] as String?,
      focusAreas: (json['focusAreas'] as List<dynamic>?)
          ?.map((e) => UserExam._toString(e))
          .toList(),
      examDate: json['examDate'] != null
          ? DateTime.tryParse(json['examDate'] as String)
          : null,
      dailyQuestionGoal: json['dailyQuestionGoal'] as int? ?? 0,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    // The backend uses /me/ constraints so we omit userExamId in the payload
    if (proficiencyLevel != null && proficiencyLevel!.isNotEmpty) {
      map['proficiencyLevel'] = proficiencyLevel;
    }

    if (targetScoreGoal != null && targetScoreGoal!.isNotEmpty) {
      // Standardize targetScoreGoal: backend enum expects 'HighPass' no space
      String goal = targetScoreGoal!;
      if (goal == 'High Pass' || goal == 'Mastery') goal = 'HighPass';
      if (goal == 'Pass') goal = 'Passing';
      map['targetScoreGoal'] = goal;
    }

    if (preferredStudyTime != null && preferredStudyTime!.isNotEmpty) {
      map['preferredStudyTime'] = preferredStudyTime;
    }
    if (focusAreas != null && focusAreas!.isNotEmpty) {
      map['focusAreas'] = focusAreas;
    }
    if (examDate != null) {
      map['examDate'] = examDate!.toIso8601String();
    }

    if (dailyQuestionGoal > 0) {
      map['dailyQuestionGoal'] = dailyQuestionGoal;
    }

    // Only send if true, to avoid accidentally overriding backend auto-true behavior with a default false
    if (onboardingCompleted) {
      map['onboardingCompleted'] = true;
    }

    return map;
  }
}

