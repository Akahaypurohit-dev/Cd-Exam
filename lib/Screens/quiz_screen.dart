import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'package:cd_exam/config/app_dimensions.dart';
import 'package:cd_exam/models/quiz_model.dart';

class QuizScreen extends StatefulWidget {
  final String title;
  final List<QuizQuestion> questions;

  const QuizScreen({
    super.key,
    required this.title,
    required this.questions,
  });

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  int _currentIndex = 0;
  // Map to store selected answer ID for each question ID
  final Map<int, int> _selectedAnswers = {};

  void _nextQuestion() {
    if (_currentIndex < widget.questions.length - 1) {
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
    }
  }

  void _submitQuiz() {
    // Navigate to results or processing
    // Navigator.push(context, CupertinoPageRoute(builder: (_) => const Screen14QuizReview()));
    print('Quiz Submitted: $_selectedAnswers');
  }

  void _onAnswerSelected(int questionId, int answerId) {
    setState(() {
      _selectedAnswers[questionId] = answerId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentQuestion = widget.questions[_currentIndex];
    final progress = (_currentIndex + 1) / widget.questions.length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Progress Bar
              LinearProgressIndicator(
                value: progress,
                backgroundColor: AppColors.inactiveElement,
                color: AppColors.primary,
                minHeight: 6,
                borderRadius: BorderRadius.circular(3),
              ),
              const SizedBox(height: AppDimensions.paddingM),

              Text(
                'Question ${_currentIndex + 1} of ${widget.questions.length}',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppDimensions.paddingL),

              // Question Content with Animation
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                    return FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                                  begin: const Offset(0.05, 0),
                                  end: Offset.zero)
                              .animate(animation),
                          child: child,
                        ));
                  },
                  child: KeyedSubtree(
                    key: ValueKey<int>(_currentIndex),
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            currentQuestion.questionText,
                            style: AppTextStyles.heading3,
                          ),
                          const SizedBox(height: AppDimensions.paddingXL),

                          // Options
                          ...currentQuestion.answers.map((answer) {
                            final isSelected =
                                _selectedAnswers[currentQuestion.id] ==
                                    answer.id;
                            return Padding(
                              padding: const EdgeInsets.only(
                                  bottom: AppDimensions.paddingM),
                              child: InkWell(
                                onTap: () => _onAnswerSelected(
                                    currentQuestion.id, answer.id),
                                borderRadius: BorderRadius.circular(
                                    AppDimensions.radiusM),
                                child: Container(
                                  padding: const EdgeInsets.all(
                                      AppDimensions.paddingL),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary.withOpacity(0.2)
                                        : AppColors.surface,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : Colors.white10,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                        AppDimensions.radiusM),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          answer.text,
                                          style: isSelected
                                              ? AppTextStyles.bodyMedium
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.bold)
                                              : AppTextStyles.bodyMedium,
                                        ),
                                      ),
                                      if (isSelected)
                                        const Icon(Icons.check_circle,
                                            color: AppColors.primary,
                                            size: AppDimensions.iconSizeM),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: 80), // Space for FABs
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Padding(
        padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.paddingL,
            vertical: AppDimensions.paddingM),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Previous Button (Hide on first question)
            if (_currentIndex > 0)
              FloatingActionButton.extended(
                heroTag: 'prev',
                onPressed: _previousQuestion,
                label: const Text('Previous'),
                icon: const Icon(Icons.arrow_back),
                backgroundColor: AppColors.surface,
                foregroundColor: Colors.white70,
              )
            else
              const SizedBox(width: 48), // Spacer to balance layout

            // Next / Submit Button
            FloatingActionButton.extended(
              heroTag: 'next',
              onPressed: _currentIndex == widget.questions.length - 1
                  ? _submitQuiz
                  : _nextQuestion,
              label: Text(_currentIndex == widget.questions.length - 1
                  ? 'Submit'
                  : 'Next'),
              icon: Icon(_currentIndex == widget.questions.length - 1
                  ? Icons.check
                  : Icons.arrow_forward),
              backgroundColor: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }
}
