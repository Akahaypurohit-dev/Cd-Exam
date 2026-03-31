import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

/// Secure Storage Service for sensitive data
///
/// Uses flutter_secure_storage for encrypted storage of tokens and credentials.
/// All data is encrypted at rest.
class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
  );

  // Storage Keys
  static const String _keyAccessToken = 'access_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserId = 'user_id';
  static const String _keyBackendUserId = 'backend_user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyUserPhotoUrl = 'user_photo_url';
  static const String _keyApiToken = 'api_token';

  // ==========================================================================
  // Authentication Tokens
  // ==========================================================================

  /// Save Firebase access token
  static Future<void> saveAccessToken(String token) async {
    try {
      await _storage.write(key: _keyAccessToken, value: token);
      debugPrint('✅ Access token saved securely');
    } catch (e) {
      debugPrint('❌ Error saving access token: $e');
      rethrow;
    }
  }

  /// Get Firebase access token
  static Future<String?> getAccessToken() async {
    try {
      return await _storage.read(key: _keyAccessToken);
    } catch (e) {
      debugPrint('❌ Error reading access token: $e');
      return null;
    }
  }

  /// Save refresh token
  static Future<void> saveRefreshToken(String token) async {
    try {
      await _storage.write(key: _keyRefreshToken, value: token);
      debugPrint('✅ Refresh token saved securely');
    } catch (e) {
      debugPrint('❌ Error saving refresh token: $e');
      rethrow;
    }
  }

  /// Get refresh token
  static Future<String?> getRefreshToken() async {
    try {
      return await _storage.read(key: _keyRefreshToken);
    } catch (e) {
      debugPrint('❌ Error reading refresh token: $e');
      return null;
    }
  }

  // ==========================================================================
  // User Information
  // ==========================================================================

  /// Save user ID
  static Future<void> saveUserId(String userId) async {
    try {
      await _storage.write(key: _keyUserId, value: userId);
    } catch (e) {
      debugPrint('❌ Error saving user ID: $e');
    }
  }

  /// Get user ID
  static Future<String?> getUserId() async {
    try {
      return await _storage.read(key: _keyUserId);
    } catch (e) {
      debugPrint('❌ Error reading user ID: $e');
      return null;
    }
  }

  /// Save backend user ID (from /auth/sync)
  static Future<void> saveBackendUserId(String userId) async {
    try {
      await _storage.write(key: _keyBackendUserId, value: userId);
      debugPrint('✅ Backend User ID saved securely');
    } catch (e) {
      debugPrint('❌ Error saving backend user ID: $e');
    }
  }

  /// Get backend user ID
  static Future<String?> getBackendUserId() async {
    try {
      return await _storage.read(key: _keyBackendUserId);
    } catch (e) {
      debugPrint('❌ Error reading backend user ID: $e');
      return null;
    }
  }

  /// Save user email
  static Future<void> saveUserEmail(String email) async {
    try {
      await _storage.write(key: _keyUserEmail, value: email);
    } catch (e) {
      debugPrint('❌ Error saving user email: $e');
    }
  }

  /// Get user email
  static Future<String?> getUserEmail() async {
    try {
      return await _storage.read(key: _keyUserEmail);
    } catch (e) {
      debugPrint('❌ Error reading user email: $e');
      return null;
    }
  }

  /// Save user name
  static Future<void> saveUserName(String name) async {
    try {
      await _storage.write(key: _keyUserName, value: name);
    } catch (e) {
      debugPrint('❌ Error saving user name: $e');
    }
  }

  /// Get user name
  static Future<String?> getUserName() async {
    try {
      return await _storage.read(key: _keyUserName);
    } catch (e) {
      debugPrint('❌ Error reading user name: $e');
      return null;
    }
  }

  /// Save user photo URL
  static Future<void> saveUserPhotoUrl(String photoUrl) async {
    try {
      await _storage.write(key: _keyUserPhotoUrl, value: photoUrl);
    } catch (e) {
      debugPrint('❌ Error saving user photo URL: $e');
    }
  }

  /// Get user photo URL
  static Future<String?> getUserPhotoUrl() async {
    try {
      return await _storage.read(key: _keyUserPhotoUrl);
    } catch (e) {
      debugPrint('❌ Error reading user photo URL: $e');
      return null;
    }
  }

  // ==========================================================================
  // Backend API Credentials
  // ==========================================================================

  /// Save backend API token
  static Future<void> saveApiToken(String token) async {
    try {
      await _storage.write(key: _keyApiToken, value: token);
      debugPrint('✅ API token saved securely');
    } catch (e) {
      debugPrint('❌ Error saving API token: $e');
      rethrow;
    }
  }

  /// Get backend API token
  static Future<String?> getApiToken() async {
    try {
      return await _storage.read(key: _keyApiToken);
    } catch (e) {
      debugPrint('❌ Error reading API token: $e');
      return null;
    }
  }

  // Removed legacy Basic Auth credentials (apiUsername, apiPassword)

  // ==========================================================================
  // Session Management
  // ==========================================================================

  /// Check if user is logged in (has access token)
  static Future<bool> isLoggedIn() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all stored data (logout)
  static Future<void> clearAll() async {
    try {
      await _storage.deleteAll();
      debugPrint('✅ All secure storage cleared');
    } catch (e) {
      debugPrint('❌ Error clearing secure storage: $e');
      rethrow;
    }
  }

  /// Clear only authentication data (keep user preferences)
  static Future<void> clearAuthData() async {
    try {
      await _storage.delete(key: _keyAccessToken);
      await _storage.delete(key: _keyRefreshToken);
      await _storage.delete(key: _keyApiToken);
      debugPrint('✅ Authentication data cleared');
    } catch (e) {
      debugPrint('❌ Error clearing auth data: $e');
      rethrow;
    }
  }

  // ==========================================================================
  // Generic Storage Methods
  // ==========================================================================

  /// Save a generic string value
  static Future<void> saveString(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e) {
      debugPrint('❌ Error saving $key: $e');
      rethrow;
    }
  }

  /// Get a generic string value
  static Future<String?> getString(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e) {
      debugPrint('❌ Error reading $key: $e');
      return null;
    }
  }

  /// Delete a specific key
  static Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e) {
      debugPrint('❌ Error deleting $key: $e');
    }
  }

  // ==========================================================================
  // Role Storage Methods
  // ==========================================================================

  static const String _keyHasUserRole = 'has_user_role';

  /// Save boolean has_user_role
  static Future<void> saveHasUserRole(bool val) async {
    try {
      await _storage.write(key: _keyHasUserRole, value: val.toString());
    } catch (e) {
      debugPrint('❌ Error saving has_user_role: $e');
    }
  }

  /// Get boolean has_user_role
  static Future<bool> getHasUserRole() async {
    try {
      final val = await _storage.read(key: _keyHasUserRole);
      return val == 'true';
    } catch (e) {
      return false;
    }
  }
}

