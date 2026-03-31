import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/api_service.dart';

/// Provider for daily flashcards
/// Fetches the latest flashcards from the backend
final dailyFlashcardsProvider = FutureProvider<List<dynamic>>((ref) async {
  return await ApiService.getDailyFlashcards();
});

