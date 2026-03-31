import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/storage_service.dart';
import '../services/api/api_service.dart';
import '../models/models.dart';
import 'exam_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsState {
  final bool hapticFeedback;
  final bool notifications;
  final String selectedDifficulty;
  final String selectedDailyGoal;
  final String selectedScoreGoal;
  final String selectedAppearance;
  final List<String> focusCategories;

  // Onboarding Data
  final String selfAssessmentLevel;
  final String onboardingScoreGoal;
  final String practiceSchedule;
  final String examDate;
  final String onboardingDailyGoal;

  const SettingsState({
    this.hapticFeedback = true,
    this.notifications = false,
    this.selectedDifficulty = 'Beginner',
    this.selectedDailyGoal = '30 questions / day',
    this.selectedScoreGoal = 'Passing',
    this.selectedAppearance = 'Auto',
    this.focusCategories = const [],
    this.selfAssessmentLevel = '',
    this.onboardingScoreGoal = '',
    this.practiceSchedule = '',
    this.examDate = '',
    this.onboardingDailyGoal = '',
  });

  SettingsState copyWith({
    bool? hapticFeedback,
    bool? notifications,
    String? selectedDifficulty,
    String? selectedDailyGoal,
    String? selectedScoreGoal,
    String? selectedAppearance,
    List<String>? focusCategories,
    String? selfAssessmentLevel,
    String? onboardingScoreGoal,
    String? practiceSchedule,
    String? examDate,
    String? onboardingDailyGoal,
  }) {
    return SettingsState(
      hapticFeedback: hapticFeedback ?? this.hapticFeedback,
      notifications: notifications ?? this.notifications,
      selectedDifficulty: selectedDifficulty ?? this.selectedDifficulty,
      selectedDailyGoal: selectedDailyGoal ?? this.selectedDailyGoal,
      selectedScoreGoal: selectedScoreGoal ?? this.selectedScoreGoal,
      selectedAppearance: selectedAppearance ?? this.selectedAppearance,
      focusCategories: focusCategories ?? this.focusCategories,
      selfAssessmentLevel: selfAssessmentLevel ?? this.selfAssessmentLevel,
      onboardingScoreGoal: onboardingScoreGoal ?? this.onboardingScoreGoal,
      practiceSchedule: practiceSchedule ?? this.practiceSchedule,
      examDate: examDate ?? this.examDate,
      onboardingDailyGoal: onboardingDailyGoal ?? this.onboardingDailyGoal,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  final Ref ref;

  SettingsNotifier(this.ref)
      : super(SettingsState(
          hapticFeedback: StorageService.getBool(StorageService.keyHaptic,
              defaultValue: true),
          notifications: StorageService.getBool(StorageService.keyNotifications,
              defaultValue: false),
          selectedDifficulty: StorageService.getString(
              StorageService.keyDifficulty,
              defaultValue: 'Beginner'),
          selectedDailyGoal: StorageService.getString(
              StorageService.keyDailyGoal,
              defaultValue: '30 questions / day'),
          selectedScoreGoal: StorageService.getString(
              StorageService.keyScoreGoal,
              defaultValue: 'Passing'),
          selectedAppearance: StorageService.getString(
              StorageService.keyAppearance,
              defaultValue: 'Auto'),
          focusCategories:
              StorageService.getStringList(StorageService.keyFocusAreas),
          selfAssessmentLevel:
              StorageService.getString(StorageService.keySelfAssessment),
          onboardingScoreGoal:
              StorageService.getString(StorageService.keyOnboardingScoreGoal),
          practiceSchedule:
              StorageService.getString(StorageService.keyPracticeSchedule),
          examDate: StorageService.getString(StorageService.keyExamDate),
          onboardingDailyGoal: StorageService.getString('onboardingDailyGoal'),
        ));

  void toggleHapticFeedback(bool value) {
    state = state.copyWith(hapticFeedback: value);
    StorageService.setBool(StorageService.keyHaptic, value);
  }

  Future<void> toggleNotifications(bool value) async {
    if (value) {
      final status = await Permission.notification.request();
      if (status.isGranted) {
        state = state.copyWith(notifications: true);
        StorageService.setBool(StorageService.keyNotifications, true);
      } else if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
    } else {
      state = state.copyWith(notifications: false);
      StorageService.setBool(StorageService.keyNotifications, false);
    }
  }

  Future<void> checkNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isGranted) {
      if (!state.notifications) {
        state = state.copyWith(notifications: true);
        StorageService.setBool(StorageService.keyNotifications, true);
      }
    } else {
      if (state.notifications) {
        state = state.copyWith(notifications: false);
        StorageService.setBool(StorageService.keyNotifications, false);
      }
    }
  }

  void setDifficulty(String value) {
    state = state.copyWith(selectedDifficulty: value);
    StorageService.setString(StorageService.keyDifficulty, value);
    _syncWithBackend();
  }

  void setDailyGoal(String value) {
    state = state.copyWith(selectedDailyGoal: value);
    StorageService.setString(StorageService.keyDailyGoal, value);
    _syncWithBackend();
  }

  void setScoreGoal(String value) {
    state = state.copyWith(selectedScoreGoal: value);
    StorageService.setString(StorageService.keyScoreGoal, value);
    _syncWithBackend();
  }

  void setAppearance(String value) {
    state = state.copyWith(selectedAppearance: value);
    StorageService.setString(StorageService.keyAppearance, value);
    // Appearance is usually local-only, no need to sync profile for this
  }

  void updateFocusCategories(List<String> categories) {
    state = state.copyWith(focusCategories: categories);
    StorageService.setStringList(StorageService.keyFocusAreas, categories);
    _syncWithBackend();
  }

  // Onboarding Setters
  void setSelfAssessmentLevel(String value) {
    state = state.copyWith(
      selfAssessmentLevel: value,
      selectedDifficulty: value,
    );
    StorageService.setString(StorageService.keySelfAssessment, value);
    StorageService.setString(StorageService.keyDifficulty, value);
  }

  void setOnboardingScoreGoal(String value) {
    state = state.copyWith(
      onboardingScoreGoal: value,
      selectedScoreGoal: value,
    );
    StorageService.setString(StorageService.keyOnboardingScoreGoal, value);
    StorageService.setString(StorageService.keyScoreGoal, value);
  }

  void setPracticeSchedule(String value) {
    state = state.copyWith(practiceSchedule: value);
    StorageService.setString(StorageService.keyPracticeSchedule, value);
  }

  void setExamDate(String value) {
    state = state.copyWith(examDate: value);
    StorageService.setString(StorageService.keyExamDate, value);
  }

  void setOnboardingDailyGoal(String value) {
    state = state.copyWith(
      onboardingDailyGoal: value,
      selectedDailyGoal: value,
    );
    StorageService.setString('onboardingDailyGoal', value);
    StorageService.setString(StorageService.keyDailyGoal, value);
  }

  Future<void> resetAllProgress() async {
    await StorageService.clearAll();

    // Attempt backend reset
    try {
      await ApiService.resetUserProfile();
      debugPrint('✅ Backend profile reset successful');
    } catch (e) {
      debugPrint('⚠️ Failed to reset backend profile: $e');
    }

    // Reset state to defaults
    state = const SettingsState();
  }

  /// Synchronize the current settings state with the backend UserExamProfile
  Future<void> _syncWithBackend() async {
    try {
      List<String> focusAreaIds = [];
      if (state.focusCategories.isNotEmpty) {
        try {
          final subjects = await ref.read(userSubjectsProvider.future);
          for (final cat in state.focusCategories) {
            final match = subjects.firstWhere(
              (s) => s.name.toLowerCase() == cat.toLowerCase(),
              orElse: () => Subject(id: '', name: cat, slug: cat, weightage: 0),
            );
            // Use ID (24-char hex string) as requested by the backend
            if (match.id.isNotEmpty) {
              focusAreaIds.add(match.id);
            }
          }
        } catch (e) {
          debugPrint('⚠️ Subjects could not be fetched for mapping: $e');
          focusAreaIds = state.focusCategories;
        }
      }

      int currentDailyGoal = 20;
      final dailyGoalParts = state.selectedDailyGoal.split(' ');
      if (dailyGoalParts.isNotEmpty) {
        currentDailyGoal = int.tryParse(dailyGoalParts[0]) ?? 20;
      }

      // Map display labels to backend keys
      String targetScore = state.selectedScoreGoal;
      if (targetScore == 'High Pass') targetScore = 'HighPass';

      final existing = await ApiService.getUserProfile();

      final profile = UserExamProfile(
        userExamId: existing?.userExamId ?? '',
        focusAreas: focusAreaIds,
        proficiencyLevel: state.selectedDifficulty,
        targetScoreGoal: targetScore,
        preferredStudyTime: state.practiceSchedule.isNotEmpty
            ? state.practiceSchedule
            : "Morning",
        dailyQuestionGoal: currentDailyGoal,
        onboardingCompleted: existing?.onboardingCompleted ?? false,
      );

      await ApiService.updateUserProfile(profile);
      debugPrint('✅ Settings synced to backend profile');
    } catch (e) {
      debugPrint('❌ Failed to sync settings to backend profile: $e');
    }
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier(ref);
});

