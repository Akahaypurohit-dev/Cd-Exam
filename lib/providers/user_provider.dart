import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase;
import 'package:flutter/foundation.dart';
import '../services/api/api_service.dart';
import '../services/storage_service.dart';
import '../models/models.dart';
import 'bookmark_provider.dart';
import 'analytics_provider.dart';
// Provides currentExamIdProvider

/// Current Firebase User Provider
final firebaseUserProvider = StreamProvider<firebase.User?>((ref) {
  return firebase.FirebaseAuth.instance.authStateChanges();
});

/// User Info Provider
/// Fetches and caches user information from the backend
final userInfoProvider = FutureProvider<UserExamProfile?>((ref) async {
  final firebaseUser = ref.watch(firebaseUserProvider).value;

  if (firebaseUser == null) {
    return null;
  }

  try {
    final profile = await ApiService.getUserProfile();
    // Keep local flag in sync so logout/reinstall flows match the server
    if (profile?.onboardingCompleted == true) {
      await StorageService.setOnboardingComplete();
    }
    return profile;
  } catch (e) {
    // User might not be registered in backend yet
    return null;
  }
});

/// User Info State Notifier
/// Allows updating user info and managing state
class UserInfoNotifier extends StateNotifier<AsyncValue<UserExamProfile?>> {
  final Ref ref;
  UserInfoNotifier(this.ref) : super(const AsyncValue.loading());

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final userInfo = await ApiService.getUserProfile();
      if (userInfo?.onboardingCompleted == true) {
        await StorageService.setOnboardingComplete();
      }
      state = AsyncValue.data(userInfo);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> update({
    String? proficiencyLevel,
    String? targetScoreGoal,
    String? preferredStudyTime,
    List<String>? focusAreas,
    DateTime? examDate,
    int? dailyQuestionGoal,
    bool? onboardingCompleted,
  }) async {
    // Capture before loading — AsyncLoading clears `state.value` and would drop
    // onboardingCompleted and other fields on partial profile updates.
    final previousProfile = state.valueOrNull;
    state = const AsyncValue.loading();
    try {
      // Map display labels to backend keys if provided
      String? mappedTargetScore = targetScoreGoal;
      if (mappedTargetScore == 'High Pass') mappedTargetScore = 'HighPass';

      final profile = UserExamProfile(
        userExamId: previousProfile?.userExamId ?? '',
        proficiencyLevel: proficiencyLevel ?? previousProfile?.proficiencyLevel,
        targetScoreGoal: mappedTargetScore ?? previousProfile?.targetScoreGoal,
        preferredStudyTime:
            preferredStudyTime ?? previousProfile?.preferredStudyTime,
        focusAreas: focusAreas ?? previousProfile?.focusAreas,
        dailyQuestionGoal:
            dailyQuestionGoal ?? previousProfile?.dailyQuestionGoal ?? 20,
        onboardingCompleted:
            onboardingCompleted ?? previousProfile?.onboardingCompleted ?? false,
      );

      final updatedProfile = await ApiService.updateUserProfile(profile);
      state = AsyncValue.data(updatedProfile);

      if (onboardingCompleted == true) {
        debugPrint('🎯 Onboarding complete! Triggering global refresh...');
        ref.invalidate(bookmarksProvider);
        ref.invalidate(analyticsOverviewProvider);
        ref.invalidate(userInfoProvider);
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }

  Future<void> register({
    required String firebaseUid,
    required String examId,
    String? displayName,
  }) async {
    state = const AsyncValue.loading();
    try {
      await ApiService.syncAuth();
      await load();
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
    }
  }
}

/// User Info State Notifier Provider
final userInfoNotifierProvider =
    StateNotifierProvider<UserInfoNotifier, AsyncValue<UserExamProfile?>>(
        (ref) {
  return UserInfoNotifier(ref);
});

