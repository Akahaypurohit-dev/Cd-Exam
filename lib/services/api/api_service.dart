import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/foundation.dart';
import '../../models/exam_model.dart';
import '../../models/quiz_session_model.dart';
import '../../models/user_info_model.dart';
import '../../models/api_models.dart';
import '../../models/user_exam_model.dart';
import '../../models/analytics_model.dart';
import '../../config/api_config.dart';
import '../secure_storage_service.dart';
import '../auth_service.dart';
import 'api_client.dart';
import 'api_endpoints.dart';

/// API Service
///
/// High-level API service layer for making backend API calls.
/// Implements endpoints based on the exact OpenAPI spec.
class ApiService {
  static final ApiClient _client = ApiClient();

  // ==========================================================================
  // Authentication API Methods
  // ==========================================================================

  /// Sync user auth state with Firebase ID Token
  static Future<Map<String, dynamic>> syncAuth() async {
    try {
      final response = await _client.post(ApiEndpoints.authSync);

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Auth Sync failed');
    } catch (e) {
      debugPrint('❌ Auth sync error: ${e}');
      rethrow;
    }
  }

  /// Link account with provider
  static Future<Map<String, dynamic>> authLink() async {
    try {
      final response = await _client.post(ApiEndpoints.authLink);

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Auth Link failed');
    } catch (e) {
      debugPrint('❌ Auth link error: $e');
      rethrow;
    }
  }

  /// Merge accounts
  static Future<Map<String, dynamic>> authMerge(String accessToken) async {
    try {
      final response = await _client.post(
        ApiEndpoints.authMerge,
        data: {'accessToken': accessToken},
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Auth Merge failed');
    } catch (e) {
      debugPrint('❌ Auth merge error: $e');
      rethrow;
    }
  }

  /// Track system day (Daily visit tracking)
  static Future<Map<String, dynamic>> trackSystemDay() async {
    try {
      final response = await _client.get(ApiEndpoints.adminSystemDayToday);

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('System day tracking failed');
    } catch (e) {
      debugPrint('❌ System day tracking error: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // Statistics/Analytics API Methods
  // ==========================================================================

  /// Get dashboard statistics
  static Future<DashboardStatistics> getDashboardStats() async {
    try {
      // Always get a fresh token from Firebase before calling stats
      // to avoid 401 from stale stored tokens.
      final fresh = await AuthService.getIdToken(forceRefresh: true);
      if (fresh != null && fresh.isNotEmpty) {
        await SecureStorageService.saveAccessToken(fresh);
        debugPrint('🔑 Fresh token acquired for dashboard call');
      } else {
        // If Firebase returned nothing, force a full sync
        debugPrint('⚠️ Firebase token null — forcing backend sync...');
        await AuthService.syncWithBackend();
      }

      final response = await _client.get(ApiEndpoints.statsDashboard);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return DashboardStatistics.fromJson(data as Map<String, dynamic>);
      }

      throw Exception('Failed to fetch dashboard statistics');
    } catch (e) {
      debugPrint('❌ Get dashboard stats error: $e');
      rethrow;
    }
  }

  /// Get streak statistics
  static Future<StreakStats> getStreakStats() async {
    try {
      final response = await _client.get(ApiEndpoints.statsStreak);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return StreakStats.fromJson(data as Map<String, dynamic>);
      }

      throw Exception('Failed to fetch streak statistics');
    } catch (e) {
      debugPrint('❌ Get streak stats error: $e');
      rethrow;
    }
  }

  /// Get performance trend
  static Future<PerformanceTrend> getPerformanceTrend(
      {required int days}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.statsTrend,
        queryParameters: {'days': days},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return PerformanceTrend.fromJson(data as Map<String, dynamic>);
      }

      throw Exception('Failed to fetch performance trend');
    } catch (e) {
      debugPrint('❌ Get performance trend error: $e');
      rethrow;
    }
  }

  /// Get subject-wise analytics
  static Future<List<SubjectPerformance>> getSubjectAnalytics() async {
    try {
      final response = await _client.get(ApiEndpoints.statsSubjectAnalytics);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        if (data is List) {
          return data
              .map(
                  (e) => SubjectPerformance.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      return [];
    } catch (e) {
      debugPrint('❌ Get subject analytics error: $e');
      rethrow;
    }
  }

  /// Get difficulty breakdown
  static Future<List<DifficultyBreakdownItem>> getDifficultyBreakdown() async {
    try {
      final response = await _client.get(ApiEndpoints.statsDifficulty);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        if (data is List) {
          return data
              .map((e) =>
                  DifficultyBreakdownItem.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }

      return [];
    } catch (e) {
      debugPrint('❌ Get difficulty breakdown error: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // User Profile API Methods
  // ==========================================================================

  /// Get current user's profile
  static Future<UserExamProfile?> getUserProfile() async {
    try {
      final response = await _client.get(ApiEndpoints.userProfile);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return UserExamProfile.fromJson(data as Map<String, dynamic>);
      }

      return null;
    } catch (e) {
      debugPrint('❌ Get user profile error: $e');
      rethrow;
    }
  }

  /// Update user profile
  static Future<UserExamProfile> updateUserProfile(
      UserExamProfile profile) async {
    try {
      final payload = profile.toJson();
      debugPrint('🔵 Final Profile Payload: $payload');

      final response = await _client.put(
        ApiEndpoints.userProfile,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return UserExamProfile.fromJson(data as Map<String, dynamic>);
      }

      throw Exception('Failed to update user profile');
    } catch (e) {
      debugPrint('❌ Update user profile error: $e');
      rethrow;
    }
  }

  /// Get current user profile (Legacy wrapper)
  static Future<UserInfo> getUserInfo() async {
    try {
      final response = await _client.get(ApiEndpoints.userProfile);

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] ?? response.data;
        return UserInfo.fromJson(data as Map<String, dynamic>);
      }

      throw Exception('Failed to fetch user info');
    } catch (e) {
      debugPrint('❌ Get user info error: ${e}');
      rethrow;
    }
  }

  /// Update user profile (Legacy wrapper)
  static Future<UserInfo> updateUserInfo(Map<String, dynamic> data) async {
    try {
      final response = await _client.put(ApiEndpoints.userProfile, data: data);

      if (response.statusCode == 200 && response.data != null) {
        final resData = response.data['data'] ?? response.data;
        return UserInfo.fromJson(resData as Map<String, dynamic>);
      }

      throw Exception('Failed to update user info');
    } catch (e) {
      debugPrint('❌ Update user info error: ${e}');
      rethrow;
    }
  }

  /// Reset user profile
  static Future<void> resetUserProfile() async {
    try {
      final response = await _client.post(ApiEndpoints.userProfileReset);
      if (response.statusCode != 200) {
        throw Exception('Failed to reset user profile');
      }
    } catch (e) {
      debugPrint('❌ Reset user profile error: ${e}');
      rethrow;
    }
  }

  /// Get current user's exam context
  static Future<UserExam?> getUserExamMe() async {
    try {
      final response = await _client.get(ApiEndpoints.userExamMe);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        if (rawData is Map) {
          final data = rawData['data'] ?? rawData;
          if (data is Map<String, dynamic>) {
            return UserExam.fromJson(data);
          }
        }
      }
      return null;
    } catch (e) {
      debugPrint('❌ Get user exam me error: $e');
      return null; // Return null on error to prevent crash
    }
  }

  /// Get list of subjects for the current user's exam
  static Future<List<Subject>> getUserSubjects() async {
    try {
      final response = await _client.get(ApiEndpoints.userSubjects);
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data;
        if (rawData is Map) {
          final data = rawData['data'] ?? rawData;
          if (data is List) {
            return data
                .map((e) => Subject.fromJson(e as Map<String, dynamic>))
                .toList();
          }
        }
      }
      return [];
    } catch (e) {
      debugPrint('❌ Get user subjects error: $e');
      return [];
    }
  }

  /// Get subject with questions by slug
  static Future<Map<String, dynamic>> getSubjectWithQuestions(
      String slug) async {
    try {
      final response = await _client.get(ApiEndpoints.userSubjectBySlug(slug));

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Failed to fetch subject details');
    } catch (e) {
      debugPrint('❌ Get subject with questions error: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // Bookmarks API Methods
  // ==========================================================================

  /// Get all bookmarked questions for the user
  static Future<BookmarksListResponse> getBookmarks() async {
    try {
      final response = await _client.get(ApiEndpoints.bookmarks);
      if (response.statusCode == 200 && response.data != null) {
        return BookmarksListResponse.fromJson(
            response.data as Map<String, dynamic>);
      }
      return BookmarksListResponse(success: false, items: [], total: 0);
    } catch (e) {
      debugPrint('❌ Get bookmarks error: $e');
      rethrow;
    }
  }

  /// Add a bookmark for a question
  static Future<void> addBookmark(String questionId) async {
    try {
      final response = await _client.post(
        ApiEndpoints.bookmarks,
        data: {'questionId': questionId},
      );

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw Exception('Failed to add bookmark');
      }
    } catch (e) {
      debugPrint('❌ Add bookmark error: $e');
      rethrow;
    }
  }

  /// Remove a bookmark for a question
  static Future<void> removeBookmark(String questionId) async {
    try {
      final response = await _client.delete(
        ApiEndpoints.bookmarks,
        data: {'questionId': questionId},
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to remove bookmark');
      }
    } catch (e) {
      debugPrint('❌ Remove bookmark error: $e');
      rethrow;
    }
  }

  /// Check if a question is bookmarked
  static Future<bool> checkBookmark(String questionId) async {
    try {
      final response = await _client.get(
        ApiEndpoints.checkBookmark,
        queryParameters: {'questionId': questionId},
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        if (data is Map) {
          return (data['bookmarked'] as bool?) ?? false;
        }
      }
      return false;
    } catch (e) {
      debugPrint('❌ Check bookmark error: $e');
      return false; // Safely fail
    }
  }

  /// Toggle bookmark for a flashcard/question
  static Future<void> toggleFlashcardBookmark(String questionId) async {
    try {
      final isCurrentlyBookmarked = await checkBookmark(questionId);
      if (isCurrentlyBookmarked) {
        await removeBookmark(questionId);
      } else {
        await addBookmark(questionId);
      }
    } catch (e) {
      debugPrint('❌ Toggle flashcard bookmark error: $e');
      rethrow;
    }
  }

  // ==========================================================================

  /// Get Daily Flashcards
  static Future<List<dynamic>> getDailyFlashcards() async {
    try {
      final response = await _client.get(ApiEndpoints.dailyFlashcards);
      debugPrint('DEBUG FLASHCARD BODY: ${response.data}');
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data['data'];

        if (rawData is List) {
          if (rawData.isEmpty)
            debugPrint(
                '⚠️ Warning: Backend returned empty daily flashcard list');
          return rawData;
        } else if (rawData is Map) {
          // If it has items/flashcards keys, it's a nested list structure
          final items = rawData['items'] ?? rawData['flashcards'];
          if (items is List) {
            return items;
          }
          // Otherwise, it's a single flashcard object - wrap it in a list
          return [rawData];
        }
      }
      debugPrint('⚠️ Warning: No valid flashcard data found in response');
      return [];
    } catch (e) {
      debugPrint('❌ Get daily flashcards error: $e');
      rethrow;
    }
  }

  /// Get Random Flashcards
  static Future<List<dynamic>> getRandomFlashcards(
      {int limit = 10, List<String>? tags}) async {
    try {
      final response = await _client.get(
        ApiEndpoints.randomFlashcards,
        queryParameters: {
          'limit': limit,
          if (tags != null && tags.isNotEmpty) 'tags': tags.join(','),
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final rawData = response.data['data'];
        if (rawData is List) {
          return rawData;
        } else if (rawData is Map) {
          // Robustly handle nested structure: { items: [], total: 0 }
          final items = rawData['items'] ?? rawData['flashcards'] ?? [];
          if (items is List) return items;
        }
      }
      return [];
    } catch (e) {
      debugPrint('❌ Get random flashcards error: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // Quiz Attempts API Methods
  // ==========================================================================

  /// Start a new quiz attempt
  static Future<Map<String, dynamic>> startAttempt(
      Map<String, dynamic> data) async {
    try {
      debugPrint('🟢 StartAttempt payload: $data');
      final response = await _client.post(ApiEndpoints.attempts, data: data);
      debugPrint('🟢 StartAttempt response [${response.statusCode}]: ${response.data}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Failed to start attempt');
    } catch (e) {
      debugPrint('❌ Start attempt error: ${e}');
      rethrow;
    }
  }

  /// Submit an attempt for evaluation
  static Future<Map<String, dynamic>> submitAttempt(String attemptId) async {
    // ── Pre-request guard ─────────────────────────────────────────────────────
    // If the attemptId is empty or a local mock ID, skip the network call
    // entirely. This prevents a malformed URL like `attempts//submit`.
    if (attemptId.isEmpty ||
        attemptId.contains('mock') ||
        attemptId.contains('temp')) {
      debugPrint('ℹ️ Submit skipped — invalid/missing attemptId: "$attemptId"');
      return {'_guestForbidden': true};
    }
    // ─────────────────────────────────────────────────────────────────────────

    final submitUrl = ApiEndpoints.attemptSubmit(attemptId);
    debugPrint('🟢 Submitting attempt → POST /$submitUrl  (id="$attemptId")');

    try {
      final response = await _client.post(submitUrl);

      // Accept both 200 OK and 201 Created — backend may return either.
      if ((response.statusCode == 200 || response.statusCode == 201) &&
          response.data != null) {
        debugPrint('✅ Submit succeeded [${response.statusCode}]');
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Failed to submit attempt (status ${response.statusCode})');
    } catch (e) {
      final errStr = e.toString().toLowerCase();

      // Check error string for 403/401 signals (DioException is wrapped as
      // a generic Exception by _handleError, so string matching is the primary signal).
      final bool isGuestOrUnauthorized = errStr.contains('403') ||
          errStr.contains('401') ||
          errStr.contains('forbidden') ||
          errStr.contains('unauthorized') ||
          errStr.contains('access forbidden') ||
          errStr.contains('not authorized');

      if (isGuestOrUnauthorized) {
        debugPrint(
            'ℹ️ Submit triggered local fallback (guest/forbidden) for ID: $attemptId');
        return {'_guestForbidden': true};
      }
      debugPrint('❌ Submit attempt error: $e');
      rethrow;
    }
  }

  /// Fetch result after submission
  static Future<Map<String, dynamic>> getAttemptResult(String attemptId) async {
    try {
      final response = await _client.get(ApiEndpoints.attemptResult(attemptId));

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Failed to fetch attempt result');
    } catch (e) {
      debugPrint('❌ Get attempt result error: $e');
      rethrow;
    }
  }

  /// Complete a quiz (mapped to submit attempt for backward compatibility)
  static Future<QuizSession> completeQuiz(String quizId) async {
    final result = await submitAttempt(quizId);
    return QuizSession.fromJson(result['data'] ?? result);
  }

  static Future<List<dynamic>> getQuizHistory({
    required String examId,
    required int page,
    required int limit,
    bool completedOnly = true,
  }) async {
    try {
      final endpoint = completedOnly
          ? ApiEndpoints.attemptHistoryCompleted
          : ApiEndpoints.attemptHistory;

      final response = await _client.get(
        endpoint,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        final resData = response.data['data'] ?? response.data;
        if (resData != null && resData['items'] != null) {
          return resData['items'] as List<dynamic>;
        }
        if (resData is List) return resData;
      }

      return [];
    } catch (e) {
      debugPrint('❌ Get quiz history error: $e');
      rethrow;
    }
  }

  /// Check if a specific assessment template has been completed by the user
  static Future<bool> checkIfAssessmentCompleted({
    required String examId,
    required String templateId,
  }) async {
    try {
      final history = await getQuizHistory(
        examId: examId,
        page: 1,
        limit: 50, // Check first 50 attempts
        completedOnly: true,
      );
      
      for (var attempt in history) {
        if (attempt is Map<String, dynamic> && attempt['templateId'] == templateId) {
          return true;
        }
      }
      return false;
    } catch (e) {
      debugPrint('❌ Check assessment completed error: $e');
      return false;
    }
  }

  /// Get attempt by ID
  static Future<Map<String, dynamic>> getAttemptById(String attemptId) async {
    try {
      final response = await _client.get(ApiEndpoints.attemptById(attemptId));

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('Failed to fetch attempt');
    } catch (e) {
      debugPrint('❌ Get attempt error: ${e}');
      rethrow;
    }
  }

  /// Autosave (PATCH) delta for an attempt
  static Future<Map<String, dynamic>> autosaveAttempt({
    required String attemptId,
    required String fromQuestionId,
    required String toQuestionId,
    String? selectedOption,
    bool markedForReview = false,
    int timeDeltaSeconds = 0,
  }) async {
    // URL Guard: Prevent PATCH /attempts/  (missing ID)
    if (attemptId.isEmpty || attemptId.contains('mock')) {
      return {'success': false, 'skipped': true};
    }

    try {
      final response = await _client.patch(
        ApiEndpoints.attemptById(attemptId),
        data: {
          'fromQuestionId': fromQuestionId,
          'toQuestionId': toQuestionId,
          'selectedOption': selectedOption,
          'markedForReview': markedForReview,
          'timeDeltaSeconds': timeDeltaSeconds,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }
      throw Exception('Failed to autosave');
    } catch (e) {
      final errStr = e.toString().toLowerCase();
      if (errStr.contains('403') || errStr.contains('forbidden')) {
        debugPrint(
            'ℹ️ Autosave skipped (403 Forbidden) — Guest user or no permission');
        return {'success': false, 'forbidden': true};
      }
      debugPrint('❌ Autosave error: ${e}');
      rethrow;
    }
  }

  // ==========================================================================
  // Exam API Methods
  // ==========================================================================

  // ==========================================================================
  // AI API Methods
  // ==========================================================================

  /// Send a message to the AI study assistant
  static Future<Map<String, dynamic>> aiChat(
      String message, String? sessionId) async {
    try {
      final response = await _client.post(
        ApiEndpoints.aiChat,
        data: {
          'message': message,
          if (sessionId != null) 'sessionId': sessionId,
        },
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('AI Chat failed');
    } catch (e) {
      debugPrint('❌ AI Chat error: $e');
      rethrow;
    }
  }

  /// Get AI explanation for a question
  static Future<Map<String, dynamic>> aiExplain(String questionId) async {
    try {
      final response = await _client.post(
        ApiEndpoints.aiExplain,
        data: {'questionId': questionId},
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data as Map<String, dynamic>;
      }

      throw Exception('AI Explain failed');
    } catch (e) {
      debugPrint('❌ AI Explain error: $e');
      rethrow;
    }
  }

  /// Stream AI chat responses
  static Stream<String> aiChatStream(String message, String? sessionId) async* {
    try {
      final response = await _client.dio.post<dio.ResponseBody>(
        ApiEndpoints.aiChatStream,
        data: {
          'message': message,
          if (sessionId != null) 'sessionId': sessionId,
        },
        options: dio.Options(
          responseType: dio.ResponseType.stream,
          headers: {
            'Accept': 'text/event-stream',
            'Cache-Control': 'no-cache',
          },
        ),
      );

      if (response.data == null) return;

      final stream = response.data!.stream
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter());

      await for (final line in stream) {
        if (line.trim().isEmpty) continue;
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6);
          try {
            final data = json.decode(jsonStr);
            if (data['chunk'] != null) {
              yield data['chunk'] as String;
            } else if (data['done'] == true) {
              // Full reply is also in 'reply' but we've been yielding chunks
              return;
            }
          } catch (e) {
            debugPrint('⚠️ Error parsing AI stream line: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('❌ AI Chat Stream error: $e');
      yield 'Error: Failed to connect to AI assistant.';
    }
  }

  /// Stream AI explanation for a question
  static Stream<String> aiExplainStream(String questionId) async* {
    try {
      final response = await _client.dio.post<dio.ResponseBody>(
        ApiEndpoints.aiExplainStream,
        data: {'questionId': questionId},
        options: dio.Options(
          responseType: dio.ResponseType.stream,
          headers: {
            'Accept': 'text/event-stream',
            'Cache-Control': 'no-cache',
          },
        ),
      );

      if (response.data == null) {
        debugPrint('⚠️ AI Stream response data is null');
        return;
      }

      debugPrint('🟢 AI Explain stream connected (200 OK)');
      
      final stream = response.data!.stream
          .cast<List<int>>()
          .map((bytes) {
            debugPrint('📡 Stream bytes: ${bytes.length}');
            return bytes;
          })
          .transform(utf8.decoder)
          .map((text) {
            debugPrint('🔤 Stream utf8 decoded: $text');
            return text;
          })
          .transform(const LineSplitter());

      bool yieldedAnything = false;

      await for (final line in stream) {
        debugPrint('📄 Stream line: $line');
        if (line.trim().isEmpty) continue;
        if (line.startsWith('data: ')) {
          final jsonStr = line.substring(6);
          try {
            final data = json.decode(jsonStr);
            if (data['chunk'] != null) {
              yieldedAnything = true;
              yield data['chunk'] as String;
            } else if (data['done'] == true) {
              debugPrint('🛑 AI Stream done');
              return;
            }
          } catch (e) {
            debugPrint('⚠️ Error parsing AI explain stream line: $e');
          }
        }
      }

      if (!yieldedAnything) {
        debugPrint('⚠️ Stream completely finished but yielded NO valid chunks.');
      }
    } catch (e) {
      debugPrint('❌ AI Explain Stream error: $e');
      yield 'Error: Failed to fetch AI explanation.';
    }
  }
}

