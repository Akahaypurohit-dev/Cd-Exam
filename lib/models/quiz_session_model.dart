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
      questionId: json['questionId']?.toString() ?? json['id']?.toString() ?? '',
      selectedOption: json['selectedOption']?.toString() ?? json['optionId']?.toString() ?? json['answer']?.toString(),
      timeSpent: json['timeSpent'] is int 
          ? json['timeSpent'] as int 
          : (json['timeSpent'] != null ? int.tryParse(json['timeSpent'].toString()) : null),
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
  final String? templateId;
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
    this.templateId,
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
    final data =
        json['data'] is Map ? json['data'] as Map<String, dynamic> : json;
    final result =
        json['result'] is Map ? json['result'] as Map<String, dynamic> : null;
    final attemptData =
        data['attempt'] is Map ? data['attempt'] as Map<String, dynamic> : null;

    return QuizSession(
      id: _extractId(json),
      userId: (data['userId'] ?? attemptData?['userId'] ?? json['userId']) as String? ?? '',
      examId: (data['examId'] ?? attemptData?['examId'] ?? json['examId']) as String? ?? '',
      category: (data['category'] ?? attemptData?['category'] ?? json['category']) as String?,
      difficulty: (data['difficulty'] ?? attemptData?['difficulty'] ?? json['difficulty']) as String?,
      templateId: (data['templateId'] ?? attemptData?['templateId'] ?? json['templateId']) as String?,
      questionCount: (result?['totalQuestions'] as num?)?.toInt() ??
          (data['totalQuestions'] as num?)?.toInt() ??
          (attemptData?['totalQuestions'] as num?)?.toInt() ??
          (json['totalQuestions'] as num?)?.toInt() ??
          (json['questionCount'] as num?)?.toInt() ??
          (data['questions'] as List?)?.length ??
          (attemptData?['questions'] as List?)?.length ??
          (json['questions'] as List?)?.length ??
          0,
      questions: (data['questions'] ?? attemptData?['questions'] ?? json['questions'] as List?)
              ?.map((e) => Question.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<Question>() ??
          [],
      answers: (() {
        final ansData = data['answers'] ?? attemptData?['answers'] ?? json['answers'] ??
                        data['responses'] ?? attemptData?['responses'] ?? json['responses'];
        
        List<SubmittedAnswer> parsedAnswers = [];

        if (ansData is List) {
          parsedAnswers = ansData
              .map((e) => SubmittedAnswer.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<SubmittedAnswer>();
        } else if (ansData is Map) {
          parsedAnswers = ansData.entries.map((e) {
            if (e.value is Map) {
              return SubmittedAnswer.fromJson(e.value as Map<String, dynamic>);
            } else {
              return SubmittedAnswer(
                  questionId: e.key, selectedOption: e.value?.toString());
            }
          }).toList();
        }

        if (parsedAnswers.isEmpty) {
          final qData = data['questions'] ?? attemptData?['questions'] ?? json['questions'];
          if (qData is List) {
            for (var q in qData) {
              if (q is Map) {
                final selectedInfo = q['selectedOption'] ?? q['userAnswer'] ?? q['answer'];
                if (selectedInfo != null) {
                  parsedAnswers.add(SubmittedAnswer(
                    questionId: q['_id']?.toString() ?? q['id']?.toString() ?? '',
                    selectedOption: selectedInfo.toString(),
                    timeSpent: q['timeSpent'] is int ? q['timeSpent'] : 
                               (q['timeSpent'] != null ? int.tryParse(q['timeSpent'].toString()) : null),
                  ));
                }
              }
            }
          }
        }

        return parsedAnswers;
      })(),
      startTime: (data['startedAt'] ??
                  attemptData?['startedAt'] ??
                  data['startTime'] ??
                  attemptData?['startTime'] ??
                  json['startedAt'] ??
                  json['startTime'] ??
                  json['startedAtServer']) !=
              null
          ? DateTime.tryParse((data['startedAt'] ??
                  attemptData?['startedAt'] ??
                  data['startTime'] ??
                  attemptData?['startTime'] ??
                  json['startedAt'] ??
                  json['startTime'] ??
                  json['startedAtServer'])?.toString() ?? '') ??
              DateTime.now()
          : DateTime.now(),
      endTime: (result?['submittedAt'] ??
                  data['submittedAt'] ??
                  attemptData?['submittedAt'] ??
                  json['submittedAt'] ??
                  json['endTime'] ??
                  json['evaluatedAtServer']) !=
              null
          ? DateTime.tryParse((result?['submittedAt'] ??
              data['submittedAt'] ??
              attemptData?['submittedAt'] ??
              json['submittedAt'] ??
              json['endTime'] ??
              json['evaluatedAtServer'])?.toString() ?? '')
          : null,
      expiresAt:
          (data['expiresAt'] ?? attemptData?['expiresAt'] ?? json['expiresAt'] ?? json['expiresAtServer']) !=
                  null
              ? DateTime.tryParse((data['expiresAt'] ??
                  attemptData?['expiresAt'] ??
                  json['expiresAt'] ??
                  json['expiresAtServer'])?.toString() ?? '')
              : null,
      durationSeconds:
          (data['durationSeconds'] ?? attemptData?['durationSeconds'] ?? json['durationSeconds'] as num?)?.toInt(),
      score: (result?['percentage'] ??
                  data['percentage'] ??
                  attemptData?['percentage'] ??
                  json['percentage'] ??
                  json['score']) !=
              null
          ? (result?['percentage'] ??
                  data['percentage'] ??
                  attemptData?['percentage'] ??
                  json['percentage'] ??
                  json['score'] as num)
              .toDouble()
          : null,
      // Server result fields
      correct:
          (result?['correct'] ?? data['correct'] ?? attemptData?['correct'] ?? json['correct'] as num?)
              ?.toInt(),
      wrong:
          (result?['wrong'] ?? data['wrong'] ?? attemptData?['wrong'] ?? json['wrong'] as num?)?.toInt(),
      skipped:
          (result?['skipped'] ?? data['skipped'] ?? attemptData?['skipped'] ?? json['skipped'] as num?)
              ?.toInt(),
      percentage: (result?['percentage'] ??
              data['percentage'] ??
              attemptData?['percentage'] ??
              json['percentage'] as num?)
          ?.toDouble(),
      timeTakenSeconds: (result?['timeTakenSeconds'] ??
              data['timeTakenSeconds'] ??
              attemptData?['timeTakenSeconds'] ??
              json['timeTakenSeconds'] as num?)
          ?.toInt(),
      submittedAt: (result?['submittedAt'] ??
                  data['submittedAt'] ??
                  attemptData?['submittedAt'] ??
                  json['submittedAt'] ??
                  json['evaluatedAtServer']) !=
              null
          ? DateTime.tryParse((result?['submittedAt'] ??
              data['submittedAt'] ??
              attemptData?['submittedAt'] ??
              json['submittedAt'] ??
              json['evaluatedAtServer'])?.toString() ?? '')
          : null,
      perQuestion: (result?['perQuestion'] ??
                  data['perQuestion'] ??
                  attemptData?['perQuestion'] ??
                  json['perQuestion'] ??
                  result?['breakdown'] ??
                  data['breakdown'] ??
                  attemptData?['breakdown'] ??
                  json['breakdown'] as List?)
              ?.map(
                  (e) => PerQuestionResult.fromJson(e as Map<String, dynamic>))
              .toList()
              .cast<PerQuestionResult>() ??
          [],
      status: (data['status'] ?? attemptData?['status'] ?? json['status'])?.toString() ?? 'in_progress',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'examId': examId,
      if (category != null) 'category': category,
      if (difficulty != null) 'difficulty': difficulty,
      if (templateId != null) 'templateId': templateId,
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
    String? templateId,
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
      templateId: templateId ?? this.templateId,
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
    // Convert common ObjectId representations into a string.
    String? toIdString(dynamic v) {
      if (v == null) return null;
      if (v is String) {
        final s = v.trim();
        return s.isEmpty ? null : s;
      }
      if (v is Map) {
        // Mongo Extended JSON can be: { "$oid": "..." }
        final oid = v['\$oid'] ?? v['oid'];
        if (oid != null) return oid.toString();
      }
      final s = v.toString().trim();
      return s.isEmpty ? null : s;
    }

    bool looksLikeObjectId(String s) {
      // Mongo ObjectId is 24 hex chars. We accept slightly more leniently.
      final cleaned = s.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
      return cleaned.length >= 20 && cleaned.length <= 32;
    }

    String? tryCandidate(dynamic v) {
      final str = toIdString(v);
      if (str == null) return null;
      return looksLikeObjectId(str) ? str : null;
    }

    // ---- 1) Fast paths (most common) ---------------------------------------
    // Local cached sessions: { _id: "<attemptId>", ... }
    final localTopId = tryCandidate(
        json['_id'] ?? json['id'] ?? json['attemptId'] ?? json['quizId']);
    if (localTopId != null) return localTopId;

    final data = json['data'];
    if (data is Map) {
      // Submit/start responses may contain data.attemptId directly.
      final directAttemptId = tryCandidate(
        data['attemptId'] ?? data['_id'] ?? data['id'] ?? data['quizId'],
      );
      if (directAttemptId != null) return directAttemptId;

      // GET /attempts/{id} shape includes: data.attempt.id (and data.attempt._id)
      final attempt = data['attempt'];
      if (attempt is Map) {
        final attemptIdFromAttempt = tryCandidate(
          attempt['id'] ?? attempt['_id'] ?? attempt['attemptId'],
        );
        if (attemptIdFromAttempt != null) return attemptIdFromAttempt;
      }
    }

    // ---- 2) Context-aware recursive search -------------------------------
    // We must NOT pick question ids, so we only accept key 'id' / '_id' when
    // we're inside a map whose key name is 'attempt'.
    String? idCandidate;
    bool search(dynamic node, {bool inAttempt = false}) {
      if (idCandidate != null) return true;
      if (node is Map) {
        for (final entry in node.entries) {
          final key = entry.key.toString();
          final value = entry.value;

          if (key == 'attemptId' || key == 'quizId') {
            final c = tryCandidate(value);
            if (c != null) {
              idCandidate = c;
              return true;
            }
          }

          final nextInAttempt = inAttempt || key == 'attempt';

          if ((key == 'id' || key == '_id') && nextInAttempt) {
            final c = tryCandidate(value);
            if (c != null) {
              idCandidate = c;
              return true;
            }
          }

          if (value is Map || value is List) {
            if (search(value, inAttempt: nextInAttempt)) return true;
          }
        }
      } else if (node is List) {
        for (final item in node) {
          if (item is Map || item is List) {
            if (search(item, inAttempt: inAttempt)) return true;
          }
        }
      }
      return false;
    }

    search(json);
    return idCandidate ?? '';
  }
}

