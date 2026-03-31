/// Question Option Model
///
/// Represents a single option for a multiple-choice question
class QuestionOption {
  final String key; // A, B, C, D
  final String text;

  QuestionOption({
    required this.key,
    required this.text,
  });

  factory QuestionOption.fromJson(Map<String, dynamic> json) {
    return QuestionOption(
      key: json['key'] as String,
      text: json['text'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'text': text,
    };
  }

  @override
  String toString() => 'QuestionOption(key: $key, text: $text)';

  QuestionOption copyWith({
    String? key,
    String? text,
  }) {
    return QuestionOption(
      key: key ?? this.key,
      text: text ?? this.text,
    );
  }
}

/// Question Metadata Model
///
/// Contains categorization and difficulty information for a question
class QuestionMetadata {
  final String category;
  final String difficulty; // easy, medium, hard
  final List<String> tags;

  QuestionMetadata({
    required this.category,
    required this.difficulty,
    required this.tags,
  });

  factory QuestionMetadata.fromJson(Map<String, dynamic> json) {
    return QuestionMetadata(
      category: json['category'] as String,
      difficulty: json['difficulty'] as String,
      tags: (json['tags'] as List<dynamic>).map((e) => e as String).toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'difficulty': difficulty,
      'tags': tags,
    };
  }

  @override
  String toString() =>
      'QuestionMetadata(category: $category, difficulty: $difficulty, tags: $tags)';

  QuestionMetadata copyWith({
    String? category,
    String? difficulty,
    List<String>? tags,
  }) {
    return QuestionMetadata(
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      tags: tags ?? this.tags,
    );
  }
}

/// Question Model
///
/// Represents a complete question with options, answer, and metadata
class Question {
  final String id;
  final String examId;
  final String content;
  final List<QuestionOption> options;
  final String correctAnswer; // Option key
  final String? explanation;
  final QuestionMetadata metadata;

  Question({
    required this.id,
    required this.examId,
    required this.content,
    required this.options,
    required this.correctAnswer,
    this.explanation,
    required this.metadata,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    // Parse options and map 'isCorrect' if available
    final rawOptions = json['options'] as List<dynamic>? ?? [];
    List<QuestionOption> parsedOptions = [];
    String correctKey = '';

    for (int i = 0; i < rawOptions.length; i++) {
      final optRaw = rawOptions[i];
      final String generatedKey =
          String.fromCharCode(65 + i); // 'A', 'B', 'C', 'D'...

      if (optRaw is String) {
        parsedOptions.add(QuestionOption(
          key: generatedKey,
          text: optRaw,
        ));
      } else if (optRaw is Map) {
        final optMap = optRaw as Map<String, dynamic>;
        final String key = optMap['key'] as String? ?? generatedKey;

        parsedOptions.add(QuestionOption(
          key: key,
          text: optMap['text'] as String? ?? '',
        ));

        // Look for isCorrect to establish correctAnswer if not explicitly given
        if (optMap['isCorrect'] == true || optMap['isCorrect'] == "true") {
          correctKey = key;
        }
      }
    }

    return Question(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      examId: json['examId'] as String? ?? '',
      content: json['question'] as String? ??
          json['question_text'] as String? ??
          json['content'] as String? ??
          '',
      options: parsedOptions,
      correctAnswer: json['correctAnswer'] as String? ?? correctKey,
      explanation: json['explanation'] as String?,
      metadata: json['metadata'] != null
          ? QuestionMetadata.fromJson(json['metadata'] as Map<String, dynamic>)
          : QuestionMetadata(
              category: json['examSubjectSlug'] as String? ?? 'General',
              difficulty: 'medium',
              tags: []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'examId': examId,
      'content': content,
      'options': options.map((e) => e.toJson()).toList(),
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'metadata': metadata.toJson(),
    };
  }

  @override
  String toString() => 'Question(id: $id, content: $content, examId: $examId)';

  Question copyWith({
    String? id,
    String? examId,
    String? content,
    List<QuestionOption>? options,
    String? correctAnswer,
    String? explanation,
    QuestionMetadata? metadata,
  }) {
    return Question(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      content: content ?? this.content,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      metadata: metadata ?? this.metadata,
    );
  }
}

