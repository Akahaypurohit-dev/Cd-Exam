import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../config/app_colors.dart';
import '../providers/providers.dart';
import '../widgets/common_header.dart';
import '../widgets/error_illustration.dart';
import '../widgets/skeleton_loader.dart';
import '../utils/haptic_helper.dart';
import 'screen16_premium_plan.dart';
import 'screen_quiz_review.dart' as review;
import 'screen_cbt_assessment.dart';
import '../services/api/api_service.dart';
import '../models/quiz_session_model.dart';
import '../widgets/save_progress_dialog.dart';
import '../providers/auth_provider.dart';
import '../widgets/custom_loading_overlay.dart';

class ScreenResults extends ConsumerStatefulWidget {
  const ScreenResults({super.key});

  @override
  ConsumerState<ScreenResults> createState() => _ScreenResultsState();
}

class _ScreenResultsState extends ConsumerState<ScreenResults>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int _currentPage = 1;
  final int _pageSize = 20;
  bool _isFetchingDetails = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allHistoryAsync = ref.watch(
      quizHistoryProvider(
          (page: _currentPage, limit: _pageSize, completedOnly: false)),
    );
    final completedHistoryAsync = ref.watch(
      quizHistoryProvider(
          (page: _currentPage, limit: _pageSize, completedOnly: true)),
    );

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            CommonHeader(
              onPremiumPressed: () {
                HapticHelper.lightImpact();
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (context) => const Screen16PremiumPlan(),
                  ),
                );
              },
            ),
            _buildTitle(context),

            if (ref.watch(currentUserProvider)?.isAnonymous == true)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _buildSaveProgressBanner(context),
              ),

            // TabBar
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCardBackground
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: isDark
                    ? AppColors.darkTextTertiary
                    : AppColors.textTertiary,
                labelStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600, fontSize: 14.sp),
                tabs: const [
                  Tab(text: 'All Attempts'),
                  Tab(text: 'Completed'),
                ],
              ),
            ),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  // All Attempts Tab
                  allHistoryAsync.when(
                    data: (history) => history.isEmpty
                        ? _buildEmptyState("No attempts yet",
                            "Start your first quiz to see it here.")
                        : _buildQuizList(history),
                    loading: () => const ListSkeleton(),
                    error: (error, stack) =>
                        _buildErrorState(context, error.toString()),
                  ),

                  // Completed Tab
                  completedHistoryAsync.when(
                    data: (history) => history.isEmpty
                        ? _buildEmptyState("No completed quizzes",
                            "Finish a quiz to see your results here.")
                        : _buildQuizList(history),
                    loading: () => const ListSkeleton(),
                    error: (error, stack) =>
                        _buildErrorState(context, error.toString()),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: FadeInDown(
        duration: const Duration(milliseconds: 500),
        child: Text(
          'History & Results',
          style: GoogleFonts.poppins(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkTextPrimary
                : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildSaveProgressBanner(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticHelper.lightImpact();
        SaveProgressDialog.show(context);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.cloud_upload_outlined,
                  color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Save your results',
                    style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                  ),
                  Text(
                    'Link your account to keep your history',
                    style: GoogleFonts.poppins(
                        fontSize: 12.sp, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String message) {
    return ErrorIllustration(
      type: IllustrationType.empty,
      title: title,
      message: message,
    );
  }

  Widget _buildErrorState(BuildContext context, String error) {
    return ErrorIllustration(
      type: IllustrationType.error,
      title: 'Failed to load results',
      message: error,
      onRetry: () => setState(() {}),
    );
  }

  Widget _buildQuizList(List quizHistory) {
    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: quizHistory.length,
      itemBuilder: (context, index) {
        final quiz = quizHistory[index];
        return FadeInUp(
          duration: const Duration(milliseconds: 500),
          delay: Duration(milliseconds: index * 50),
          child: _buildQuizCard(context, quiz),
        );
      },
    );
  }

  Widget _buildQuizCard(BuildContext context, dynamic quizItem) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Map<String, dynamic> quiz = quizItem is Map
        ? quizItem as Map<String, dynamic>
        : (quizItem as dynamic).toJson();

    final status = quiz['status']?.toString().toLowerCase() ?? 'completed';
    final isCompleted = status == 'completed' ||
        status == 'submitted' ||
        status == 'evaluated' ||
        status == 'finished' ||
        status == 'passed' ||
        status == 'failed';

    // Map backend fields correctly
    final totalQuestions = (quiz['totalQuestions'] as num?)?.toInt() ??
        (quiz['questionCount'] as num?)?.toInt() ??
        0;
    final score = (quiz['percentage'] as num?)?.toDouble() ??
        (quiz['score'] as num?)?.toDouble() ??
        0.0;

    int correctAnswers = (quiz['correct'] as num?)?.toInt() ??
        (quiz['correctAnswersCount'] as num?)?.toInt() ??
        (quiz['correctAnswers'] as num?)?.toInt() ??
        0;

    if (correctAnswers == 0 && score > 0 && totalQuestions > 0) {
      correctAnswers = ((score / 100.0) * totalQuestions).round();
    }

    final dateStr = quiz['submittedAt'] ??
        quiz['endTime'] ??
        quiz['startedAt'] ??
        quiz['startTime'] ??
        DateTime.now().toIso8601String();
    final dateDisplay = DateTime.tryParse(dateStr)?.toLocal() ?? DateTime.now();
    final formattedDate = DateFormat('MMM dd, h:mm a').format(dateDisplay);

    String category = quiz['category'] ?? 'Practice Session';
    final mode = quiz['mode']?.toString().toUpperCase();
    final templateId = quiz['templateId']?.toString();

    if (templateId == '69ab8b4165c494ac914a2c39') {
      category = 'Daily Quiz';
    } else if (category == 'Practice Session' || mode == 'PRACTICE') {
      if (totalQuestions == 10) {
        category = '10 Quick Questions';
      } else if (totalQuestions == 20) {
        category = '20 Quick Questions';
      } else {
        category = 'Practice Session';
      }
    }

    Color scoreColor;
    if (!isCompleted) {
      scoreColor = Colors.grey;
    } else if (score >= 80) {
      scoreColor = const Color(0xFF10B981);
    } else if (score >= 60) {
      scoreColor = const Color(0xFFF59E0B);
    } else {
      scoreColor = const Color(0xFFEF4444);
    }

    int wrongAnswers = (quiz['wrong'] as num?)?.toInt() ??
        (quiz['wrongAnswersCount'] as num?)?.toInt() ??
        (totalQuestions - correctAnswers);
    if (wrongAnswers < 0) wrongAnswers = 0;

    return InkWell(
      onTap: _isFetchingDetails
          ? null
          : () {
              final attemptId = quiz['attemptId'] ?? quiz['_id'] ?? '';
              if (attemptId.toString().isEmpty) return;
              
              if (isCompleted) {
                _navigateToReview(attemptId.toString());
              } else {
                _resumeQuiz(attemptId.toString(), category, templateId);
              }
            },
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBackground : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
              color: isDark ? AppColors.darkBorder : const Color(0xFFE0E7FF)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8.r,
              offset: Offset(0, 2.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (!isCompleted)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: scoreColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.pending_actions,
                            size: 16, color: scoreColor),
                        const SizedBox(width: 6),
                        Text(
                          'IN PROGRESS',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: scoreColor),
                        ),
                      ],
                    ),
                  )
                else
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                size: 14, color: Color(0xFF10B981)),
                            const SizedBox(width: 4),
                            Text('$correctAnswers',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFF10B981))),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                            color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            const Icon(Icons.cancel,
                                size: 14, color: Color(0xFFEF4444)),
                            const SizedBox(width: 4),
                            Text('$wrongAnswers',
                                style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: const Color(0xFFEF4444))),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('$correctAnswers/$totalQuestions',
                          style: GoogleFonts.poppins(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary)),
                    ],
                  ),
                Text(
                  formattedDate,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              category,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.quiz,
                  size: 16,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : const Color(0xFF64748B),
                ),
                const SizedBox(width: 6),
                Text(
                  isCompleted
                      ? '$correctAnswers/$totalQuestions correct'
                      : '$totalQuestions Questions',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _navigateToReview(String attemptId) async {
    if (attemptId.isEmpty) return;

    setState(() => _isFetchingDetails = true);
    HapticHelper.lightImpact();

    CustomLoadingOverlay.show(context, message: 'Fetching Results...');

    try {
      // `GET /attempts/{id}/result` is authoritative for correct/selected answers,
      // but it does NOT include question text/options. So we must fetch both:
      // 1) attempt state -> questions/options
      // 2) result -> perQuestion correctness + explanation
      final attemptStateData = await ApiService.getAttemptById(attemptId);
      final resultData = await ApiService.getAttemptResult(attemptId);

      final stateSession =
          QuizSession.fromJson(attemptStateData['data'] ?? attemptStateData);
      final resultSession =
          QuizSession.fromJson(resultData['data'] ?? resultData);

      if (!mounted) return;
      CustomLoadingOverlay.hide(context);

      final questionsSource = stateSession.questions.isNotEmpty
          ? stateSession.questions
          : resultSession.questions;

      final Map<String, dynamic> perQuestionById = {
        for (final pq in resultSession.perQuestion) pq.questionId: pq
      };

      final List<review.QuestionResult> reviewQuestions = [];

      for (final q in questionsSource) {
        final pq = perQuestionById[q.id] as dynamic;

        String? serverSelectedOpt = pq?.selectedOption as String?;
        String serverCorrectOpt =
            (pq?.correctOption as String?) ?? q.correctAnswer;
        final serverIsCorrect = pq?.isCorrect as bool?;
        final serverExplanation = pq?.explanation as String?;

        // Fallback to attempt state's saved answer if result doesn't have it.
        final fallbackAnswer = stateSession.answers.firstWhere(
          (a) => a.questionId == q.id,
          orElse: () => SubmittedAnswer(questionId: q.id),
        );

        String? selectedOptionId =
            serverSelectedOpt ?? fallbackAnswer.selectedOption;
        String correctOptionId = serverCorrectOpt;

        // Backend may return option TEXT instead of A/B/C/D keys.
        // Convert TEXT -> key when needed.
        if (selectedOptionId != null &&
            !q.options.any((o) => o.key == selectedOptionId) &&
            q.options.any((o) => o.text == selectedOptionId)) {
          selectedOptionId =
              q.options.firstWhere((o) => o.text == selectedOptionId).key;
        }
        if (!q.options.any((o) => o.key == correctOptionId) &&
            q.options.any((o) => o.text == correctOptionId)) {
          correctOptionId =
              q.options.firstWhere((o) => o.text == correctOptionId).key;
        }

        final isCorrect = serverIsCorrect ??
            (selectedOptionId != null && selectedOptionId == correctOptionId);
        
        final isSkipped = (selectedOptionId == null);

        reviewQuestions.add(review.QuestionResult(
          id: q.id,
          text: q.content,
          correctOptionId: correctOptionId,
          selectedOptionId: selectedOptionId,
          isCorrect: isCorrect,
          isSkipped: isSkipped,
          isSaved: selectedOptionId != null,
          explanation: serverExplanation ?? q.explanation ?? '',
          category: q.metadata.category,
          options: q.options
              .map((o) => review.QuestionOption(id: o.key, text: o.text))
              .toList(),
        ));
      }

      final totalTime = resultSession.durationSecondsValue > 0
          ? resultSession.durationSecondsValue
          : (stateSession.endTime != null
              ? stateSession.endTime!
                  .difference(stateSession.startTime)
                  .inSeconds
              : 0);

      int correctAnswers = 0;
      int incorrectAnswers = 0;
      int skippedAnswers = 0;
      for (var q in reviewQuestions) {
        if (q.isSkipped) skippedAnswers++;
        else if (q.isCorrect) correctAnswers++;
        else incorrectAnswers++;
      }

      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => review.ScreenQuizReview(
            totalTime: totalTime,
            correctAnswers: correctAnswers,
            incorrectAnswers: incorrectAnswers,
            skippedAnswers: skippedAnswers,
            questions: reviewQuestions,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load quiz details: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingDetails = false);
      }
    }
  }

  Future<void> _resumeQuiz(String attemptId, String category, String? templateId) async {
    if (attemptId.isEmpty) return;

    setState(() => _isFetchingDetails = true);
    HapticHelper.lightImpact();

    CustomLoadingOverlay.show(context, message: 'Resuming Quiz...');

    try {
      await ref.read(quizSessionProvider.notifier).resumeQuiz(attemptId, ref);

      if (!mounted) return;
      CustomLoadingOverlay.hide(context);

      Navigator.push(
        context,
        CupertinoPageRoute(
          builder: (context) => ScreenCbtAssessment(
            title: category,
            templateId: templateId,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        CustomLoadingOverlay.hide(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to resume quiz: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingDetails = false);
      }
    }
  }
}
