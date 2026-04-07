import 'package:flutter/cupertino.dart';
import 'package:cd_exam/Screens/screen16_premium_plan.dart';
import 'screen_cbt_assessment.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:animate_do/animate_do.dart';
import 'package:intl/intl.dart';
import '../widgets/common_header.dart';
import '../utils/haptic_helper.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../widgets/custom_loading_overlay.dart';
import '../utils/error_handler.dart';
import '../widgets/bouncing_wrapper.dart';

class ScreenQuizzes extends ConsumerStatefulWidget {
  const ScreenQuizzes({super.key});

  @override
  ConsumerState<ScreenQuizzes> createState() => _ScreenQuizzesState();
}

class _ScreenQuizzesState extends ConsumerState<ScreenQuizzes> {
  // Navigation index is managed by provider
  static const String _dailyQuizTemplateId = '69ab8b4165c494ac914a2c39';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header with branding and premium button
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              child: Row(
                children: [
                  Text(
                    'PMI CAPM',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppColors.darkTextTertiary
                          : AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            // Quizzes Title
            _buildTitle(context),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Your Quizzes Section
                    FadeInDown(
                      duration: const Duration(milliseconds: 500),
                      child: Text(
                        'Your Quizzes',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Daily Quiz
                    _buildQuizCard(
                      context: context,
                      title: 'Daily Quiz',
                      subtitle: '(20 Questions)',
                      isLocked: false,
                      onTap: () => _startDailyQuiz(context),
                      index: 0,
                    ),

                    // 10 Quick Questions
                    _buildQuizCard(
                      context: context,
                      title: '10 Quick Questions',
                      subtitle: '10 random questions',
                      isLocked: false,
                      onTap: () => _startQuickQuiz(context, 10),
                      index: 1,
                    ),

                    // 20 Quick Questions (Locked)
                    _buildQuizCard(
                      context: context,
                      title: '20 Quick Questions',
                      subtitle: 'Unlock to start 20 random quiz',
                      isLocked: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => const Screen16PremiumPlan(),
                          ),
                        );
                      },
                      index: 2,
                    ),

                    // Missed Questions (Locked)
                    _buildQuizCard(
                      context: context,
                      title: 'Missed Questions',
                      subtitle: 'Unlock to view Missed Questions questions',
                      isLocked: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => const Screen16PremiumPlan(),
                          ),
                        );
                      },
                      index: 3,
                    ),

                    // Bookmarked Questions (Locked)
                    _buildQuizCard(
                      context: context,
                      title: 'Bookmarked Questions',
                      subtitle: 'Unlock to view Bookmarked Questions questions',
                      isLocked: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => const Screen16PremiumPlan(),
                          ),
                        );
                      },
                      index: 4,
                    ),

                    // Exam Simulation (Locked)
                    _buildQuizCard(
                      context: context,
                      title: 'Exam Simulation',
                      subtitle: 'Unlock to start exam simulation',
                      isLocked: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                            builder: (context) => const Screen16PremiumPlan(),
                          ),
                        );
                      },
                      index: 5,
                    ),

                    const SizedBox(height: 32),

                    // Categories Section
                    FadeInUp(
                      duration: const Duration(milliseconds: 500),
                      delay: const Duration(milliseconds: 350),
                      child: Text(
                        'Categories',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkTextPrimary
                              : AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Category Cards
                    _buildCategoryCard(
                      context,
                      'I. Project Management Fundamentals and Core Concepts',
                      '10 questions',
                      index: 0,
                    ),
                    _buildCategoryCard(
                      context,
                      'II. Predictive, Plan-Based Methodologies',
                      '10 questions',
                      index: 1,
                    ),
                    _buildCategoryCard(
                      context,
                      'III. Agile Frameworks/Methodologies',
                      '10 questions',
                      index: 2,
                    ),
                    _buildCategoryCard(
                      context,
                      'IV. Business Analysis Frameworks',
                      '10 questions',
                      index: 3,
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: FadeInDown(
          duration: const Duration(milliseconds: 500),
          child: Text(
            'Quizzes',
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuizCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required bool isLocked,
    required VoidCallback onTap,
    int index = 0,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      delay: Duration(milliseconds: 100 + (index * 50)),
      child: GestureDetector(
        onTap: () {
          HapticHelper.lightImpact();
          onTap();
        },
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkCardBackground : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: isDark ? Border.all(color: AppColors.darkBorder) : null,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                offset: const Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              if (isLocked)
                const Icon(
                  Icons.lock,
                  color: AppColors.primary,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, String title, String subtitle,
      {int index = 0}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FadeInUp(
      duration: const Duration(milliseconds: 500),
      delay: Duration(milliseconds: 400 + (index * 50)),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBackground : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isDark ? Border.all(color: AppColors.darkBorder) : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              offset: const Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF0F172A),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : const Color(0xFF64748B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Quiz starting methods
  Future<void> _startDailyQuiz(BuildContext context) async {
    final examId = ref.read(currentExamIdProvider);
    if (examId == null) {
      _showError(context, 'No exam selected');
      return;
    }

    CustomLoadingOverlay.show(context, message: 'Setting up daily quiz...');

    try {
      // Local check for Start Assessment constraint
      final historyResult = await ref.read(quizHistoryProvider((page: 1, limit: 50, completedOnly: true)).future);
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      bool completedStartAssessmentToday = false;

      for (var quiz in historyResult) {
        if (quiz.endTime != null) {
          final dateStr = DateFormat('yyyy-MM-dd').format(quiz.endTime!.toLocal());
          // Daily Quiz is identified by its templateId
          if (dateStr == todayStr && quiz.templateId == _dailyQuizTemplateId) {
            completedStartAssessmentToday = true;
            break;
          }
        }
      }

      if (completedStartAssessmentToday) {
        if (context.mounted) {
          CustomLoadingOverlay.hide(context);
          _showError(context, 'Failed to load, try again later (1 per day limit)');
        }
        return;
      }

      // Start daily quiz
      await ref.read(quizSessionProvider.notifier).startDailyQuiz(
            examId: examId,
          );

      if (context.mounted) CustomLoadingOverlay.hide(context);
      ref.read(currentQuestionIndexProvider.notifier).state = 0;

      if (context.mounted) {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => const ScreenCbtAssessment(
              title: 'Daily Quiz',
              templateId: _dailyQuizTemplateId,
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) CustomLoadingOverlay.hide(context);
      if (context.mounted) {
        if (e.toString().contains('ATTEMPT_DAILY_LIMIT_REACHED') || e.toString().contains('429')) {
          _showError(context, 'Failed to load, try again later (1 per day limit)');
        } else {
          _showError(context, 'Failed to start daily quiz: ${e.toString().replaceAll('Exception:', '')}');
        }
      }
    }
  }

  Future<void> _startQuickQuiz(BuildContext context, int questionCount) async {
    final examId = ref.read(currentExamIdProvider);
    if (examId == null) {
      _showError(context, 'No exam selected');
      return;
    }

    CustomLoadingOverlay.show(context, message: 'Setting up quiz...');

    try {
      // Local history checks
      final historyResult = await ref.read(quizHistoryProvider((page: 1, limit: 50, completedOnly: true)).future);
      final todayStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      bool completedQuickQuizToday = false;
      for (var quiz in historyResult) {
        if (quiz.endTime != null) {
          final dateStr = DateFormat('yyyy-MM-dd').format(quiz.endTime!.toLocal());
          if (dateStr == todayStr) {
            if (quiz.templateId == '69ab8b4165c494ac914a2c39' || quiz.templateId == _dailyQuizTemplateId) {
              completedQuickQuizToday = true;
            }
          }
        }
      }

      if (completedQuickQuizToday && questionCount == 10) {
        if (context.mounted) {
          CustomLoadingOverlay.hide(context);
          _showError(context, 'Failed to load quiz');
        }
        return;
      }

      // Quick quiz uses a fixed template + PRACTICE mode (backend expects templateId + mode).
      await ref.read(quizSessionProvider.notifier).startQuiz(
            examId: examId,
            questionCount: questionCount,
            templateId: '69ab8b4165c494ac914a2c39',
          );

      if (context.mounted) CustomLoadingOverlay.hide(context);
      ref.read(currentQuestionIndexProvider.notifier).state = 0;

      if (context.mounted) {
        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ScreenCbtAssessment(
              title: '$questionCount Quick Questions',
              templateId: '69ab8b4165c494ac914a2c39',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) CustomLoadingOverlay.hide(context);
      if (context.mounted) {
        if (e.toString().contains('ATTEMPT_DAILY_LIMIT_REACHED') || e.toString().contains('429')) {
          _showError(context, 'Failed to load, try again later (1 per day limit)');
        } else {
          _showError(context, 'Failed to start quiz: ${e.toString().replaceAll('Exception:', '')}');
        }
      }
    }
  }

  void _showError(BuildContext context, String message) {
    ErrorHandler.show(context, message);
  }
}
