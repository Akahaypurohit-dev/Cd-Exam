/// Global Statistics Model
class GlobalStats {
  final int totalQuizzes;
  final int totalQuestions;
  final int totalCorrect;
  final int totalWrong;
  final int totalSkipped;
  final double accuracy;
  final DateTime? lastActivityAt;

  GlobalStats({
    required this.totalQuizzes,
    required this.totalQuestions,
    required this.totalCorrect,
    required this.totalWrong,
    required this.totalSkipped,
    required this.accuracy,
    this.lastActivityAt,
  });

  factory GlobalStats.fromJson(Map<String, dynamic> json) {
    return GlobalStats(
      totalQuizzes: json['totalQuizzes'] ?? 0,
      totalQuestions: json['totalQuestions'] ?? 0,
      totalCorrect: json['totalCorrect'] ?? 0,
      totalWrong: json['totalWrong'] ?? 0,
      totalSkipped: json['totalSkipped'] ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      lastActivityAt: json['lastActivityAt'] != null 
          ? DateTime.parse(json['lastActivityAt']) 
          : null,
    );
  }
}

/// Streak Statistics Model
class StreakStats {
  final int currentStreak;
  final int longestStreak;
  final bool todayActive;
  final List<StreakDay> last30Days;

  StreakStats({
    required this.currentStreak,
    required this.longestStreak,
    required this.todayActive,
    required this.last30Days,
  });

  factory StreakStats.fromJson(Map<String, dynamic> json) {
    return StreakStats(
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      todayActive: json['todayActive'] ?? false,
      last30Days: (json['last30Days'] as List<dynamic>?)
              ?.map((e) => StreakDay.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class StreakDay {
  final String date;
  final bool hasActivity;

  StreakDay({required this.date, required this.hasActivity});

  factory StreakDay.fromJson(Map<String, dynamic> json) {
    return StreakDay(
      date: json['date'] ?? '',
      hasActivity: json['hasActivity'] ?? false,
    );
  }
}

/// Subject Performance Model
class SubjectPerformance {
  final String subject;
  final int total;
  final int? correct;
  final double accuracy;
  final double? avgTimePerQuestion;

  SubjectPerformance({
    required this.subject,
    required this.total,
    this.correct,
    required this.accuracy,
    this.avgTimePerQuestion,
  });

  factory SubjectPerformance.fromJson(Map<String, dynamic> json) {
    return SubjectPerformance(
      subject: json['subject'] ?? '',
      total: json['total'] ?? 0,
      correct: json['correct'],
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      avgTimePerQuestion: (json['avgTimePerQuestion'] as num?)?.toDouble(),
    );
  }

  int get wrong => (total - (correct ?? 0)).clamp(0, total);
}

/// Performance Trend Model
class PerformanceTrend {
  final int days;
  final String trendDirection;
  final List<TrendEntry> items;

  PerformanceTrend({this.days = 30, required this.trendDirection, required this.items});

  factory PerformanceTrend.fromJson(Map<String, dynamic> json) {
    return PerformanceTrend(
      days: json['days'] ?? 30,
      trendDirection: json['trendDirection'] ?? 'stable',
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => TrendEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class TrendEntry {
  final String date;
  final double accuracy;
  final int questionsCount;
  final int quizzesCompleted;
  final double avgTimeTakenSeconds;

  TrendEntry({
    required this.date,
    required this.accuracy,
    required this.questionsCount,
    this.quizzesCompleted = 0,
    this.avgTimeTakenSeconds = 0,
  });

  factory TrendEntry.fromJson(Map<String, dynamic> json) {
    return TrendEntry(
      date: json['date'] ?? '',
      accuracy: (json['avgAccuracy'] as num?)?.toDouble() ?? (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      questionsCount: json['totalQuestions'] ?? json['questionsCount'] ?? 0,
      quizzesCompleted: json['quizzesCompleted'] ?? 0,
      avgTimeTakenSeconds: (json['avgTimeTakenSeconds'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Dashboard Statistics Model (Main Stats Container)
class DashboardStatistics {
  final GlobalStats global;
  final List<TrendEntry> dailyActivity;
  final List<SubjectPerformance> subjectPerformance;
  final List<SubjectPerformance> weakestSubjects;

  DashboardStatistics({
    required this.global,
    required this.dailyActivity,
    required this.subjectPerformance,
    required this.weakestSubjects,
  });

  factory DashboardStatistics.fromJson(Map<String, dynamic> json) {
    return DashboardStatistics(
      global: GlobalStats.fromJson(json['global'] as Map<String, dynamic>),
      dailyActivity: (json['charts']?['dailyActivity'] as List<dynamic>?)
              ?.map((e) => TrendEntry.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      subjectPerformance: (json['charts']?['subjectPerformance'] as List<dynamic>?)
              ?.map((e) => SubjectPerformance.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      weakestSubjects: (json['charts']?['weakestSubjects'] as List<dynamic>?)
              ?.map((e) => SubjectPerformance.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

/// Difficulty Breakdown Item Model
class DifficultyBreakdownItem {
  final String difficulty;
  final int total;
  final int correct;
  final double accuracy;
  final double avgTimePerQuestion;

  DifficultyBreakdownItem({
    required this.difficulty,
    required this.total,
    required this.correct,
    required this.accuracy,
    this.avgTimePerQuestion = 0,
  });

  factory DifficultyBreakdownItem.fromJson(Map<String, dynamic> json) {
    return DifficultyBreakdownItem(
      difficulty: json['difficulty'] ?? 'unknown',
      total: json['total'] ?? 0,
      correct: json['correct'] ?? 0,
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 0.0,
      avgTimePerQuestion: (json['avgTimePerQuestion'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

/// Legacy compatibility models (if needed for other files)
class AnalyticsOverview {
  final int totalQuizzes;
  final int completedQuizzes;
  final double averageScore;
  final double highestScore;
  final int totalTimeSpent;
  final double accuracy;

  AnalyticsOverview({
    required this.totalQuizzes,
    required this.completedQuizzes,
    required this.averageScore,
    required this.highestScore,
    required this.totalTimeSpent,
    required this.accuracy,
  });

  factory AnalyticsOverview.fromGlobal(GlobalStats global) {
    return AnalyticsOverview(
      totalQuizzes: global.totalQuizzes,
      completedQuizzes: global.totalQuizzes, // Approximation
      averageScore: global.accuracy,
      highestScore: global.accuracy,
      totalTimeSpent: 0,
      accuracy: global.accuracy,
    );
  }
}

/// Analytics Dashboard Model (Legacy Wrapper)
class AnalyticsDashboard {
  final AnalyticsOverview overview;
  final List<dynamic> categoryBreakdown;
  final List<dynamic> quizHistory;
  final Map<String, dynamic> scoreDistribution;
  final Map<String, dynamic> insights;

  AnalyticsDashboard({
    required this.overview,
    required this.categoryBreakdown,
    required this.quizHistory,
    required this.scoreDistribution,
    required this.insights,
  });
}

/// User Rank Model
class UserRank {
  final int rank;
  final double score;
  final String userId;
  final String? displayName;

  UserRank({
    required this.rank,
    required this.score,
    required this.userId,
    this.displayName,
  });

  factory UserRank.fromJson(Map<String, dynamic> json) {
    return UserRank(
      rank: json['rank'] as int,
      score: (json['score'] as num).toDouble(),
      userId: json['userId']?.toString() ?? '',
      displayName: json['displayName']?.toString(),
    );
  }
}


