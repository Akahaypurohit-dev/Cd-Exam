import 'question_model.dart';

/// Per-Question result after submission (from SubmitResponse.perQuestion)
class PerQuestionResult {
  final String questionId;
  final String? selectedOption;
  final String correctOption;
  final bool isCorrect;
  final int timeSpent;
  final String? explanation;

  PerQuestionResult({
    required this.questionId,
    this.selectedOption,
    required this.correctOption,
    required this.isCorrect,
    required this.timeSpent,
    this.explanation,
  });

  factory PerQuestionResult.fromJson(Map<String, dynamic> json) {
    // Evaluation response fields: questionId, selectedOption, correctOption, isCorrect, timeSpent, explanation
    return PerQuestionResult(
      questionId: json['questionId'] as String? ?? '',
      selectedOption: json['selectedOption'] as String?,
      correctOption: json['correctOption'] as String? ?? '',
      isCorrect: json['isCorrect'] == true,
      timeSpent: (json['timeSpent'] as num?)?.toInt() ?? 0,
      explanation: json['explanation'] as String?,
    );
  }
}

/// Submitted Answer Model
///
/// Represents a user's answer to a specific question
class SubmittedAnswer {
  final String questionId;
  final String? selectedOption; // Option key, null if not answered
  final int? timeSpent; // Total time in seconds

  SubmittedAnswer({
    required this.questionId,
    this.selectedOption,
    this.timeSpent,
  });

  factory SubmittedAnswer.fromJson(Map<String, dynamic> json) {
    return SubmittedAnswer(
      questionId: json['questionId'] as String,
      selectedOption: json['selectedOption'] as String?,
      timeSpent: json['timeSpent'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      if (selectedOption != null) 'selectedOption': selectedOption,
      if (timeSpent != null) 'timeSpent': timeSpent,
    };
  }
}

/// Quiz Session Model
///
/// Represents an active or completed quiz session
class QuizSession {
  final String id;
  final String userId;
  final String examId;
  final String? category;
  final String? difficulty;
  final int questionCount;
  final List<Question> questions;
  final List<SubmittedAnswer> answers;
  final DateTime startTime;
  final DateTime? endTime;
  final DateTime? expiresAt;
  final int? durationSeconds;
  final double? score; // Percentage or numeric score

  // --- Server-returned result fields (from SubmitResponse) ---
  final int? correct;
  final int? wrong;
  final int? skipped;
  final double? percentage;
  final int? timeTakenSeconds;
  final DateTime? submittedAt;
  final List<PerQuestionResult> perQuestion;

  final String status; // in_progress, completed

  QuizSession({
    required this.id,
    required this.userId,
    required this.examId,
    this.category,
    this.difficulty,
    required this.questionCount,
    required this.questions,
    required this.answers,
    required this.startTime,
    this.endTime,
    this.expiresAt,
    this.durationSeconds,
    this.score,
    this.correct,
    this.wrong,
    this.skipped,
    this.percentage,
    this.timeTakenSeconds,
    this.submittedAt,
    this.perQuestion = const [],
    required this.status,
  });

  factory QuizSession.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;
    final result = json['result'] is Map ? json['result'] as Map<String, dynamic> : null;

    return QuizSession(
      id: _extractId(json),
      userId: (data['userId'] ?? json['userId']) as String? ?? '',
      examId: (data['examId'] ?? json['examId']) as String? ?? '',
      category: (data['category'] ?? json['category']) as String?,
      difficulty: (data['difficulty'] ?? json['difficulty']) as String?,
      questionCount: (result?['totalQuestions'] as num?)?.toInt() ??
          (data['totalQuestions'] as num?)?.toInt() ??
          (json['totalQuestions'] as num?)?.toInt() ??
          (json['questionCount'] as num?)?.toInt() ??
          (data['questions'] as List?)?.length ??
          (json['questions'] as List?)?.length ??
          0,
      questions: (data['questions'] ?? json['questions'] as List?)
              ?.map((e) => Question.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<Question>() ??
          [],
      answers: (data['answers'] ?? json['answers'] as List?)
              ?.map((e) => SubmittedAnswer.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<SubmittedAnswer>() ??
          [],
      startTime: (data['startedAt'] ?? data['startTime'] ?? json['startedAt'] ?? json['startTime'] ?? json['startedAtServer']) != null
          ? DateTime.tryParse((data['startedAt'] ?? data['startTime'] ?? json['startedAt'] ?? json['startTime'] ?? json['startedAtServer']) as String) ?? DateTime.now()
          : DateTime.now(),
      endTime: (result?['submittedAt'] ?? data['submittedAt'] ?? json['submittedAt'] ?? json['endTime'] ?? json['evaluatedAtServer']) != null
          ? DateTime.tryParse((result?['submittedAt'] ?? data['submittedAt'] ?? json['submittedAt'] ?? json['endTime'] ?? json['evaluatedAtServer']) as String)
          : null,
      expiresAt: (data['expiresAt'] ?? json['expiresAt'] ?? json['expiresAtServer']) != null
          ? DateTime.tryParse((data['expiresAt'] ?? json['expiresAt'] ?? json['expiresAtServer']) as String)
          : null,
      durationSeconds: (data['durationSeconds'] ?? json['durationSeconds'] as num?)?.toInt(),
      score: (result?['percentage'] ?? data['percentage'] ?? json['percentage'] ?? json['score']) != null
          ? (result?['percentage'] ?? data['percentage'] ?? json['percentage'] ?? json['score'] as num).toDouble()
          : null,
      // Server result fields
      correct: (result?['correct'] ?? data['correct'] ?? json['correct'] as num?)?.toInt(),
      wrong: (result?['wrong'] ?? data['wrong'] ?? json['wrong'] as num?)?.toInt(),
      skipped: (result?['skipped'] ?? data['skipped'] ?? json['skipped'] as num?)?.toInt(),
      percentage: (result?['percentage'] ?? data['percentage'] ?? json['percentage'] as num?)?.toDouble(),
      timeTakenSeconds: (result?['timeTakenSeconds'] ?? data['timeTakenSeconds'] ?? json['timeTakenSeconds'] as num?)?.toInt(),
      submittedAt: (result?['submittedAt'] ?? data['submittedAt'] ?? json['submittedAt'] ?? json['evaluatedAtServer']) != null
          ? DateTime.tryParse((result?['submittedAt'] ?? data['submittedAt'] ?? json['submittedAt'] ?? json['evaluatedAtServer']) as String)
          : null,
      perQuestion: (result?['perQuestion'] ?? 
                    data['perQuestion'] ?? 
                    json['perQuestion'] ?? 
                    result?['breakdown'] ?? 
                    data['breakdown'] ?? 
                    json['breakdown'] as List?)
              ?.map(
                  (e) => PerQuestionResult.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<PerQuestionResult>() ??
          [],
      status: (data['status'] ?? json['status'] ?? 'in_progress') as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'examId': examId,
      if (category != null) 'category': category,
      if (difficulty != null) 'difficulty': difficulty,
      'questionCount': questionCount,
      'questions': questions.map((e) => e.toJson()).toList(),
      'answers': answers.map((e) => e.toJson()).toList(),
      'startTime': startTime.toIso8601String(),
      if (endTime != null) 'endTime': endTime!.toIso8601String(),
      if (expiresAt != null) 'expiresAt': expiresAt!.toIso8601String(),
      if (durationSeconds != null) 'durationSeconds': durationSeconds,
      if (score != null) 'score': score,
      'status': status,
    };
  }

  bool get isCompleted => status == 'completed';
  bool get isInProgress => status == 'in_progress';

  /// Number of correct answers — prefers server result, falls back to local calculation
  int get correctAnswersCount {
    if (correct != null) return correct!;
    int localCorrect = 0;
    for (var question in questions) {
      final answer = answers.firstWhere(
        (a) => a.questionId == question.id,
        orElse: () => SubmittedAnswer(questionId: question.id),
      );
      if (answer.selectedOption == question.correctAnswer) {
        localCorrect++;
      }
    }
    return localCorrect;
  }

  /// Number of wrong answers — prefers server result, falls back to local calculation
  int get wrongAnswersCount {
    if (wrong != null) return wrong!;
    return questionCount - correctAnswersCount;
  }

  /// Total time taken in seconds — prefers server result, falls back to local tracking
  int get durationSecondsValue {
    if (timeTakenSeconds != null) return timeTakenSeconds!;
    if (durationSeconds != null) return durationSeconds!;
    if (endTime != null) return endTime!.difference(startTime).inSeconds;
    return 0;
  }

  @override
  String toString() =>
      'QuizSession(id: $id, status: $status, questions: ${questions.length})';

  /// Helper to convert session to QuestionResult list for the review screen
  /// (Avoids duplicating mapping logic in multiple screens)
  List<dynamic> buildQuestionResults() {
    // If we have server-side perQuestion data, use it for explanations
    final serverPerQ = {for (var pq in perQuestion) pq.questionId: pq};

    return questions.map((question) {
      final serverQ = serverPerQ[question.id];
      final userAnswer = answers.firstWhere(
        (a) => a.questionId == question.id,
        orElse: () => SubmittedAnswer(questionId: question.id),
      );

      final correctOpt = serverQ?.correctOption ?? question.correctAnswer;
      final selectedOpt = serverQ?.selectedOption ?? userAnswer.selectedOption;
      final isCorrect = serverQ?.isCorrect ?? (selectedOpt == correctOpt);
      final explanation = serverQ?.explanation ??
          question.explanation ??
          'No explanation available';

      // We return a map that matches the QuestionResult constructor to avoid dependency issues
      return {
        'id': question.id.hashCode,
        'text': question.content,
        'correctOptionId': correctOpt,
        'selectedOptionId': selectedOpt,
        'isCorrect': isCorrect,
        'isSaved': false,
        'explanation': explanation,
        'options': question.options
            .map((opt) => {'id': opt.key, 'text': opt.text})
            .toList(),
        'category': question.metadata.category,
      };
    }).toList();
  }

  QuizSession copyWith({
    String? id,
    String? userId,
    String? examId,
    String? category,
    String? difficulty,
    int? questionCount,
    List<Question>? questions,
    List<SubmittedAnswer>? answers,
    DateTime? startTime,
    DateTime? endTime,
    double? score,
    int? correct,
    int? wrong,
    int? skipped,
    double? percentage,
    int? timeTakenSeconds,
    DateTime? submittedAt,
    List<PerQuestionResult>? perQuestion,
    String? status,
  }) {
    return QuizSession(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      examId: examId ?? this.examId,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      questionCount: questionCount ?? this.questionCount,
      questions: questions ?? this.questions,
      answers: answers ?? this.answers,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      expiresAt: expiresAt ?? this.expiresAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      score: score ?? this.score,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      skipped: skipped ?? this.skipped,
      percentage: percentage ?? this.percentage,
      timeTakenSeconds: timeTakenSeconds ?? this.timeTakenSeconds,
      submittedAt: submittedAt ?? this.submittedAt,
      perQuestion: perQuestion ?? this.perQuestion,
      status: status ?? this.status,
    );
  }

  static String _extractId(Map<String, dynamic> json) {
    // ── Priority 1: data.attemptId ────────────────────────────────────────────
    // The /attempts POST response shape is: { success, data: { attemptId, ... } }
    // Check this first so the ID is never missed.
    if (json['data'] is Map) {
      final d = json['data'] as Map<String, dynamic>;
      final aid = d['attemptId'] ?? d['_id'] ?? d['id'] ?? d['quizId'];
      if (aid != null && aid.toString().isNotEmpty) return aid.toString();
    }

    // ── Priority 2: Top-level fields ─────────────────────────────────────────
    final topId = json['_id'] ?? json['id'] ?? json['attemptId'] ?? json['quizId'];
    if (topId != null && topId.toString().isNotEmpty) return topId.toString();

    // ── Priority 3: Other inner wrapper keys ─────────────────────────────────
    for (final key in ['result', 'item', 'attempt']) {
      if (json[key] is Map) {
        final inner = json[key] as Map<String, dynamic>;
        final innerId = inner['_id'] ?? inner['id'] ?? inner['attemptId'] ?? inner['quizId'];
        if (innerId != null && innerId.toString().isNotEmpty) return innerId.toString();
      }
    }

    // ── Priority 4: data is a raw ID string ──────────────────────────────────
    if (json['data'] is String && json['data'].toString().length >= 20) {
      return json['data'].toString();
    }

    return '';
  }
}
