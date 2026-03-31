import 'package:dio/dio.dart';

class ApiClient {
  final Dio _dio;

  ApiClient({required String baseUrl, required String userId})
      : _dio = Dio(BaseOptions(
          baseUrl: baseUrl,
          headers: {
            'x-exam-app': 'pmi-capm',
            'x-previous-user-id': userId,
          },
        ));

  Dio get dio => _dio;

  // Example GET request
  Future<Response> getExamList() async {
    return await _dio.get('/exams');
  }

  // Add more methods corresponding to API endpoints
}

