import 'question_model.dart';


class SyncResponse {
  final bool success;
  final String userId;
  final String userExamId;
  final bool isNewUser;

  SyncResponse({
    required this.success,
    required this.userId,
    required this.userExamId,
    required this.isNewUser,
  });

  factory SyncResponse.fromJson(Map<String, dynamic> json) {
    return SyncResponse(
      success: json['success'] ?? false,
      userId: json['userId'] ?? '',
      userExamId: json['userExamId'] ?? '',
      isNewUser: json['isNewUser'] ?? false,
    );
  }
}

class FlashcardItem {
  final String questionId;
  final String text;
  final String question;
  final List<String> options;
  final String answer;
  final List<String> tags;
  final String type;
  final String source;

  FlashcardItem({
    required this.questionId,
    required this.text,
    required this.question,
    required this.options,
    required this.answer,
    required this.tags,
    required this.type,
    required this.source,
  });

  factory FlashcardItem.fromJson(Map<String, dynamic> json) {
    return FlashcardItem(
      questionId: json['questionId'] ?? '',
      text: json['text'] ?? '',
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      answer: json['answer'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      type: json['type'] ?? '',
      source: json['source'] ?? '',
    );
  }
}

class DailyFlashcardResponse {
  final bool success;
  final List<FlashcardItem> items;
  final int total;

  DailyFlashcardResponse({
    required this.success,
    required this.items,
    required this.total,
  });

  factory DailyFlashcardResponse.fromJson(Map<String, dynamic> json) {
    // Backend may return data: List or data: { items: List, total: int } or data: Map (single object)
    final rawData = json['data'];
    List<FlashcardItem> items = [];
    int total = 0;

    if (rawData is List) {
      items = rawData.map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>)).toList();
      total = items.length;
    } else if (rawData is Map) {
      final rawItems = rawData['items'] ?? rawData['flashcards'];
      if (rawItems is List) {
        items = rawItems.map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>)).toList();
        total = (rawData['total'] as int?) ?? items.length;
      } else {
        // Single object case
        items = [FlashcardItem.fromJson(rawData as Map<String, dynamic>)];
        total = 1;
      }
    }

    return DailyFlashcardResponse(
      success: json['success'] ?? false,
      items: items,
      total: total,
    );
  }
}

class FlashcardsListResponse {
  final bool success;
  final List<FlashcardItem> items;
  final int total;

  FlashcardsListResponse({
    required this.success,
    required this.items,
    required this.total,
  });

  factory FlashcardsListResponse.fromJson(Map<String, dynamic> json) {
    // Supporting standard structure: { success: bool, data: { items: [], total: 0 } }
    // Or fallback to top-level items: { success: bool, items: [], total: 0 }
    // Or single object: { success: bool, data: { ... } }
    final rawData = json['data'] ?? json;
    List<FlashcardItem> items = [];
    int total = 0;

    if (rawData is Map) {
      final rawItems = rawData['items'] ?? rawData['flashcards'] ?? (json['items'] is List ? json['items'] : null);
      if (rawItems is List) {
        items = rawItems.map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>)).toList();
        total = (rawData['total'] as int?) ?? (json['total'] as int?) ?? items.length;
      } else {
        // Check if rawData itself is a flashcard (standard data field is usually map or list)
        // If it's not a list/nested list, treat data as a single object if it looks like one
        if (rawData.containsKey('questionId') || rawData.containsKey('text')) {
           items = [FlashcardItem.fromJson(rawData as Map<String, dynamic>)];
           total = 1;
        }
      }
    } else if (rawData is List) {
      items = rawData.map((e) => FlashcardItem.fromJson(e as Map<String, dynamic>)).toList();
      total = items.length;
    }

    return FlashcardsListResponse(
      success: json['success'] ?? false,
      items: items,
      total: total,
    );
  }
}

class SaveProfileBody {
  final String? proficiencyLevel;
  final String? targetScoreGoal;
  final String? preferredStudyTime;
  final List<String>? focusAreas;
  final String? examDate;
  final int? dailyQuestionGoal;

  SaveProfileBody({
    this.proficiencyLevel,
    this.targetScoreGoal,
    this.preferredStudyTime,
    this.focusAreas,
    this.examDate,
    this.dailyQuestionGoal,
  });

  Map<String, dynamic> toJson() {
    return {
      if (proficiencyLevel != null) 'proficiencyLevel': proficiencyLevel,
      if (targetScoreGoal != null) 'targetScoreGoal': targetScoreGoal,
      if (preferredStudyTime != null) 'preferredStudyTime': preferredStudyTime,
      if (focusAreas != null) 'focusAreas': focusAreas,
      if (examDate != null) 'examDate': examDate,
      if (dailyQuestionGoal != null) 'dailyQuestionGoal': dailyQuestionGoal,
    };
  }
}

class BookmarkResponse {
  final bool success;
  final dynamic bookmark;
  final String? message;

  BookmarkResponse({
    required this.success,
    this.bookmark,
    this.message,
  });

  factory BookmarkResponse.fromJson(Map<String, dynamic> json) {
    return BookmarkResponse(
      success: json['success'] ?? false,
      bookmark: json['bookmark'],
      message: json['message'] as String?,
    );
  }
}

class Bookmark {
  final String id;
  final String questionId;
  final Question? question;

  Bookmark({required this.id, required this.questionId, this.question});

  factory Bookmark.fromJson(Map<String, dynamic> json) {
    return Bookmark(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      questionId: json['questionId'] as String? ?? '',
      question: json['question'] != null
          ? Question.fromJson(json['question'] as Map<String, dynamic>)
          : null,
    );
  }
}

/// A single bookmark entry returned by GET /api/v1/bookmarks
/// The backend returns the questionId plus a populated `questionId` object
class BookmarkItem {
  final String id;
  final String bookmarkId;
  final Question question;
  final DateTime createdAt;

  BookmarkItem({
    required this.id,
    required this.bookmarkId,
    required this.question,
    required this.createdAt,
  });

  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    // The bookmark entry has:
    // { id, userExamId, questionId: <populated Question object>, createdAt, ... }
    final rawQuestion = json['questionId'];
    final Question parsedQuestion;
    if (rawQuestion is Map<String, dynamic>) {
      parsedQuestion = Question.fromJson(rawQuestion);
    } else {
      // Fallback: entire json is the question (direct object structure)
      parsedQuestion = Question.fromJson(json);
    }

    return BookmarkItem(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      bookmarkId: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      question: parsedQuestion,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}

class BookmarksListResponse {
  final bool success;
  final List<BookmarkItem> items;
  final int total;

  BookmarksListResponse({required this.success, required this.items, required this.total});

  factory BookmarksListResponse.fromJson(Map<String, dynamic> json) {
    // Handles both: { success, items: [...], total } and { success, data: { items: [...], total } }
    final rawData = json['data'] is Map ? json['data'] as Map<String, dynamic> : json;
    final rawItems = rawData['items'] ?? json['items'] ?? [];

    return BookmarksListResponse(
      success: json['success'] ?? false,
      items: (rawItems as List<dynamic>)
          .where((e) => e != null)
          .map((e) {
            if (e is Map<String, dynamic>) return BookmarkItem.fromJson(e);
            // If it's just a string ID, create a placeholder
            return BookmarkItem(
              id: e.toString(),
              bookmarkId: e.toString(),
              question: Question(
                id: e.toString(),
                examId: '',
                content: 'Question #${e.toString().substring(0, 8)}...',
                options: [],
                correctAnswer: '',
                metadata: QuestionMetadata(category: 'Bookmarked', difficulty: 'medium', tags: []),
              ),
              createdAt: DateTime.now(),
            );
          })
          .toList(),
      total: rawData['total'] as int? ?? json['total'] as int? ?? 0,
    );
  }
}

class AttemptStartBody {
  final String? templateId;
  final String? mode;
  final int? totalQuestions;
  final List<String>? subjects;
  final String? difficulty;
  final int? duration;

  AttemptStartBody({
    this.templateId,
    this.mode,
    this.totalQuestions,
    this.subjects,
    this.difficulty,
    this.duration,
  });

  Map<String, dynamic> toJson() {
    // When a templateId is provided, backend expects both templateId and mode.
    if (templateId != null) {
      return {
        'templateId': templateId,
        if (mode != null) 'mode': mode,
      };
    }
    // Practice mode without template: send mode + optional filters
    return {
      if (mode != null) 'mode': mode,
      if (totalQuestions != null) 'totalQuestions': totalQuestions,
      if (subjects != null) 'subjects': subjects,
      if (difficulty != null) 'difficulty': difficulty,
      if (duration != null) 'duration': duration,
    };
  }
}

class AttemptPatchBody {
  final String fromQuestionId;
  final String? toQuestionId;
  final String? selectedOption;
  final bool? markedForReview;
  final int? timeDeltaSeconds;

  AttemptPatchBody({
    required this.fromQuestionId,
    required this.toQuestionId,
    this.selectedOption,
    this.markedForReview,
    this.timeDeltaSeconds,
  });

  Map<String, dynamic> toJson() {
    return {
      'fromQuestionId': fromQuestionId,
      if (toQuestionId != null) 'toQuestionId': toQuestionId,
      'selectedOption': selectedOption,
      if (markedForReview != null) 'markedForReview': markedForReview,
      if (timeDeltaSeconds != null) 'timeDeltaSeconds': timeDeltaSeconds,
    };
  }
}

class AiChatRequest {
  final String message;
  final String? sessionId;

  AiChatRequest({required this.message, this.sessionId});

  Map<String, dynamic> toJson() {
    return {
      'message': message,
      if (sessionId != null) 'sessionId': sessionId,
    };
  }
}

class AiExplainRequest {
  final String questionId;
  final String? prompt;

  AiExplainRequest({required this.questionId, this.prompt});

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      if (prompt != null) 'prompt': prompt,
      if (prompt != null) 'instruction': prompt, // sent as instruction too for backend compatibility
    };
  }
}

class AiTextResponse {
  final String text;
  final bool done;

  AiTextResponse({required this.text, required this.done});

  factory AiTextResponse.fromJson(Map<String, dynamic> json) {
    return AiTextResponse(
      text: json['text'] as String? ?? json['chunk'] as String? ?? '',
      done: json['done'] ?? false,
    );
  }
}

