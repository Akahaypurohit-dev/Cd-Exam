import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'firebase_options.dart';
import 'package:cd_exam/config/app_theme.dart';
import 'screens/welcome_screen.dart';
import 'screens/screen2_how_we_help.dart';
import 'screens/screen_daily_streak_flashcards.dart';
import 'screens/screen18_dashboard.dart';

import 'services/storage_service.dart';
import 'services/auth_service.dart';
import 'providers/auth_provider.dart';
import 'providers/user_provider.dart';
import 'providers/exam_provider.dart';
import 'widgets/connectivity_wrapper.dart';
import 'screens/screen6_assessment_welcome.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint('🚀 App Launching...');

  try {
    // Initialize Firebase with platform-specific options
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      debugPrint('✅ Firebase initialized');
    }
  } on FirebaseException catch (e) {
    if (e.code == 'duplicate-app') {
      debugPrint('✅ Firebase already initialized');
    } else {
      debugPrint('❌ Firebase initialization error: $e');
    }
  } catch (e) {
    if (e.toString().contains('duplicate-app')) {
      debugPrint('✅ Firebase already initialized');
    } else {
      debugPrint('❌ Error initializing Firebase: $e');
    }
  }

  try {
    await StorageService.init();
    debugPrint('✅ StorageService initialized');
  } catch (e) {
    debugPrint('❌ Error initializing StorageService: $e');
  }

  // Initialize auth listener
  AuthService.initializeAuthListener();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScreenUtilInit(
      designSize: const Size(393, 852), // iPhone 14 Pro size as default base
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(
          title: 'Prepia CAPM Clone',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.system,
          debugShowCheckedModeBanner: false,
          builder: (context, widget) {
            return ConnectivityWrapper(
               child: widget ?? const SizedBox.shrink(),
            );
          },
          home: child,
        );
      },
      child: _buildHomeScreen(ref),
    );
  }

  Widget _buildHomeScreen(WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => const Scaffold(body: Center(child: Text('Error loading auth state'))),
      data: (user) {
        final hasTappedGetStarted = ref.watch(hasTappedGetStartedProvider);
        final bool localIsOnboardingComplete = StorageService.isOnboardingComplete();
        final bool showDailyFlashcards = StorageService.shouldShowDailyFlashcards();

        if (user == null) {
          // Unauthenticated user logic
          return hasTappedGetStarted ? const Screen2HowWeHelp() : const WelcomeScreen();
        }

        // Authenticated user logic: Wait for backend profile & exams
        final userInfoAsync = ref.watch(userInfoProvider);
        final userExamAsync = ref.watch(userExamMeProvider);
        final assessmentCompletedAsync = ref.watch(assessmentCompletionProvider);

        final isLoading = userInfoAsync.isLoading || userExamAsync.isLoading || assessmentCompletedAsync.isLoading;
        final hasError = userInfoAsync.hasError || userExamAsync.hasError;

        if (isLoading) {
          // DO NOT INTERRUPT THE VISUAL FLOW IF THEY ACTIVELY TAPPED GET STARTED!
          if (hasTappedGetStarted && !localIsOnboardingComplete) {
             return const Screen2HowWeHelp();
          }
          // Otherwise, show persistent loading (they are a returning user waiting for profile sync)
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        if (hasError) {
          // Fallback on error
          if (localIsOnboardingComplete) {
             return showDailyFlashcards ? const DailyStreakFlashcardsScreen() : const Screen18Dashboard();
          }
          return hasTappedGetStarted ? const Screen2HowWeHelp() : const WelcomeScreen();
        }

        final userInfo = userInfoAsync.value;
        final userExam = userExamAsync.value;
        final isAssessmentCompleted = assessmentCompletedAsync.value ?? false;

        // 1. Dashboard Routing: Tripartite Sync
        // a) Is onboardingCompleted true in the backend profile?
        // b) Is the user linked to the correct Template ID?
        // c) Has the assessment been submitted for this Template ID?
        if (userInfo != null && userInfo.onboardingCompleted && 
            userExam != null && userExam.templateId == '69ab8b4165c494ac914a2c39' &&
            isAssessmentCompleted) {
              StorageService.setOnboardingComplete(); // Keep local in sync
              return showDailyFlashcards ? const DailyStreakFlashcardsScreen() : const Screen18Dashboard();
        }

        // 2. Assessment Routing: User completed Onboarding but NOT the assessment
        if (userInfo != null && userInfo.onboardingCompleted) {
            // Important: We don't route them to the dashboard, we route them to the Assessment!
            return const Screen6AssessmentWelcome();
        }

        // 3. Fallback: User hasn't finished onboarding yet
        return hasTappedGetStarted ? const Screen2HowWeHelp() : const WelcomeScreen();
      },
    );
  }
}
