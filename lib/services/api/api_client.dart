import 'package:dio/dio.dart';
import '../auth_service.dart';
import 'package:flutter/foundation.dart';
import '../../config/api_config.dart';
import '../secure_storage_service.dart';
import 'api_endpoints.dart';

/// API Client
///
/// Centralized HTTP client using Dio with automatic header injection,
/// logging, and error handling.
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late Dio _dio;

  ApiClient._internal() {
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: const Duration(milliseconds: ApiConfig.connectTimeout),
        receiveTimeout: const Duration(milliseconds: ApiConfig.receiveTimeout),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'x-exam-app': ApiConfig.examAppSlug,
        },
      ),
    );

    // Add interceptors
    _dio.interceptors.add(_createLoggingInterceptor());
    _dio.interceptors.add(_createAuthInterceptor());
    _dio.interceptors.add(_createErrorInterceptor());
  }

  /// Get Dio instance
  Dio get dio => _dio;

  // ==========================================================================
  // Interceptors
  // ==========================================================================

  /// Logging Interceptor
 InterceptorsWrapper _createLoggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        debugPrint('🌐 REQUEST[${options.method}] => ${options.uri}');
        debugPrint('Headers: ${options.headers}');

        if (options.data != null) {
          debugPrint('Body: ${options.data}');
        }

        return handler.next(options);
      },
      onResponse: (response, handler) {
        final data = response.data;

        debugPrint(
          '✅ RESPONSE[${response.statusCode}] => ${response.requestOptions.uri}',
        );

        if (data != null) {
          debugPrint('Response Body: $data');

          // 🔥 Handle logical failure (success: false)
          if (data is Map && data['success'] == false) {
            debugPrint('⚠️ API LOGICAL ERROR: ${data['message']}');

            return handler.reject(
              DioException(
                requestOptions: response.requestOptions,
                response: response,
                error: data['message'],
                type: DioExceptionType.badResponse,
              ),
            );
          }
        }

        return handler.next(response);
      },
      onError: (error, handler) {
        final res = error.response;
        final data = res?.data;

        debugPrint(
          '❌ ERROR[${res?.statusCode}] => ${error.requestOptions.uri}',
        );

        if (data != null) {
          debugPrint('Error Body: $data');

          if (data is Map) {
            debugPrint('Message: ${data['message']}');
            debugPrint('Code: ${data['code']}');
            debugPrint('Metadata: ${data['metadata']}');
          }
        } else {
          debugPrint('Error Message: ${error.message}');
        }

        return handler.next(error);
      },
    );
  }

  /// Authentication Interceptor
  /// Always fetches a FRESH Firebase ID token before every request.
  InterceptorsWrapper _createAuthInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) async {
        // 1. Add the mandatory Exam Tenant slug
        options.headers['x-exam-app'] = ApiConfig.examAppSlug;

        // 2. Fetch a FRESH token from Firebase first (avoids stale stored tokens)
        try {
          // Try getting a live token from Firebase SDK
          final user = AuthService.currentUser;
          String? freshToken;
          if (user != null) {
            // forceRefresh=false uses cached token if still valid (not expired),
            // which is efficient and always valid for the current session.
            freshToken = await user.getIdToken(false);
            if (freshToken != null && freshToken.isNotEmpty) {
              // Keep storage in sync
              await SecureStorageService.saveAccessToken(freshToken);
            }
          }

          // Fallback to stored token only if Firebase returned nothing
          final apiToken = freshToken ?? await SecureStorageService.getAccessToken();
          if (apiToken != null && apiToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $apiToken';
          }

          final backendUserId = await SecureStorageService.getBackendUserId();
          if (backendUserId != null && backendUserId.isNotEmpty) {
            options.headers['x-previous-user-id'] = backendUserId;
          }
        } catch (e) {
          debugPrint('⚠️ Error fetching auth headers: $e');
          // Last-resort fallback: use stored token
          try {
            final storedToken = await SecureStorageService.getAccessToken();
            if (storedToken != null && storedToken.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $storedToken';
            }
          } catch (_) {}
        }

        // 3. Debug Logs
        debugPrint("🚨 ATTACHING HEADERS: ${options.headers}");

        return handler.next(options);
      },
    );
  }

  /// Error Interceptor
  /// Handles 401 (token expired) and 403 (access forbidden / stale token) with automatic retry.
  InterceptorsWrapper _createErrorInterceptor() {
    return InterceptorsWrapper(
      onError: (error, handler) async {
        final statusCode = error.response?.statusCode;
        final requestOptions = error.requestOptions;

        // Stop infinite loops: If we've already retried this request once, don't do it again.
        final bool isRetry = requestOptions.extra['isRetry'] ?? false;
        final bool noAutoRefresh =
            requestOptions.extra['noAutoRefresh'] ?? false;

        if ((statusCode == 401 || statusCode == 403) &&
            !isRetry &&
            !noAutoRefresh) {
          // 🚫 Do NOT refresh for quiz attempt endpoints — 403 here means
          // the user doesn't have permission (e.g., anonymous), not a stale token.
          // 🚫 Do NOT refresh for exam endpoints — 403 could mean admin-only route.
          final path = requestOptions.path;
          final isAttemptPath =
              path.contains('/attempts') || path.contains('/submit');
          final isExamAdminPath =
              statusCode == 403 && path.contains('/exams');
          if ((statusCode == 403 && isAttemptPath) || isExamAdminPath) {
            debugPrint(
                'ℹ️ 403 on restricted endpoint ($path) — skipping token refresh');
            return handler.next(error);
          }

          debugPrint(
              '⚠️ $statusCode received — forcing token refresh and retrying...');

          try {
            // Force-refresh the Firebase ID token (ignores cache)
            final newToken = await AuthService.refreshIdToken();
            if (newToken != null && newToken.isNotEmpty) {
              await SecureStorageService.saveAccessToken(newToken);

              // Prepare the retry request
              requestOptions.headers['Authorization'] = 'Bearer $newToken';
              requestOptions.extra['isRetry'] =
                  true; // Mark as retry to prevent loops

              final retryResponse = await _dio.fetch(requestOptions);
              return handler.resolve(retryResponse);
            }
          } catch (e) {
            debugPrint('⚠️ Token force-refresh failed: $e');
          }
        }

        // Handle 428 (Identity not mapped) - Trigger Sync and Retry
        if (statusCode == 428 &&
            requestOptions.path != ApiEndpoints.authSync &&
            !isRetry) {
          debugPrint(
              '⚠️ 428 received (Identity not mapped) — forcing sync and retrying...');
          try {
            final success = await AuthService.syncWithBackend();
            if (success) {
              requestOptions.extra['isRetry'] = true;
              final retryResponse = await _dio.fetch(requestOptions);
              return handler.resolve(retryResponse);
            }
          } catch (e) {
            debugPrint('⚠️ Auto-sync retry failed: $e');
          }
        }

        return handler.next(error);
      },
    );
  }

  // ==========================================================================
  // HTTP Methods
  // ==========================================================================

  /// GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// PATCH request
  Future<Response<T>> patch<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ==========================================================================
  // Error Handling
  // ==========================================================================

  /// Handle Dio errors
  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return Exception(
            'Connection timeout. Please check your internet connection.');

      case DioExceptionType.badResponse:
        return _handleHttpError(
            error.response?.statusCode, error.response?.data);

      case DioExceptionType.cancel:
        return Exception('Request cancelled');

      case DioExceptionType.connectionError:
        return Exception('No internet connection. Please check your network.');

      default:
        return Exception('An unexpected error occurred: ${error.message}');
    }
  }

  /// Handle HTTP status code errors
  Exception _handleHttpError(int? statusCode, dynamic data) {
    switch (statusCode) {
      case 400:
        return Exception('Bad request: ${_extractErrorMessage(data)}');
      case 401:
        return Exception('Unauthorized. Please login again.');
      case 403:
        return Exception('Access forbidden');
      case 404:
        return Exception('Resource not found');
      case 500:
        return Exception('Server error. Please try again later.');
      case 503:
        return Exception('Service unavailable. Please try again later.');
      default:
        return Exception('Error $statusCode: ${_extractErrorMessage(data)}');
    }
  }

  /// Extract error message from response data
  String _extractErrorMessage(dynamic data) {
    if (data == null) return 'Unknown error';

    if (data is Map) {
      final message = data['message'] ?? data['error'] ?? data['detail'];
      final code = data['code'];
      final cause = data['metadata']?['cause']?['message'];

      if (message != null) {
        if (code != null) return '$message ($code)';
        return message.toString();
      }
      if (cause != null) return cause.toString();
      if (code != null) return 'Error code: $code';

      return 'Unknown error';
    }

    return data.toString();
  }
}

/// Convert string to base64
String base64Encode(List<int> input) {
  const String chars =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  String output = '';

  for (int i = 0; i < input.length; i += 3) {
    int a = input[i];
    int b = i + 1 < input.length ? input[i + 1] : 0;
    int c = i + 2 < input.length ? input[i + 2] : 0;

    int n = (a << 16) + (b << 8) + c;

    output += chars[(n >> 18) & 63];
    output += chars[(n >> 12) & 63];
    output += i + 1 < input.length ? chars[(n >> 6) & 63] : '=';
    output += i + 2 < input.length ? chars[n & 63] : '=';
  }

  return output;
}

