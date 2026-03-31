import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api/api_service.dart';
import '../models/api_models.dart';
import '../providers/analytics_provider.dart';

/// Provider for user bookmarked questions
final bookmarksProvider = FutureProvider<BookmarksListResponse>((ref) async {
  try {
    return await ApiService.getBookmarks();
  } catch (e) {
    return BookmarksListResponse(success: false, items: [], total: 0);
  }
});

class BookmarkStatusNotifier extends StateNotifier<AsyncValue<bool>> {
  final String questionId;
  final Ref ref;

  BookmarkStatusNotifier(this.questionId, this.ref) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final isBookmarked = await ApiService.checkBookmark(questionId);
      state = AsyncValue.data(isBookmarked);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> toggle() async {
    final currentStatus = state.value ?? false;
    // Optimistic UI update
    state = AsyncValue.data(!currentStatus);
    
    try {
      if (currentStatus) {
        await ApiService.removeBookmark(questionId);
      } else {
        await ApiService.addBookmark(questionId);
      }
      // Refresh the list of all bookmarks
      ref.invalidate(bookmarksProvider);
      ref.invalidate(dashboardStatsProvider);
    } catch (e) {
      // Revert on failure
      state = AsyncValue.data(currentStatus);
    }
  }
}

/// Provider for checking and toggling if a specific question is bookmarked
final bookmarkStatusProvider = StateNotifierProvider.family<BookmarkStatusNotifier, AsyncValue<bool>, String>((ref, id) {
  return BookmarkStatusNotifier(id, ref);
});

