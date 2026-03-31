class QuizQuestion {
  final int id;
  final String questionText;
  final List<QuizAnswer> answers;
  final int correctAnswerId; // ID of the correct answer, if applicable

  QuizQuestion({
    required this.id,
    required this.questionText,
    required this.answers,
    this.correctAnswerId = -1,
  });
}

class QuizAnswer {
  final int id;
  final String text;
  final bool isDefault; // For pre-selected options if necessary

  QuizAnswer({
    required this.id,
    required this.text,
    this.isDefault = false,
  });
}

