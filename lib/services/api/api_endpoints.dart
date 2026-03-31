/// API Endpoints
///
/// Centralized endpoint definitions for the backend API.
/// Updated based on Swagger documentation.
class ApiEndpoints {
  // ==========================================================================
  // Statistics Endpoints
  // ==========================================================================

  static const String statsDashboard = 'statistics/dashboard';
  static const String statsStreak = 'statistics/streak';
  static const String statsTrend = 'statistics/performance-trend';
  static const String statsSubjectAnalytics = 'statistics/subject-analytics';
  static const String statsDifficulty = 'statistics/difficulty-breakdown';

  // ==========================================================================
  // Authentication Endpoints
  // ==========================================================================

  static const String authSync = 'auth/sync';
  static const String authLink = 'auth/link';
  static const String authMerge = 'auth/merge';

  // ==========================================================================
  // User Exams Endpoints
  // ==========================================================================

  static const String userExamMe = 'user-exams/me';
  static const String userSubjects = 'user-exams/me/subjects';
  static String userSubjectBySlug(String slug) =>
      'user-exams/me/subjects/$slug';
  static const String userProfile = 'user-exams/me/profile';
  static const String userProfileReset = 'user-exams/me/profile/reset';

  // ==========================================================================
  // Bookmarks Endpoints
  // ==========================================================================

  static const String bookmarks = 'bookmarks';
  static const String checkBookmark = 'bookmarks/check';

  // ==========================================================================
  // Flashcards Endpoints
  // ==========================================================================

  static const String dailyFlashcards = 'flashcards/daily';
  static const String randomFlashcards = 'flashcards/random';

  // ==========================================================================
  // Quiz Attempts Endpoints
  // ==========================================================================

  static const String attempts = 'attempts';
  static String attemptById(String id) => 'attempts/$id';
  static String attemptSubmit(String id) => 'attempts/$id/submit';
  static String attemptResult(String id) => 'attempts/$id/result';
  static const String attemptHistory = 'attempts/history';
  static const String attemptHistoryCompleted = 'attempts/history/completed';
  
  // ==========================================================================
  // AI Endpoints
  // ==========================================================================
  
  static const String aiChat = 'ai/chat';
  static const String aiChatStream = 'ai/chat/stream';
  static const String aiExplain = 'ai/explain';
  static const String aiExplainStream = 'ai/explain/stream';

  // ==========================================================================
  // Admin Endpoints
  // ==========================================================================

  static const String adminSystemDayActive = 'system-day/active';
  static const String adminSystemDayToday = 'system-day/today';

  static const String adminExams = 'exams';
  static String adminExamById(String id) => 'exams/$id';
  static String adminExamBySlug(String slug) => 'exams/by-slug/$slug';

  static String adminExamSubjects(String examId) => 'exams/$examId/subjects';
  static String adminExamSubjectById(String examId, String subjectId) =>
      'exams/$examId/subjects/$subjectId';

  static const String adminQuestions = 'questions';
  static String adminQuestionById(String id) => 'questions/$id';
}

