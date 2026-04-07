import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:animate_do/animate_do.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'screen_cbt_assessment.dart'; // Added for CBT Assessment
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';
import '../widgets/flashcard_carousel.dart';
import '../widgets/skeleton_loader.dart';
import '../providers/providers.dart';
import '../models/models.dart';
import '../widgets/common_header.dart';
// Top Bar
import 'screen16_premium_plan.dart';
import 'screen_bookmarks.dart';
import 'screen_ai_chat.dart';
import '../utils/haptic_helper.dart';
import '../utils/error_handler.dart';
import '../widgets/bouncing_wrapper.dart';
import '../widgets/custom_loading_overlay.dart';

class ScreenDashboardHome extends ConsumerStatefulWidget {
  const ScreenDashboardHome({super.key});

  @override
  ConsumerState<ScreenDashboardHome> createState() =>
      _ScreenDashboardHomeState();
}

class _ScreenDashboardHomeState extends ConsumerState<ScreenDashboardHome>
    with TickerProviderStateMixin {
  final ScrollController _categoryScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _trackActivity();
  }

  Future<void> _trackActivity() async {
    await StorageService.trackAppOpen();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _categoryScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch dailyFlashcardsProvider to force rebuild of dashboard when data arrives
    ref.watch(dailyFlashcardsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.45, 1.0],
            colors: [
              AppColors.primaryLight,
              Color(0xFFEFEEE9),
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
          children: [
            // Top Bar
            CommonHeader(
              onPremiumPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const Screen16PremiumPlan(),
                  ),
                );
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              child: Row(
                children: [
                  FadeInDown(
                    duration: const Duration(milliseconds: 600),
                    child: ref.watch(userExamMeProvider).when(
                          data: (userExam) {
                            if (userExam == null)
                              return const SizedBox.shrink();

                            // Try to find the exam name from the predefined list or context
                            final examsAsync = ref.watch(examsProvider);
                            final examName = examsAsync.when(
                              data: (exams) => exams
                                  .firstWhere(
                                    (e) => e.id == userExam.examId,
                                    orElse: () => Exam(
                                        id: '',
                                        name: 'PMI CAPM',
                                        slug: '',
                                        isActive: true),
                                  )
                                  .name,
                              loading: () => 'PMI CAPM',
                              error: (_, __) => 'PMI CAPM',
                            );

                            return Text(
                              examName.toUpperCase(),
                              style: AppTextStyles.label.copyWith(
                                fontSize: 14,
                                color: AppColors.textTertiary,
                                letterSpacing: 1.2,
                              ),
                            );
                          },
                          loading: () =>
                              const SkeletonLoader(height: 14, width: 80),
                          error: (_, __) => Text(
                            'PMI CAPM',
                            style: AppTextStyles.label.copyWith(
                                fontSize: 14, color: AppColors.textTertiary),
                          ),
                        ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    // Flashcards
                    const FlashcardCarousel(),

                    const SizedBox(height: 24),

                    // Practice Progress Card
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: FadeInUp(
                          duration: const Duration(milliseconds: 600),
                          delay: const Duration(milliseconds: 100),
                          child: _buildPracticeProgressCard()),
                    ),

                    const SizedBox(height: 24),

                    // Action Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 200),
                        child: BouncingWrapper(
                          child: GestureDetector(
                            onTap: () {
                              HapticHelper.lightImpact();
                              final examId = ref.read(currentExamIdProvider);
                              if (examId != null) {
                                CustomLoadingOverlay.show(context, message: 'Setting up daily quiz...');
                                ref.read(quizSessionProvider.notifier).startDailyQuiz(examId: examId).then((_) {
                                  if (context.mounted) {
                                    CustomLoadingOverlay.hide(context);
                                    ref.read(currentQuestionIndexProvider.notifier).state = 0;
                                    Navigator.push(
                                      context,
                                      CupertinoPageRoute(
                                        builder: (context) => const ScreenCbtAssessment(
                                          title: 'Daily Quiz',
                                          templateId: '69ab8b4165c494ac914a2c39',
                                        ),
                                      ),
                                    );
                                  }
                                }).catchError((e) {
                                  if (context.mounted) {
                                    CustomLoadingOverlay.hide(context);
                                    if (e.toString().contains('ATTEMPT_DAILY_LIMIT_REACHED') || e.toString().contains('429')) {
                                      ErrorHandler.show(context, 'Failed to load, try again later (1 per day limit)');
                                    } else {
                                      ErrorHandler.show(context, 'Failed to start daily quiz: ${e.toString().replaceAll('Exception:', '')}');
                                    }
                                  }
                                });
                              }
                            },
                            child: _buildActionButton(
                              'Daily Quiz',
                              AppColors.primary,
                              Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Categories Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: FadeInLeft(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 300),
                        child: Text(
                          'Categories',
                          style: AppTextStyles.h3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Categories Horizontal List
                    SizedBox(
                      height: 180,
                      child: ref.watch(userSubjectsProvider).when(
                            data: (subjects) {
                              if (subjects.isEmpty) {
                                return Center(
                                  child: Text(
                                    'No subjects found',
                                    style: AppTextStyles.bodySmall,
                                  ),
                                );
                              }

                              // Merge with accuracy stats from dashboardStats if available
                              final dashboardStats = ref
                                  .watch(dashboardStatsProvider)
                                  .asData
                                  ?.value;
                              final performanceMap = {
                                for (var p
                                    in dashboardStats?.subjectPerformance ?? [])
                                  p.subject: p.accuracy / 100
                              };

                              return NotificationListener<ScrollNotification>(
                                onNotification: (notification) {
                                  if (notification
                                      is ScrollUpdateNotification) {
                                    setState(() {});
                                  }
                                  return false;
                                },
                                child: ListView.builder(
                                  controller: _categoryScrollController,
                                  scrollDirection: Axis.horizontal,
                                  physics: const BouncingScrollPhysics(),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  itemCount: subjects.length,
                                  itemBuilder: (context, index) {
                                    final subject = subjects[index];
                                    final accuracy =
                                        performanceMap[subject.slug] ??
                                            performanceMap[subject.name] ??
                                            0.0;

                                    return FadeInRight(
                                      duration:
                                          const Duration(milliseconds: 600),
                                      delay: Duration(
                                          milliseconds: 100 * (index + 1) + 300),
                                      child: GestureDetector(
                                        onTap: () {
                                          HapticHelper.lightImpact();
                                          // TODO: Navigate to subject-specific CBT or Stats
                                        },
                                        child: _buildCategoryCard(
                                          subject.name,
                                          index == 0
                                              ? AppColors.primaryLight
                                              : AppColors.cardBackground,
                                          accuracy,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                            loading: () => ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: 3,
                              itemBuilder: (context, index) => Container(
                                width: 160.w,
                                margin: const EdgeInsets.only(right: 16),
                                child:
                                    SkeletonLoader(height: 180, width: 160.w),
                              ),
                            ),
                            error: (error, stack) => Center(
                              child: Text(
                                'Failed to load subjects',
                                style: AppTextStyles.bodySmall
                                    .copyWith(color: AppColors.accentRed),
                              ),
                            ),
                          ),
                    ),

                    const SizedBox(height: 8),
                    // Interactive Scroll Indicator
                    Center(
                      child: Container(
                        width: 60,
                        height: 4,
                        decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(2)),
                        child: LayoutBuilder(builder: (context, constraints) {
                          double scrollPercent = 0.0;
                          if (_categoryScrollController.hasClients &&
                              _categoryScrollController
                                      .position.maxScrollExtent >
                                  0) {
                            scrollPercent = _categoryScrollController.offset /
                                _categoryScrollController
                                    .position.maxScrollExtent;
                            scrollPercent = scrollPercent.clamp(0.0, 1.0);
                          }

                          double indicatorWidth = constraints.maxWidth * 0.4;
                          double maxLeft =
                              constraints.maxWidth - indicatorWidth;
                          double leftPos = maxLeft * scrollPercent;

                          return Stack(
                            children: [
                              Positioned(
                                left: leftPos,
                                child: Container(
                                  width: indicatorWidth,
                                  height: 4,
                                  decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(2)),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Your Quizzes Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: FadeInLeft(
                        duration: const Duration(milliseconds: 600),
                        delay: const Duration(milliseconds: 400),
                        child: Text(
                          'Your Quizzes',
                          style: AppTextStyles.h3,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Vertical List Items
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          FadeInUp(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 500),
                            child: BouncingWrapper(
                              child: GestureDetector(
                                onTap: () {
                                  HapticHelper.lightImpact();
                                  final examId = ref.read(currentExamIdProvider);
                                  if (examId != null) {
                                    CustomLoadingOverlay.show(context, message: 'Setting up quiz...');
                                    ref.read(quizSessionProvider.notifier).startQuiz(
                                      examId: examId,
                                      questionCount: 10,
                                      templateId: '69ab8b4165c494ac914a2c39',
                                    ).then((_) {
                                      if (context.mounted) {
                                        CustomLoadingOverlay.hide(context);
                                        ref.read(currentQuestionIndexProvider.notifier).state = 0;
                                        Navigator.push(
                                          context,
                                          CupertinoPageRoute(
                                            builder: (context) => const ScreenCbtAssessment(
                                              title: '10 Quick Questions',
                                              templateId: '69ab8b4165c494ac914a2c39',
                                            ),
                                          ),
                                        );
                                      }
                                    }).catchError((e) {
                                      if (context.mounted) {
                                        CustomLoadingOverlay.hide(context);
                                        if (e.toString().contains('ATTEMPT_DAILY_LIMIT_REACHED') || e.toString().contains('429')) {
                                          ErrorHandler.show(context, 'Failed to load, try again later (1 per day limit)');
                                        } else {
                                          ErrorHandler.show(context, 'Failed to start quiz: ${e.toString().replaceAll('Exception:', '')}');
                                        }
                                      }
                                    });
                                  }
                                },
                                child: _buildQuizItem(
                                  '10 Quick Questions',
                                  '10 random questions',
                                  Icons.timer_outlined,
                                  const Color(0xFFBFDBFE),
                                ),
                              ),
                            ),
                          ),
                          FadeInUp(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 600),
                            child: BouncingWrapper(
                              child: GestureDetector(
                                onTap: () {
                                  HapticHelper.lightImpact();
                                  // Navigate to Missed Questions
                                },
                                child: _buildQuizItem(
                                  'Missed Questions',
                                  '15 missed questions',
                                  Icons.close,
                                  AppColors.border,
                                ),
                              ),
                            ),
                          ),
                          FadeInUp(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 700),
                            child: BouncingWrapper(
                              child: GestureDetector(
                                onTap: () {
                                  HapticHelper.lightImpact();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ScreenBookmarks(),
                                    ),
                                  );
                                },
                                child: Hero(
                                  tag: 'bookmarks_card',
                                  child: Material(
                                    color: Colors.transparent,
                                    child: _buildQuizItem(
                                      'Bookmarked questions',
                                      '${ref.watch(bookmarksProvider).value?.total ?? 0} bookmarked questions',
                                      Icons.bookmark_border,
                                      const Color(0xFFBFDBFE),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          FadeInUp(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 800),
                            child: BouncingWrapper(
                              child: GestureDetector(
                                onTap: () {
                                  HapticHelper.lightImpact();
                                  // Start CBT Exam Simulation
                                  final examId = ref.read(currentExamIdProvider);
                                  if (examId != null) {
                                    ref
                                        .read(quizSessionProvider.notifier)
                                        .startQuiz(
                                          examId: examId,
                                          questionCount: 50,
                                        )
                                        .then((_) {
                                      if (mounted) {
                                        ref
                                            .read(currentQuestionIndexProvider
                                                .notifier)
                                            .state = 0;

                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                const ScreenCbtAssessment(),
                                          ),
                                        );
                                      }
                                    });
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Please select an exam first')),
                                    );
                                  }
                                },
                                child: _buildQuizItem(
                                  'Exam Simulation',
                                  '50 questions, 1/4 Exam',
                                  Icons.assignment_outlined,
                                  const Color(0xFFBFDBFE),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildPracticeProgressCard() {
    final dashboardAsync = ref.watch(dashboardStatsProvider);
    final streakAsync = ref.watch(streakStatsProvider);

    return dashboardAsync.when(
      data: (stats) => streakAsync.when(
        data: (streak) => Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: _buildProgressContent(stats, streak),
        ),
        loading: () => _buildProgressLoading(),
        error: (error, stack) => _buildProgressError(),
      ),
      loading: () => _buildProgressLoading(),
      error: (error, stack) => _buildProgressError(),
    );
  }

  Widget _buildProgressContent(DashboardStatistics stats, StreakStats streak) {
    final progress = (stats.global.accuracy / 100).clamp(0.0, 1.0);
    final progressPercent = (progress * 100).toInt();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Practice Progress',
              style: AppTextStyles.h3,
            ),
            Text(
              '$progressPercent%',
              style: AppTextStyles.h3.copyWith(color: AppColors.primary),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Progress Bar
        Container(
          height: 8,
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E7FF),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: progress > 0 ? progress : 0.01,
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            // Fire Animation Icon
            _DashboardFireWidget(streakCount: streak.currentStreak),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    streak.currentStreak > 0
                        ? 'Keep your streak going!'
                        : 'Start your learning journey!',
                    style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary),
                  ),
                  Text(
                    '${stats.global.totalQuizzes} quizzes completed',
                    style: AppTextStyles.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: _buildWeeklyStreakCircles(streak),
                  )
                ],
              ),
            )
          ],
        )
      ],
    );
  }

  Widget _buildProgressLoading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            SkeletonLoader(width: 150.w, height: 24.h),
            SkeletonLoader(width: 40.w, height: 24.h),
          ],
        ),
        SizedBox(height: 12.h),
        SkeletonLoader(width: double.infinity, height: 8.h),
        SizedBox(height: 20.h),
        Row(
          children: [
            SkeletonLoader(width: 40.w, height: 50.h, borderRadius: 20),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonLoader(width: double.infinity, height: 16.h),
                  SizedBox(height: 4.h),
                  SkeletonLoader(width: 120.w, height: 12.h),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      7,
                      (index) => SkeletonLoader(
                          width: 24.w, height: 24.w, borderRadius: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildProgressError() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Practice Progress',
              style: AppTextStyles.h3,
            ),
            Text(
              '0%',
              style: AppTextStyles.h3.copyWith(color: AppColors.textTertiary),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const Icon(
          Icons.cloud_off,
          size: 32,
          color: AppColors.textTertiary,
        ),
        const SizedBox(height: 8),
        Text(
          'Unable to load progress',
          style: AppTextStyles.bodySmall,
        ),
      ],
    );
  }

  List<Widget> _buildWeeklyStreakCircles(StreakStats streak) {
    final now = DateTime.now();
    // Calculate start of week (Monday)
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));

    List<Widget> circles = [];
    final weekDays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    for (int i = 0; i < 7; i++) {
      final currentDayDate = startOfWeek.add(Duration(days: i));
      final dateStr =
          '${currentDayDate.year}-${currentDayDate.month.toString().padLeft(2, '0')}-${currentDayDate.day.toString().padLeft(2, '0')}';

      // Check if this date has activity in the last30Days list from backend
      final hasActivity =
          streak.last30Days.any((d) => d.date.startsWith(dateStr));
      final isToday = currentDayDate.year == now.year &&
          currentDayDate.month == now.month &&
          currentDayDate.day == now.day;

      circles.add(_buildDayCircle(weekDays[i], hasActivity, isRed: isToday));
    }
    return circles;
  }

  Widget _buildDayCircle(String day, bool isPast, {bool isRed = false}) {
    Color bgColor = isRed
        ? const Color(0xFFFF5252)
        : (isPast ? const Color(0xFFDBEAFE) : AppColors.backgroundLight);
    Color textColor = isRed
        ? Colors.white
        : (isPast ? AppColors.primary : AppColors.textTertiary);

    if (isRed) {
      return Container(
        width: 28,
        height: 28,
        decoration: const BoxDecoration(
            color: Color(0xFFFEE2E2), shape: BoxShape.circle),
        padding: const EdgeInsets.all(4),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              day,
              style: GoogleFonts.poppins(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: textColor,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: bgColor,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          day,
          style: GoogleFonts.poppins(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: textColor,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, Color bgColor, Color textColor) {
    return GestureDetector(
      onTap: () {
        if (text == 'Daily Quiz') {
          // Handle Daily Quiz logic if needed,
          // though it might be handled in the main widget onTap
        } else if (text == 'AI Chat') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ScreenAiChat(),
            ),
          );
        }
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: bgColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            text,
            style: AppTextStyles.button.copyWith(color: textColor),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, Color bgColor, double progress) {
    return Container(
      width: 160,
      margin: const EdgeInsets.only(right: 16, bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.topLeft,
              child: Text(
                title,
                textAlign: TextAlign.left,
                style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.3),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Progress indicators
          Text(
            '${(progress * 100).toInt()}%',
            style: AppTextStyles.label.copyWith(
                color: AppColors.primary, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Stack(
            children: [
              Container(
                height: 4,
                width: double.infinity,
                decoration: BoxDecoration(
                    color: AppColors.backgroundLight,
                    borderRadius: BorderRadius.circular(2)),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(seconds: 1),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return FractionallySizedBox(
                    widthFactor: value > 0 ? value : 0.01,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2)),
                    ),
                  );
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildQuizItem(
      String title, String subtitle, IconData icon, Color iconBg) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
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
                  style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 24),
          )
        ],
      ),
    );
  }
}

// Custom Widget for Live Fire Animation
class _DashboardFireWidget extends StatefulWidget {
  final int streakCount;
  const _DashboardFireWidget({this.streakCount = 0});

  @override
  _DashboardFireWidgetState createState() => _DashboardFireWidgetState();
}

class _DashboardFireWidgetState extends State<_DashboardFireWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 1.0 + (_controller.value * 0.1); 
        return Transform.scale(
          scale: scale,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFFFFD700), Color(0xFFFF8C00), Color(0xFFFF4500)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ).createShader(bounds),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: Colors.white,
                  size: 56,
                ),
              ),
              Positioned(
                bottom: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: const Color(0xFFFF8C00), width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    widget.streakCount.toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFFFF8C00),
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
