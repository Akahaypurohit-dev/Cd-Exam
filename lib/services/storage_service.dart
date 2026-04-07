import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Keys
  static const String keyDifficulty = 'settings_difficulty';
  static const String keyScoreGoal = 'settings_score_goal';
  static const String keyDailyGoal = 'settings_daily_goal';
  static const String keyFocusAreas = 'settings_focus_areas';
  static const String keyHaptic = 'settings_haptic';
  static const String keyNotifications = 'settings_notifications';
  static const String keyAppearance = 'settings_appearance';

  // Onboarding Keys
  static const String keySelfAssessment = 'onboarding_self_assessment';
  static const String keyOnboardingScoreGoal = 'onboarding_score_goal';
  static const String keyPracticeSchedule = 'onboarding_practice_schedule';
  static const String keyExamDate = 'onboarding_exam_date';

  // Getters
  static String getString(String key, {String defaultValue = ''}) {
    return _prefs?.getString(key) ?? defaultValue;
  }

  static bool getBool(String key, {bool defaultValue = false}) {
    return _prefs?.getBool(key) ?? defaultValue;
  }

  static List<String> getStringList(String key) {
    return _prefs?.getStringList(key) ?? [];
  }

  // Setters
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  static Future<void> setStringList(String key, List<String> value) async {
    await _prefs?.setStringList(key, value);
  }

  // Onboarding Complete Logic
  static const String _keyOnboardingComplete = 'onboarding_complete';

  static bool isOnboardingComplete() {
    return getBool(_keyOnboardingComplete);
  }

  static Future<void> setOnboardingComplete() async {
    await setBool(_keyOnboardingComplete, true);
  }

  // Logged out locally Logic
  static const String _keyLoggedOutLocally = 'logged_out_locally';

  static bool isLoggedOutLocally() {
    return getBool(_keyLoggedOutLocally);
  }

  static Future<void> setLoggedOutLocally(bool value) async {
    await setBool(_keyLoggedOutLocally, value);
  }

  // Startup Flashcards Logic
  static const String _keyLastRunDate = 'startup_last_run_date';
  static const String _keyDailyShowCount = 'startup_daily_show_count';

  // Daily Streak Logic
  static const String _keyLastFlashcardDate = 'daily_flashcard_last_date';
  static const String _keyCurrentStreak = 'daily_streak_count';

  static bool shouldShowStartupFlashcards() {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    final lastRunDate = getString(_keyLastRunDate);

    if (lastRunDate != todayStr) {
      // New day, reset count
      return true;
    } else {
      // Same day, check count
      final count = _prefs?.getInt(_keyDailyShowCount) ?? 0;
      return count < 3; // Show max 3 times per day
    }
  }

  static bool shouldShowDailyFlashcards() {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    final lastFlashcardDate = getString(_keyLastFlashcardDate);

    // Show if we haven't shown it today
    return lastFlashcardDate != todayStr;
  }

  static int getCurrentStreak() {
    return _prefs?.getInt(_keyCurrentStreak) ?? 0;
  }

  static Future<void> markDailyFlashcardsViewed() async {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    final lastFlashcardDate = getString(_keyLastFlashcardDate);

    if (lastFlashcardDate == todayStr) return; // Already viewed today

    int currentStreak = _prefs?.getInt(_keyCurrentStreak) ?? 0;

    if (lastFlashcardDate.isNotEmpty) {
      // Re-construct dates to compare safely
      final lastDateParts = lastFlashcardDate.split('-');
      if (lastDateParts.length == 3) {
        final lastDateDt = DateTime(int.parse(lastDateParts[0]),
            int.parse(lastDateParts[1]), int.parse(lastDateParts[2]));

        final difference = DateTime(now.year, now.month, now.day)
            .difference(lastDateDt)
            .inDays;

        if (difference == 1) {
          // Consecutive day
          currentStreak++;
        } else if (difference > 1) {
          // Missed a day or more
          currentStreak = 1;
        }
        // else difference == 0 (handled by early return)
      } else {
        // Error parsing, reset
        currentStreak = 1;
      }
    } else {
      // First time ever
      currentStreak = 1;
    }

    await setString(_keyLastFlashcardDate, todayStr);
    await _prefs?.setInt(_keyCurrentStreak, currentStreak);
  }

  static Future<void> incrementStartupFlashcardCount() async {
    final now = DateTime.now();
    final todayStr = "${now.year}-${now.month}-${now.day}";
    final lastRunDate = getString(_keyLastRunDate);

    int count = 0;
    if (lastRunDate == todayStr) {
      count = _prefs?.getInt(_keyDailyShowCount) ?? 0;
    }

    await setString(_keyLastRunDate, todayStr);
    await _prefs?.setInt(_keyDailyShowCount, count + 1);
  }

  static Future<void> clearAll() async {
    await _prefs?.clear();
  }

  // Active CBT Session Logic (Anti-Crash)
  static const String _keyActiveQuizSession = 'active_quiz_session';

  static Future<void> saveActiveQuizSession(String sessionJson) async {
    await setString(_keyActiveQuizSession, sessionJson);
  }

  static String? getActiveQuizSession() {
    final session = getString(_keyActiveQuizSession);
    return session.isNotEmpty ? session : null;
  }

  static Future<void> clearActiveQuizSession() async {
    await _prefs?.remove(_keyActiveQuizSession);
    await _prefs?.remove('cbt_visited_questions');
    await _prefs?.remove('cbt_marked_questions');
    await _prefs?.remove('cbt_current_index');
  }

  static Future<void> saveCbtState(List<String> visited, List<String> marked, int currentIndex) async {
    await setStringList('cbt_visited_questions', visited);
    await setStringList('cbt_marked_questions', marked);
    await _prefs?.setInt('cbt_current_index', currentIndex);
  }

  static List<String> getVisitedQuestions() => getStringList('cbt_visited_questions');
  static List<String> getMarkedQuestions() => getStringList('cbt_marked_questions');
  static int getCbtCurrentIndex() => _prefs?.getInt('cbt_current_index') ?? 0;

  // AI Explanation Cache
  static String? getCachedAiExplanation(String questionId) {
    final str = getString('ai_explanation_$questionId');
    return str.isNotEmpty ? str : null;
  }

  static Future<void> cacheAiExplanation(String questionId, String explanation) async {
    await setString('ai_explanation_$questionId', explanation);
  }

  // Daily Activity History
  static const String _keyDailyActivityHistory = 'user_daily_activity_history';

  static Future<void> trackAppOpen() async {
    final now = DateTime.now();
    final todayStr =
        "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";

    List<String> history =
        _prefs?.getStringList(_keyDailyActivityHistory) ?? [];

    if (!history.contains(todayStr)) {
      history.add(todayStr);
      await _prefs?.setStringList(_keyDailyActivityHistory, history);
    }
  }

  static bool isDateActive(DateTime date) {
    final dateStr =
        "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    List<String> history =
        _prefs?.getStringList(_keyDailyActivityHistory) ?? [];
    return history.contains(dateStr);
  }
}

