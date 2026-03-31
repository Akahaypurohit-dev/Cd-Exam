import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

/// App initialization provider
/// Sets up default exam ID and other initial state
class AppInitNotifier extends StateNotifier<bool> {
  AppInitNotifier() : super(false);

  Future<void> initialize(WidgetRef ref) async {
    // Set default exam ID (hardcoded for now)
    ref.read(currentExamIdProvider.notifier).state = 'pmi-capm';

    // Ensure identity is synced with backend (prevents 403s/428s for existing sessions)
    // This is especially important for anonymous users who might need to be provisioned in the DB.
    try {
      final success = await AuthService.syncWithBackend();
      if (!success) {
        print('⚠️ AppInit identity sync returned false');
      }
    } catch (e) {
      // Log error but don't block app launch
      print('⚠️ AppInit identity sync failed: $e');
    }

    state = true; // Initialization complete
  }
}

final appInitProvider = StateNotifierProvider<AppInitNotifier, bool>((ref) {
  return AppInitNotifier();
});

/// Current Exam ID Provider
/// Hardcoded to "pmi-capm" for development
/// TODO: Make this dynamic based on user selection
final currentExamIdProvider = StateProvider<String?>((ref) {
  // Return hardcoded exam ID for now
  return 'pmi-capm';
});

