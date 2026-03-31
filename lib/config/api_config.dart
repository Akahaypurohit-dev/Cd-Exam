/// API Configuration
///
/// This file contains all API-related configuration.
/// Update the values below when connecting to your backend.
class ApiConfig {
  // ==========================================================================
  // CONFIGURABLE SECTION - Update these values for your backend
  // ==========================================================================

  /// Base URL for API endpoints
  static const String baseUrl =
      "https://exam-app-backend-146313822264.asia-south1.run.app/api/v1/";

  /// API Key (if required by your backend)
  static const String apiKey = "YOUR_API_KEY_HERE";

  /// API Username for basic auth (if required)
  static const String apiUsername = "YOUR_USERNAME_HERE";

  /// API Password for basic auth (if required)
  static const String apiPassword = "YOUR_PASSWORD_HERE";

  /// Request timeout in milliseconds
  static const int connectTimeout = 30000; // 30 seconds

  /// Receive timeout in milliseconds
  static const int receiveTimeout = 30000; // 30 seconds

  // ==========================================================================
  // API Endpoints - Add your endpoints here
  // ==========================================================================

  /// Exam Tenant Slug
  static const String examAppSlug = "pmi-capm";

  /// Authentication endpoints
  static const String authSyncEndpoint = "auth/sync";

  /// User Exam & Onboarding endpoints
  static const String userProfileEndpoint = "user-exams/me/profile";
  static const String userSubjectsEndpoint = "user-exams/me/subjects";
  static const String resetProfileEndpoint = "user-exams/me/profile/reset";

  /// Bookmarks endpoints
  static const String bookmarksEndpoint = "bookmarks";
  static const String checkBookmarkEndpoint = "bookmarks/check";

  // ==========================================================================
  // Helper Methods
  // ==========================================================================

  /// Get full URL for an endpoint
  static String getFullUrl(String endpoint) {
    return "$baseUrl$endpoint";
  }

  /// Check if API is configured
  static bool get isConfigured {
    return baseUrl != "https://your-api-url-here.com" && baseUrl.isNotEmpty;
  }
}

