import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api/api_client.dart';
import 'api/api_endpoints.dart';
import '../models/api_models.dart';

/// AI Service
///
/// Handles AI-powered features like chat and question explanations,
/// supporting both standard and streaming responses.
class AiService {
  static final Dio _dio = ApiClient().dio;

  /// Stream AI Chat response
  static Stream<AiTextResponse> streamChat(AiChatRequest request) async* {
    try {
      final response = await _dio.post(
        ApiEndpoints.aiChatStream,
        data: request.toJson(),
        options: Options(responseType: ResponseType.stream),
      );

      final stream = response.data.stream as Stream<List<int>>;
      
      await for (final chunk in stream) {
        final decoded = utf8.decode(chunk);
        final lines = decoded.split('\n');
        
        for (final line in lines) {
          if (line.isEmpty) continue;
          
          try {
            // Usually JSON lines or SSE format
            final jsonStr = line.startsWith('data: ') ? line.substring(6) : line;
            if (jsonStr.trim() == '[DONE]') {
              yield AiTextResponse(text: '', done: true);
              continue;
            }
            
            final Map<String, dynamic> data = json.decode(jsonStr);
            yield AiTextResponse.fromJson(data);
          } catch (e) {
            debugPrint('⚠️ Error parsing AI chunk: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('❌ AI Stream error: $e');
      rethrow;
    }
  }

  /// Stream Question Explanation
  static Stream<AiTextResponse> streamExplain(AiExplainRequest request) async* {
    try {
      final response = await _dio.post(
        ApiEndpoints.aiExplainStream,
        data: request.toJson(),
        options: Options(responseType: ResponseType.stream),
      );

      final stream = response.data.stream as Stream<List<int>>;
      
      await for (final chunk in stream) {
        final decoded = utf8.decode(chunk);
        final lines = decoded.split('\n');
        
        for (final line in lines) {
          if (line.isEmpty) continue;
          
          try {
            final jsonStr = line.startsWith('data: ') ? line.substring(6) : line;
            if (jsonStr.trim() == '[DONE]') {
              yield AiTextResponse(text: '', done: true);
              continue;
            }
            
            final Map<String, dynamic> data = json.decode(jsonStr);
            yield AiTextResponse.fromJson(data);
          } catch (e) {
            debugPrint('⚠️ Error parsing AI Explain chunk: $e');
          }
        }
      }
    } catch (e) {
      debugPrint('❌ AI Explain Stream error: $e');
      rethrow;
    }
  }
}
