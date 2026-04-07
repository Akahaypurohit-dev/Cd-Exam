import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../models/analytics_model.dart';
import '../widgets/common_header.dart';
import '../widgets/error_illustration.dart';
import '../widgets/skeleton_loader.dart';
import '../services/api/api_service.dart';
import '../models/quiz_session_model.dart';
import '../widgets/custom_loading_overlay.dart';
import '../models/question_model.dart' hide QuestionOption;
import '../utils/haptic_helper.dart';
import '../config/app_colors.dart';
import 'screen16_premium_plan.dart';
import 'screen_quiz_review.dart';
import 'screen_cbt_assessment.dart';
import 'package:fl_chart/fl_chart.dart';

class ScreenStats extends ConsumerStatefulWidget {
  const ScreenStats({super.key});

  @override
  ConsumerState<ScreenStats> createState() => _ScreenStatsState();
}

class _ScreenStatsState extends ConsumerState<ScreenStats> {
  String _formatSubjectName(String raw) {
    if (raw.isEmpty) return 'Unknown Area';
    return raw
        .replaceAll('_', ' ')
        .replaceAll('-', ' ')
        .split(' ')
        .where((s) => s.isNotEmpty)
        .map((s) => s[0].toUpperCase() + s.substring(1).toLowerCase())
        .join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardStatsProvider);
    final streakAsync = ref.watch(streakStatsProvider);
    final difficultyAsync = ref.watch(difficultyBreakdownProvider);
    final trendAsync = ref.watch(performanceTrendProvider(30));
    final subjectStatsAsync = ref.watch(subjectAnalyticsProvider);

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
            Expanded(
              child: dashboardAsync.when(
                data: (stats) {
                  return streakAsync.when(
                    data: (streak) {
                      return difficultyAsync.when(
                        data: (difficulty) => trendAsync.when(
                          data: (trend) => subjectStatsAsync.when(
                            data: (subjectStats) => _buildStatsContent(
                                stats, streak, difficulty, trend, subjectStats),
                            loading: () => const DashboardSkeleton(),
                            error: (e, _) => _buildStatsContent(
                                stats, streak, difficulty, trend, []),
                          ),
                          loading: () => const DashboardSkeleton(),
                          error: (e, _) => _buildStatsContent(
                              stats, streak, difficulty, null, []),
                        ),
                        loading: () => const DashboardSkeleton(),
                        error: (e, _) =>
                            _buildStatsContent(stats, streak, [], null, []),
                      );
                    },
                    loading: () => const DashboardSkeleton(),
                    error: (e, _) =>
                        _buildStatsContent(stats, null, [], null, []),
                  );
                },
                loading: () => const DashboardSkeleton(),
                error: (error, stack) =>
                    _buildErrorState(context, error.toString()),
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
        child: Text(
          'Stats',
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

  Widget _buildErrorState(BuildContext context, String error) {
    return ErrorIllustration(
      type: IllustrationType.error,
      title: 'Failed to load statistics',
      message: error,
      onRetry: () => setState(() {}),
    );
  }

  Widget _buildStatsContent(
    DashboardStatistics stats,
    StreakStats? streak,
    List<DifficultyBreakdownItem> difficulty,
    PerformanceTrend? trend,
    List<SubjectPerformance> subjectStats,
  ) {
    final global = stats.global;
    final averageScore = global.accuracy;
    final totalQuizzes = global.totalQuizzes;
    final totalQuestions = global.totalQuestions;
    final studyTime = (totalQuestions * 0.5).toInt(); // Estimated proxy

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Column(
        children: [
          const SizedBox(height: 10),
          _buildAccuracyCircle(context, averageScore),
          const SizedBox(height: 24),
          Text(
            'Overall Accuracy',
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 32),

          // Summary Row: Quizzes, Questions, Correct/Wrong counts
          FadeInUp(
            duration: const Duration(milliseconds: 400),
            child: Row(
              children: [
                Expanded(
                    child: _buildSummaryCard(
                        context, 'Quizzes', totalQuizzes.toString())),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildSummaryCard(
                        context, 'Correct', global.totalCorrect.toString(),
                        color: const Color(0xFF10B981))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildSummaryCard(
                        context, 'Wrong', global.totalWrong.toString(),
                        color: const Color(0xFFEF4444))),
              ],
            ),
          ),

          const SizedBox(height: 16),

          FadeInUp(
            duration: const Duration(milliseconds: 450),
            child: Row(
              children: [
                Expanded(
                    child: _buildSummaryCard(
                        context, 'Questions', totalQuestions.toString())),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildSummaryCard(
                        context, 'Skipped', global.totalSkipped.toString(),
                        color: const Color(0xFFF59E0B))),
                const SizedBox(width: 12),
                Expanded(
                    child: _buildSummaryCard(
                        context, 'Study Time', '$studyTime min')),
              ],
            ),
          ),

          const SizedBox(height: 32),

          // Daily Activity Chart — always show if we have data from dashboard
          if (stats.dailyActivity.isNotEmpty) ...[
            FadeInUp(
              duration: const Duration(milliseconds: 500),
              child: _buildDailyActivitySection(context, stats.dailyActivity),
            ),
            const SizedBox(height: 32),
          ],

          // Streak section
          if (streak != null) ...[
            FadeInUp(
              duration: const Duration(milliseconds: 600),
              child: _buildStreakSection(context, streak),
            ),
            const SizedBox(height: 32),
          ],

          // Trend section (from separate endpoint)
          if (trend != null && trend.items.isNotEmpty) ...[
            FadeInUp(
              duration: const Duration(milliseconds: 600),
              child: _buildTrendSection(context, trend),
            ),
            const SizedBox(height: 32),
          ],

          if (difficulty.isNotEmpty) ...[
            FadeInUp(
              duration: const Duration(milliseconds: 600),
              delay: const Duration(milliseconds: 300),
              child: _buildDifficultySection(context, difficulty),
            ),
            const SizedBox(height: 32),
          ],

          FadeInUp(
            duration: const Duration(milliseconds: 600),
            delay: const Duration(milliseconds: 400),
            child: _buildPerformanceSummaryCard(context, stats, subjectStats),
          ),

          const SizedBox(height: 32),

          FadeInUp(
            duration: const Duration(milliseconds: 600),
            delay: const Duration(milliseconds: 500),
            child: _buildRecentActivitySection(context),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildAccuracyCircle(BuildContext context, double accuracy) {
    Color scoreColor;
    if (accuracy >= 80) {
      scoreColor = const Color(0xFF10B981);
    } else if (accuracy >= 60) {
      scoreColor = const Color(0xFFF59E0B);
    } else {
      scoreColor = const Color(0xFFEF4444);
    }

    return Container(
      width: 180.w,
      height: 180.w,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: scoreColor.withOpacity(0.1),
          width: 20.w,
        ),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: accuracy),
        duration: const Duration(seconds: 2),
        curve: Curves.easeOutCubic,
        builder: (context, value, child) {
          final percentage = (value / 100).clamp(0.01, 1.0);
          return Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 180.w,
                height: 180.w,
                child: CircularProgressIndicator(
                  value: percentage,
                  strokeWidth: 16.w,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
                  strokeCap: StrokeCap.round,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${value.toInt()}%',
                    style: GoogleFonts.poppins(
                      fontSize: 42.sp,
                      fontWeight: FontWeight.bold,
                      color: scoreColor,
                    ),
                  ),
                  Text(
                    'Correct',
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.grey.shade400
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// Daily Activity bar chart — built from `charts.dailyActivity` in the dashboard response
  Widget _buildDailyActivitySection(
      BuildContext context, List<TrendEntry> activity) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Show last 14 days max for readability
    final items = activity.length > 14
        ? activity.sublist(activity.length - 14)
        : activity;
    final maxY = items.fold<double>(
        0,
        (prev, e) =>
            e.questionsCount > prev ? e.questionsCount.toDouble() : prev);
    final safeMaxY = maxY < 1 ? 10.0 : maxY * 1.2;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 4),
              blurRadius: 12)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.bar_chart,
                    color: Color(0xFF2563EB), size: 20)),
            const SizedBox(width: 12),
            Text('Daily Activity',
                style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : const Color(0xFF0F172A))),
          ]),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: items.isEmpty
                ? Center(
                    child: Text('No activity data to display',
                        style: GoogleFonts.poppins(
                            color: isDark ? Colors.grey.shade500 : Colors.grey.shade400,
                            fontSize: 13,
                            fontWeight: FontWeight.w500)),
                  )
                : BarChart(
                    BarChartData(
                      alignment: items.length == 1 
                          ? BarChartAlignment.center 
                          : BarChartAlignment.spaceEvenly,
                      maxY: safeMaxY,
                      barGroups: items.asMap().entries.map((e) {
                         // Add a tiny toY (e.g. 0.05) if 0 so the bar still shows a minimal tick 
                         // instead of being completely invisible.
                        double val = e.value.questionsCount.toDouble();
                        if (val == 0) val = safeMaxY * 0.02; // 2% minimum height for 0
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: val,
                              color: e.value.questionsCount == 0 
                                  ? (isDark ? Colors.grey.shade700 : Colors.grey.shade300) 
                                  : const Color(0xFF2563EB),
                              width: 16,
                              borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(4), 
                                  topRight: Radius.circular(4)),
                              backDrawRodData: BackgroundBarChartRodData(
                                show: true,
                                toY: safeMaxY,
                                color: isDark 
                                    ? AppColors.darkBackground 
                                    : Colors.grey.shade50,
                              ),
                            )
                          ],
                        );
                      }).toList(),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        show: true,
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              if (value % (safeMaxY / 2).ceil() != 0 && value != safeMaxY && value != 0) return const SizedBox.shrink();
                              return Text(value.toInt().toString(),
                                  style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: isDark ? Colors.grey.shade500 : Colors.grey.shade600));
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 24,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx < 0 || idx >= items.length)
                                return const SizedBox.shrink();
                              
                              final step = (items.length / 6).ceil();
                              if (idx % step != 0 && idx != items.length - 1 && idx != 0) {
                                return const SizedBox.shrink();
                              }
                                
                              final date = DateTime.tryParse(items[idx].date);
                              final label = date != null ? DateFormat('MMM d').format(date) : '';
                              return Padding(
                                padding: const EdgeInsets.only(top: 8.0),
                                child: Text(label,
                                    style: GoogleFonts.poppins(
                                        fontSize: 10, 
                                        fontWeight: FontWeight.w600,
                                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade700)),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(3))),
            const SizedBox(width: 8),
            Text('Questions answered per day',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.grey.shade200 : Colors.grey.shade900,
                )),
          ]),
        ],
      ),
    );
  }

  Widget _buildTrendSection(BuildContext context, PerformanceTrend trend) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 4),
              blurRadius: 12)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Performance Trend',
                  style: GoogleFonts.poppins(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : const Color(0xFF0F172A))),
              _buildTrendIndicator(trend.trendDirection),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: _buildTrendLineChart(context, trend.items),
          ),
          const SizedBox(height: 12),
          Center(
              child: Text('Accuracy over last ${trend.days} days',
                  style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.grey.shade300 : Colors.grey.shade800))),
        ],
      ),
    );
  }

  Widget _buildTrendIndicator(String direction) {
    IconData icon;
    Color color;
    String label;

    if (direction.toLowerCase() == 'improving') {
      icon = Icons.trending_up;
      color = const Color(0xFF10B981);
      label = 'Improving';
    } else if (direction.toLowerCase() == 'declining') {
      icon = Icons.trending_down;
      color = const Color(0xFFEF4444);
      label = 'Declining';
    } else {
      icon = Icons.trending_flat;
      color = const Color(0xFFF59E0B);
      label = 'Stable';
    }

    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 4),
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 12.sp, color: color, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildTrendLineChart(BuildContext context, List<TrendEntry> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    // Sort items by date ASC for chart
    final sortedItems = List<TrendEntry>.from(items)
      ..sort((a, b) => a.date.compareTo(b.date));

    final spots = sortedItems
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.accuracy))
        .toList();

    // LineChart needs at least 2 points to draw correctly without crashing or looking weird
    if (spots.length == 1) {
      spots.add(FlSpot(1.0, spots.first.y));
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return LineChart(
      LineChartData(
        minY: 0,
        maxY: 100,
        minX: 0,
        maxX: spots.length > 1 ? (spots.length - 1).toDouble() : 1.0,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (value) => FlLine(
            color: isDark ? AppColors.darkBorder : Colors.grey.shade200,
            strokeWidth: 1,
            dashArray: [5, 5],
          ),
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 25,
              reservedSize: 36,
              getTitlesWidget: (value, meta) {
                if (value == 0 || value == 25 || value == 50 || value == 75 || value == 100) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0, top: 4.0),
                    child: Text('${value.toInt()}%',
                        style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey.shade500 : Colors.grey.shade600)),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          enabled: true,
          getTouchedSpotIndicator: (LineChartBarData barData, List<int> spotIndexes) {
            return spotIndexes.map((spotIndex) {
              return TouchedSpotIndicatorData(
                const FlLine(color: Colors.white, strokeWidth: 2),
                FlDotData(
                  show: true,
                  getDotPainter: (spot, percent, barData, index) =>
                      FlDotCirclePainter(
                          radius: 4, 
                          color: const Color(0xFF1E293B), 
                          strokeWidth: 2, 
                          strokeColor: Colors.white),
                ),
              );
            }).toList();
          },
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => const Color(0xFF1E293B),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((LineBarSpot touchedSpot) {
                return LineTooltipItem(
                  touchedSpot.y.toStringAsFixed(1) + '%',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF2563EB),
            barWidth: 4,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                      radius: 3, 
                      color: const Color(0xFF2563EB), 
                      strokeWidth: 2, 
                      strokeColor: isDark ? AppColors.darkCardBackground : Colors.white),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFF2563EB).withOpacity(0.15),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStreakSection(BuildContext context, StreakStats streak) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 4),
              blurRadius: 12)
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Activity Streak',
                      style: GoogleFonts.poppins(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : const Color(0xFF0F172A))),
                  Text(
                      streak.todayActive ? 'Keep it up!' : 'Start a quiz today',
                      style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : const Color(0xFF64748B))),
                ],
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF451A03)
                        : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20)),
                child: Row(children: [
                  Pulse(
                    infinite: true,
                    duration: const Duration(seconds: 2),
                    child: const Icon(Icons.local_fire_department,
                        color: Color(0xFFD97706), size: 18),
                  ),
                  const SizedBox(width: 4),
                  Text('${streak.currentStreak}',
                      style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? const Color(0xFFFCD34D)
                              : const Color(0xFF92400E)))
                ]),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children:
                streak.last30Days.skip(streak.last30Days.length - 7).map((day) {
              final date = DateTime.parse(day.date);
              final weekday =
                  ['M', 'T', 'W', 'T', 'F', 'S', 'S'][date.weekday - 1];
              return Column(children: [
                Text(weekday,
                    style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? Colors.grey.shade300
                            : Colors.grey.shade800)),
                const SizedBox(height: 8),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                      color: day.hasActivity
                          ? AppColors.primary
                          : (isDark
                              ? AppColors.darkBackground
                              : Colors.grey.shade200),
                      border: day.hasActivity 
                          ? null 
                          : Border.all(color: isDark ? AppColors.darkBorder : Colors.grey.shade400, width: 1.5),
                      shape: BoxShape.circle),
                  child: day.hasActivity
                      ? const Icon(Icons.check, color: Colors.white, size: 16)
                      : null,
                ),
              ]);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(BuildContext context, String label, String value,
      {Color? color}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final valueColor =
        color ?? (isDark ? AppColors.darkTextPrimary : const Color(0xFF0F172A));
        
    final intValue = int.tryParse(value);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 4),
              blurRadius: 12)
        ],
      ),
      child: Column(children: [
        Text(label,
            style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : const Color(0xFF475569)),
            textAlign: TextAlign.center),
        const SizedBox(height: 8),
        if (intValue != null)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: intValue.toDouble()),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, child) {
              return Text(
                animatedValue.toInt().toString(),
                style: GoogleFonts.poppins(
                    fontSize: 22, fontWeight: FontWeight.bold, color: valueColor),
                textAlign: TextAlign.center,
              );
            },
          )
        else
          Text(value,
              style: GoogleFonts.poppins(
                  fontSize: 22, fontWeight: FontWeight.bold, color: valueColor),
              textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _buildDifficultySection(
      BuildContext context, List<DifficultyBreakdownItem> difficulty) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Map difficulty names to colors
    Color getColor(String diff) {
      switch (diff.toLowerCase()) {
        case 'easy':
          return const Color(0xFF10B981);
        case 'medium':
          return const Color(0xFFF59E0B);
        case 'hard':
          return const Color(0xFFEF4444);
        default:
          return const Color(0xFF6366F1);
      }
    }

    String getLabel(String diff) {
      if (diff.isEmpty || diff == 'null') return 'Untagged';
      return diff[0].toUpperCase() + diff.substring(1);
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Accuracy by Difficulty',
              style: GoogleFonts.poppins(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? AppColors.darkTextPrimary
                      : const Color(0xFF0F172A))),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: difficulty.map((item) {
              return _buildDifficultyItem(
                context,
                getLabel(item.difficulty),
                item.accuracy /
                    100, // API returns 0-100, CircularProgressIndicator expects 0-1
                getColor(item.difficulty),
                item.total,
                item.correct,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildDifficultyItem(
      BuildContext context, String label, double accuracy, Color color, int total, int correct) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(children: [
      Stack(alignment: Alignment.center, children: [
        SizedBox(
            width: 60.w,
            height: 60.w,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: accuracy.clamp(0.0, 1.0)),
              duration: const Duration(seconds: 2),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return CircularProgressIndicator(
                    value: value,
                    strokeWidth: 8,
                    backgroundColor: color.withOpacity(0.1),
                    valueColor: AlwaysStoppedAnimation<Color>(color));
              },
            )),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: accuracy * 100),
          duration: const Duration(seconds: 2),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Text('${value.toInt()}%',
                style: GoogleFonts.poppins(
                    fontSize: 12.sp, fontWeight: FontWeight.bold, color: color));
          },
        ),
      ]),
      const SizedBox(height: 8),
      Text(label,
          style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey.shade300 : Colors.grey.shade700)),
      Text('$correct/$total',
          style: GoogleFonts.poppins(
              fontSize: 10.sp,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.grey.shade500 : Colors.grey.shade600)),
    ]);
  }

  Widget _buildPerformanceSummaryCard(
    BuildContext context,
    DashboardStatistics stats,
    List<SubjectPerformance> subjectStats,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Use the standalone subjectStats if available, fallback to nested dashboard stats
    final subjectPerformance =
        subjectStats.isNotEmpty ? subjectStats : stats.subjectPerformance;
        
    // Look at weakestSubjects if available, otherwise take from subjectPerformance
    final weakestCandidates = stats.weakestSubjects.isNotEmpty 
        ? stats.weakestSubjects 
        : subjectPerformance;
        
    // Take up to 3 subjects with lower accuracy for Needs Focus
    final needsFocusSubjects =
        weakestCandidates.where((s) => s.accuracy < 70).take(3).toList();
        
    // Radar needs all major subjects to form a proper shape (take top 4-6 subjects overall)
    final radarSubjects = subjectPerformance.length >= 3 
        ? subjectPerformance.take(5).toList() 
        : subjectPerformance;
        
    final hasNoData =
        subjectPerformance.isEmpty && stats.global.totalQuizzes == 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              offset: const Offset(0, 4),
              blurRadius: 12)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: const Color(0xFF2563EB).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.insights,
                    color: Color(0xFF2563EB), size: 20)),
            const SizedBox(width: 12),
            Text('Performance Insights',
                style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? AppColors.darkTextPrimary
                        : const Color(0xFF0F172A))),
          ]),
          if (hasNoData) ...[
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkBackground.withOpacity(0.5)
                    : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.analytics_outlined,
                      color: Colors.grey.withOpacity(0.4), size: 48),
                  const SizedBox(height: 12),
                  Text(
                    'No data yet',
                    style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : Colors.grey.shade600),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Complete a quiz to see your performance chart',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                  ),
                ],
              ),
            ),
          ] else ...[
            if (subjectPerformance.isNotEmpty) ...[
              const SizedBox(height: 32),
              Center(
                  child: Text('Weakest Areas Radar',
                      style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : const Color(0xFF64748B)))),
              const SizedBox(height: 16),
              _buildRadarChart(context, radarSubjects),
              const SizedBox(height: 32),
              Text('Subject Performance',
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : const Color(0xFF0F172A))),
              const SizedBox(height: 20),
              _buildSubjectBarChart(context, subjectPerformance),
              const SizedBox(height: 24),
            ],
            if (needsFocusSubjects.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text('Needs Focus',
                  style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFFEF4444))),
              const SizedBox(height: 12),
              ...needsFocusSubjects.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(children: [
                      const Icon(Icons.priority_high,
                          size: 16, color: Color(0xFFEF4444)),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(_formatSubjectName(item.subject),
                              style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : const Color(0xFF334155))))
                    ]),
                  )),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildRadarChart(
      BuildContext context, List<SubjectPerformance> subjects) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (subjects.isEmpty) {
      return Container(
        height: 220.h,
        alignment: Alignment.center,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark
              ? AppColors.darkBackground.withOpacity(0.5)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.analytics_outlined,
                color: Colors.grey.withOpacity(0.5), size: 40),
            const SizedBox(height: 12),
            Text(
              "Complete a quiz to see your performance chart",
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13.sp,
                color: isDark ? Colors.grey.shade400 : Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    var data = List<SubjectPerformance>.from(subjects);
    if (data.length < 3) {
      // Pad to 3 so radar chart doesn't crash
      while (data.length < 3) {
        data.add(SubjectPerformance(
          subject: 'No Data ${data.length + 1}',
          accuracy: 0.0,
          total: 0,
        ));
      }
    }

    return SizedBox(
      height: 240.h,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          dataSets: [
            RadarDataSet(
              fillColor: const Color(0xFFFF5252).withOpacity(0.4), 
              borderColor: const Color(0xFFFF5252),
              entryRadius: 4,
              borderWidth: 2,
              dataEntries: data
                  .map((e) => RadarEntry(value: e.accuracy.toDouble()))
                  .toList(),
            ),
          ],
          radarBackgroundColor: Colors.transparent,
          borderData: FlBorderData(show: false),
          radarBorderData: const BorderSide(color: Colors.transparent),
          titlePositionPercentageOffset: 0.15,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 10.sp,
            color: isDark ? AppColors.darkTextPrimary : const Color(0xFF334155),
            fontWeight: FontWeight.w600,
          ),
          getTitle: (index, angle) {
            final subject = data[index].subject;
            String label = _formatSubjectName(subject);
            
            // Format labels multiline if too long for readability
            if (label.length > 15) {
                final spaceIdx = label.indexOf(' ', 10);
                if (spaceIdx != -1) {
                   label = '${label.substring(0, spaceIdx)}\n${label.substring(spaceIdx + 1)}';
                }
            }
            if (label.length > 25) {
               label = '${label.substring(0, 22)}...';
            }
            // Use angle: 0 so text is always perfectly horizontal and readable
            return RadarChartTitle(text: label, angle: 0);
          },
          tickCount: 4,
          ticksTextStyle: const TextStyle(color: Colors.transparent),
          gridBorderData: BorderSide(
            color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectBarChart(
      BuildContext context, List<SubjectPerformance> subjects) {
    if (subjects.isEmpty) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final displayData = subjects.take(6).toList();
    return SizedBox(
        height: 200,
        child: BarChart(BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (group) => const Color(0xFF1E293B),
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    rod.toY.toStringAsFixed(1),
                    const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          int index = value.toInt();
                          if (index < 0 || index >= displayData.length)
                            return const SizedBox.shrink();
                          String name = _formatSubjectName(displayData[index].subject);
                          String code = name
                              .split(RegExp(r'\s+'))
                              .map((s) => s.isNotEmpty ? s[0].toUpperCase() : "")
                              .join('');
                          if (code.length > 5) code = code.substring(0, 5);
                          return Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(code,
                                  style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : Colors.grey.shade700)));
                        },
                        reservedSize: 28)),
                leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value % 25 != 0) return const SizedBox.shrink();
                          return Text('${value.toInt()}%',
                              style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : Colors.grey.shade700));
                        },
                        reservedSize: 35)),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false))),
            gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) => FlLine(
                    color: isDark ? AppColors.darkBorder : Colors.grey.shade300,
                    strokeWidth: 1)),
            borderData: FlBorderData(show: false),
            barGroups: displayData.asMap().entries.map((entry) {
              return BarChartGroupData(x: entry.key, barRods: [
                BarChartRodData(
                    toY: entry.value.accuracy.toDouble(),
                    color: entry.value.accuracy >= 70
                        ? const Color(0xFF10B981)
                        : const Color(0xFF2563EB),
                    width: 16,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(4)),
                    backDrawRodData: BackgroundBarChartRodData(
                        show: true,
                        toY: 100,
                        color: isDark
                            ? AppColors.darkBackground
                            : Colors.grey.shade100))
              ]);
            }).toList())));
  }

  Widget _buildRecentActivitySection(BuildContext context) {
    final historyAsync = ref
        .watch(quizHistoryProvider((page: 1, limit: 3, completedOnly: false)));
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'Recent Activity',
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
              color:
                  isDark ? AppColors.darkTextPrimary : const Color(0xFF0F172A),
            ),
          ),
        ),
        const SizedBox(height: 16),
        historyAsync.when(
          data: (history) {
            if (history.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBackground : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border:
                      isDark ? Border.all(color: AppColors.darkBorder) : null,
                ),
                child: Center(
                  child: Text(
                    'No recent activity',
                    style: GoogleFonts.poppins(color: Colors.grey),
                  ),
                ),
              );
            }
            return Column(
              children: history
                  .map((item) => _buildRecentQuizItem(context, item))
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
              child: Text('Failed to load history',
                  style: GoogleFonts.poppins(color: Colors.red))),
        ),
      ],
    );
  }

  Widget _buildRecentQuizItem(BuildContext context, QuizSession quiz) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final category = quiz.category ?? 'Practice Session';
    final score = quiz.percentage?.toDouble() ?? quiz.score?.toDouble() ?? 0.0;
    final status = quiz.status.toLowerCase();
    final isCompleted = status == 'completed' || status == 'submitted';

    final dateDisplay = quiz.submittedAt ?? quiz.endTime ?? quiz.startTime;
    final formattedDate =
        DateFormat('MMM dd, h:mm a').format(dateDisplay.toLocal());
    final totalQuestions = quiz.questionCount;
    int correctAnswers = quiz.correctAnswersCount;

    if (correctAnswers == 0 && score > 0 && totalQuestions > 0) {
      correctAnswers = ((score / 100.0) * totalQuestions).round();
    }

    final wrongAnswers = quiz.wrong ??
        (totalQuestions > 0 ? totalQuestions - correctAnswers : 0);

    return GestureDetector(
      onTap: () => _onQuizTap(context, quiz),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkCardBackground : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isDark ? Border.all(color: AppColors.darkBorder) : null,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: (isCompleted ? AppColors.primary : Colors.grey)
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted
                    ? Icons.check_circle_outline
                    : Icons.pending_outlined,
                color: isCompleted ? AppColors.primary : Colors.grey,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category,
                    style: GoogleFonts.poppins(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : const Color(0xFF0F172A),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    isCompleted ? 'Completed' : 'In Progress',
                    style: GoogleFonts.poppins(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            if (isCompleted)
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  formattedDate,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    color: isDark
                        ? AppColors.darkTextTertiary
                        : const Color(0xFF94A3B8),
                  ),
                ),
                if (isCompleted) ...[
                  const SizedBox(height: 8),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 12, color: Color(0xFF10B981)),
                          const SizedBox(width: 2),
                          Text('$correctAnswers',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF10B981))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: const Color(0xFFEF4444).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.cancel,
                              size: 12, color: Color(0xFFEF4444)),
                          const SizedBox(width: 2),
                          Text('$wrongAnswers',
                              style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFFEF4444))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text('$correctAnswers/$totalQuestions',
                        style: GoogleFonts.poppins(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary)),
                  ])
                ] else ...[
                  const SizedBox(height: 8),
                  Text('IN PROGRESS',
                      style: GoogleFonts.poppins(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey)),
                ]
              ]),
          ],
        ),
      ),
    );
  }

  Future<void> _onQuizTap(BuildContext context, QuizSession quiz) async {
    final status = quiz.status.toLowerCase();
    final attemptId = quiz.id;

    if (attemptId.isEmpty || attemptId.startsWith('temp_')) return;

    HapticHelper.lightImpact();

    // Show loading
    CustomLoadingOverlay.show(context, message: 'Loading quiz...');

    try {
      if (status == 'completed' || status == 'submitted') {
        // Fetch full results including perQuestion and full questions if missing
        final fullData = await ApiService.getAttemptResult(attemptId);
        final session = QuizSession.fromJson(fullData);

        if (!context.mounted) return;
        CustomLoadingOverlay.hide(context); // Close loading

        // If questions are missing in result response (server-dependent),
        // we fallback to any available ones or show a minimal review.
        if (session.questions.isEmpty && quiz.questions.isNotEmpty) {
          // Merging might be needed if result API doesn't return full question text
          // But usually GET /result returns everything.
        }

        final List<QuestionResult> results = session.perQuestion.map((pq) {
          // Find question in the session or in the original quiz object
          final question = session.questions.firstWhere(
              (q) => q.id == pq.questionId,
              orElse: () => quiz.questions.firstWhere(
                  (q) => q.id == pq.questionId,
                  orElse: () => Question(
                      id: pq.questionId,
                      examId: '',
                      content: 'Question details not available',
                      options: [],
                      correctAnswer: pq.correctOption,
                      metadata: QuestionMetadata(
                          category: 'Unknown',
                          difficulty: 'unknown',
                          tags: []))));

          return QuestionResult(
            id: question.id,
            text: question.content,
            correctOptionId: pq.correctOption,
            selectedOptionId: pq.selectedOption,
            isCorrect: pq.isCorrect,
            isSkipped: pq.selectedOption == null,
            isSaved: false,
            explanation:
                pq.explanation ?? question.explanation ?? 'No explanation',
            options: question.options
                .map((o) => QuestionOption(id: o.key, text: o.text))
                .toList(),
            category: question.metadata.category,
          );
        }).toList();

        int correctAnswers = 0;
        int incorrectAnswers = 0;
        int skippedAnswers = 0;

        for (var q in results) {
          if (q.isSkipped) skippedAnswers++;
          else if (q.isCorrect) correctAnswers++;
          else incorrectAnswers++;
        }

        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ScreenQuizReview(
              totalTime: session.durationSecondsValue,
              correctAnswers: correctAnswers,
              incorrectAnswers: incorrectAnswers,
              skippedAnswers: skippedAnswers,
              questions: results,
            ),
          ),
        );
      } else {
        // Resume in-progress quiz
        await ref.read(quizSessionProvider.notifier).resumeQuiz(attemptId, ref);
        if (!context.mounted) return;
        CustomLoadingOverlay.hide(context); // Close loading

        final isQuizMode =
            quiz.category?.toLowerCase().contains('quiz') == true ||
                quiz.category?.toLowerCase().contains('questions') == true;

        Navigator.push(
          context,
          CupertinoPageRoute(
            builder: (context) => ScreenCbtAssessment(
                title: isQuizMode ? 'Quizzes' : 'Assessment'),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) CustomLoadingOverlay.hide(context);
      debugPrint('❌ Quiz tap error: $e');
    }
  }
}
