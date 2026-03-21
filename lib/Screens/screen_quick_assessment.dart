import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import '../providers/providers.dart';
import '../models/models.dart' hide QuestionOption;
import '../config/app_colors.dart';
import '../widgets/error_illustration.dart';
import '../widgets/skeleton_loader.dart';
import '../utils/haptic_helper.dart';
import 'screen_quiz_review.dart';
import 'screen18_dashboard.dart';

class ScreenQuickAssessment extends ConsumerStatefulWidget {
  const ScreenQuickAssessment({super.key});

  @override
  ConsumerState<ScreenQuickAssessment> createState() =>
      _ScreenQuickAssessmentState();
}

class _ScreenQuickAssessmentState extends ConsumerState<ScreenQuickAssessment> {
  Timer? _timer;
  int _secondsElapsed = 1;

  String? _selectedOptionId;
  bool _isAnswered = false;

  final Map<String, int> _questionTimings = {}; // questionId -> timeSpent

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsElapsed = 1;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _secondsElapsed++;
        });
      }
    });
  }

  String get _timerText {
    final minutes = (_secondsElapsed / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsElapsed % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _handleOptionTap(String optionId) {
    if (_isAnswered) return;

    HapticHelper.lightImpact();
    setState(() {
      _selectedOptionId = optionId;
      _isAnswered = true;
    });
  }

  Future<void> _nextQuestion() async {
    if (!_isAnswered || _selectedOptionId == null) return;

    final quizSession = ref.read(quizSessionProvider).value;
    if (quizSession == null) return;

    final currentQuestionIndex = ref.read(currentQuestionIndexProvider);
    final currentQuestion = quizSession.questions[currentQuestionIndex];

    // Save timing for this question
    _questionTimings[currentQuestion.id] = _secondsElapsed;

    try {
      // Move to next question or complete quiz
      final bool isLast =
          currentQuestionIndex == quizSession.questions.length - 1;
      final String? toQuestionId =
          isLast ? null : quizSession.questions[currentQuestionIndex + 1].id;

      // Sync progress to backend using navigateToQuestion (PATCH)
      final response =
          await ref.read(quizSessionProvider.notifier).navigateToQuestion(
                fromQuestionId: currentQuestion.id,
                toQuestionId: toQuestionId,
                selectedOption: _selectedOptionId,
                timeDeltaSeconds: _secondsElapsed,
                markedForReview: false,
              );

      if (response != null && response['data']?['autoSubmitted'] == true) {
        if (mounted) _completeQuiz();
        return;
      }

      // Also update local answer state (legacy support / local cache)
      await ref.read(quizSessionProvider.notifier).submitAnswer(
            questionId: currentQuestion.id,
            answer: _selectedOptionId!,
            timeSpent: _secondsElapsed,
          );

      if (!isLast) {
        ref.read(currentQuestionIndexProvider.notifier).state =
            currentQuestionIndex + 1;

        setState(() {
          _selectedOptionId = null;
          _isAnswered = false;
        });
        _startTimer(); // Restart timer for new question
      } else {
        // Last question - complete quiz
        await _completeQuiz();
      }
    } catch (e) {
      // Show error dialog
      if (mounted) {
        _showError('Failed to sync progress: ${e.toString()}');
      }
    }
  }

  Future<void> _completeQuiz() async {
    final quizSession = ref.read(quizSessionProvider).value;
    if (quizSession == null) return;

    _timer?.cancel();

    // completeQuiz() now always returns a session (local fallback on any error).
    // In the extremely rare case it returns null, we fall back to the pre-submit
    // local session so the result screen is ALWAYS shown.
    QuizSession? completedSession;
    try {
      completedSession =
          await ref.read(quizSessionProvider.notifier).completeQuiz();
    } catch (e) {
      debugPrint('⚠️ completeQuiz threw unexpectedly: $e');
    }

    // If still null (double-fallback), use the pre-submit session directly
    if (completedSession == null) {
      // We could not call submit/result (e.g., attemptId missing). The pre-submit
      // questions are sanitized and do not contain correct answers, so showing
      // a local 0% result would be misleading.
      if (!mounted) return;
      HapticHelper.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quiz failed to submit. Please restart and try again.'),
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => Screen18Dashboard()),
        (route) => false,
      );
      return;
    }

    if (!mounted) return;

    final totalTime = completedSession.durationSecondsValue;
    final correctCount = completedSession.correctAnswersCount;
    final incorrectCount = completedSession.wrongAnswersCount;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ScreenQuizReview(
          totalTime: totalTime,
          correctAnswers: correctCount,
          incorrectAnswers: incorrectCount,
          questions: _buildQuestionResults(completedSession!),
        ),
      ),
    );
  }

  List<QuestionResult> _buildQuestionResults(QuizSession session) {
    // Build question results from completed session
    final serverPerQ = {for (var pq in session.perQuestion) pq.questionId: pq};

    return session.questions.map((question) {
      // Find user's answer for this question (fallback when result doesn't include it)
      final userAnswer = session.answers.firstWhere(
        (a) => a.questionId == question.id,
        orElse: () => SubmittedAnswer(questionId: question.id),
      );

      final pq = serverPerQ[question.id];

      String? selectedAnswer = pq?.selectedOption ?? userAnswer.selectedOption;
      String correctOpt = (pq?.correctOption ?? question.correctAnswer);

      // Some backends return the option TEXT instead of the option key (A/B/C/D).
      // Convert TEXT -> key when needed so comparisons stay correct.
      if (selectedAnswer != null &&
          !question.options.any((o) => o.key == selectedAnswer) &&
          question.options.any((o) => o.text == selectedAnswer)) {
        selectedAnswer =
            question.options.firstWhere((o) => o.text == selectedAnswer).key;
      }
      if (!question.options.any((o) => o.key == correctOpt) &&
          question.options.any((o) => o.text == correctOpt)) {
        correctOpt =
            question.options.firstWhere((o) => o.text == correctOpt).key;
      }

      final isCorrect = pq?.isCorrect ??
          (selectedAnswer != null && selectedAnswer == correctOpt);
      final explanation =
          pq?.explanation ?? question.explanation ?? 'No explanation available';

      return QuestionResult(
        id: question.id,
        text: question.content,
        correctOptionId: correctOpt,
        selectedOptionId: selectedAnswer,
        isCorrect: isCorrect,
        isSaved: false,
        explanation: explanation,
        options: question.options
            .map((opt) => QuestionOption(
                  id: opt.key,
                  text: opt.text,
                ))
            .toList(),
        category: question.metadata.category,
      );
    }).toList();
  }

  void _showError(String message) {
    HapticHelper.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorIllustration(
                type: IllustrationType.error,
                title: 'Operation Failed',
                message: message,
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child:
                      const Text('OK', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quizSessionAsync = ref.watch(quizSessionProvider);
    final currentQuestionIndex = ref.watch(currentQuestionIndexProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: quizSessionAsync.when(
          data: (quizSession) {
            if (quizSession == null || quizSession.questions.isEmpty) {
              return _buildNoQuizState();
            }

            final currentQuestion = quizSession.questions[currentQuestionIndex
                .clamp(0, quizSession.questions.length - 1)];
            final totalQuestions = quizSession.questions.length;

            return Column(
              children: [
                _buildHeader(currentQuestionIndex + 1, totalQuestions),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        FadeInDown(
                            duration: const Duration(milliseconds: 500),
                            child: _buildQuestionText(currentQuestion.content)),
                        const SizedBox(height: 24),
                        _buildOptions(currentQuestion),
                      ],
                    ),
                  ),
                ),
                _buildFooter(),
              ],
            );
          },
          loading: () => const DashboardSkeleton(),
          error: (error, stack) => _buildErrorState(error.toString()),
        ),
      ),
    );
  }

  Widget _buildNoQuizState() {
    return ErrorIllustration(
      type: IllustrationType.empty,
      title: 'No Quiz Session',
      message:
          'We couldn\'t find an active quiz session. Please restart from the home screen.',
      onRetry: () => Navigator.pop(context),
    );
  }

  Widget _buildErrorState(String error) {
    return ErrorIllustration(
      type: IllustrationType.error,
      title: 'Quiz Error',
      message: error,
      onRetry: () => Navigator.pop(context),
    );
  }

  Widget _buildHeader(int currentQuestion, int totalQuestions) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : Colors.white,
        border: Border(
          bottom: BorderSide(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE0E7FF),
              width: 1),
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  HapticHelper.lightImpact();
                  Navigator.pop(context);
                },
                child: Icon(Icons.arrow_back,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : const Color(0xFF0F172A)),
              ),
              Text(
                'Question $currentQuestion of $totalQuestions',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : const Color(0xFF0F172A),
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.timer, size: 18, color: Color(0xFF4F46E5)),
                  const SizedBox(width: 4),
                  Text(
                    _timerText,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF4F46E5),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: currentQuestion / totalQuestions,
            backgroundColor:
                isDark ? AppColors.darkBorder : const Color(0xFFE0E7FF),
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5)),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionText(String questionText) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Hero(
      tag: 'daily_quiz_card',
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardBackground : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isDark ? Border.all(color: AppColors.darkBorder) : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.help_outline,
                    color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  questionText, // Assuming questionText is the content
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOptions(Question question) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    int index = 0;

    return Column(
      children: question.options.map((option) {
        final optionId = option.key; // Use the key from the option (A, B, C, D)

        final isSelected = _selectedOptionId == optionId;
        final isCorrect = optionId == question.correctAnswer;
        final itemIndex = index++;

        return FadeInUp(
          duration: const Duration(milliseconds: 500),
          delay: Duration(milliseconds: 100 + (itemIndex * 100)),
          child: GestureDetector(
            onTap: () => _handleOptionTap(optionId),
            child: Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isSelected
                    ? (_isAnswered
                        ? (isCorrect
                            ? const Color(0xFFD1FAE5)
                            : const Color(0xFFFEE2E2))
                        : (isDark
                            ? const Color(0xFF312E81)
                            : const Color(0xFFDDD6FE)))
                    : (isDark ? AppColors.darkCardBackground : Colors.white),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? (_isAnswered
                          ? (isCorrect
                              ? const Color(0xFF10B981)
                              : const Color(0xFFEF4444))
                          : (isDark
                              ? AppColors.primaryLight
                              : const Color(0xFF4F46E5)))
                      : (isDark
                          ? AppColors.darkBorder
                          : const Color(0xFFE0E7FF)),
                  width: 2,
                ),
                boxShadow: [
                  if (isSelected && !_isAnswered)
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? (_isAnswered
                              ? (isCorrect
                                  ? const Color(0xFF10B981)
                                  : const Color(0xFFEF4444))
                              : const Color(0xFF4F46E5))
                          : (isDark
                              ? AppColors.darkBorder
                              : const Color(0xFFE0E7FF)),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      optionId,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : (isDark
                                ? AppColors.darkTextSecondary
                                : const Color(0xFF64748B)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option.text,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : const Color(0xFF0F172A),
                      ),
                    ),
                  ),
                  if (_isAnswered && isCorrect)
                    const Icon(Icons.check_circle, color: Color(0xFF10B981)),
                  if (_isAnswered && isSelected && !isCorrect)
                    const Icon(Icons.cancel, color: Color(0xFFEF4444)),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFooter() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : Colors.white,
        border: Border(
          top: BorderSide(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE0E7FF),
              width: 1),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                if (_isAnswered) {
                  HapticHelper.lightImpact();
                  _nextQuestion();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor:
                    isDark ? AppColors.darkBorder : const Color(0xFFE0E7FF),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: _isAnswered ? 4 : 0,
              ),
              child: Text(
                'Next',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: _isAnswered
                      ? Colors.white
                      : (isDark
                          ? AppColors.darkTextTertiary
                          : const Color(0xFF94A3B8)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
