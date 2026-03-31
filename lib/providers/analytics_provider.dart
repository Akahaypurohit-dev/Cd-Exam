import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import '../services/api/api_service.dart';
import '../models/analytics_model.dart';

/// Dashboard Stats Provider
final dashboardStatsProvider = FutureProvider<DashboardStatistics>((ref) async {
  try {
    return await ApiService.getDashboardStats();
  } catch (e) {
    debugPrint('⚠️ Error in dashboardStatsProvider: $e');
    rethrow;
  }
});

/// Streak Stats Provider
final streakStatsProvider = FutureProvider<StreakStats>((ref) async {
  try {
    return await ApiService.getStreakStats();
  } catch (e) {
    debugPrint('⚠️ Error in streakStatsProvider: $e');
    rethrow;
  }
});

/// Performance Trend Provider
final performanceTrendProvider = FutureProvider.family<PerformanceTrend, int>((ref, days) async {
  try {
    return await ApiService.getPerformanceTrend(days: days);
  } catch (e) {
    debugPrint('⚠️ Error in performanceTrendProvider: $e');
    rethrow;
  }
});

/// Subject Analytics Provider
final subjectAnalyticsProvider = FutureProvider<List<SubjectPerformance>>((ref) async {
  try {
    return await ApiService.getSubjectAnalytics();
  } catch (e) {
    debugPrint('⚠️ Error in subjectAnalyticsProvider: $e');
    rethrow;
  }
});

/// Difficulty Breakdown Provider
final difficultyBreakdownProvider = FutureProvider<List<DifficultyBreakdownItem>>((ref) async {
  try {
    return await ApiService.getDifficultyBreakdown();
  } catch (e) {
    debugPrint('⚠️ Error in difficultyBreakdownProvider: $e');
    rethrow;
  }
});

/// Analytics Overview Provider (Legacy Compatibility)
final analyticsOverviewProvider = FutureProvider<AnalyticsOverview?>((ref) async {
  try {
    final stats = await ref.watch(dashboardStatsProvider.future);
    return AnalyticsOverview.fromGlobal(stats.global);
  } catch (e) {
    return null;
  }
});

/// User Rank Provider
final userRankProvider = FutureProvider<UserRank?>((ref) async {
  return null;
});

