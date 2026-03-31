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
          title: 'Edushift CAPM Clone',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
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
    final hasTappedGetStarted = ref.watch(hasTappedGetStartedProvider);
    final bool localIsOnboardingComplete =
        StorageService.isOnboardingComplete();

    // Local cache says onboarding is done (or was synced from server earlier).
    if (localIsOnboardingComplete) {
      return _routeToMainApp(ref);
    }

    // Not done locally yet: wait for auth + profile (reinstall / login when
    // server still has onboardingCompleted=true; userInfoProvider syncs prefs).
    final authState = ref.watch(authStateProvider);
    return authState.when(
      data: (user) {
        if (user == null) {
          if (!hasTappedGetStarted) return const WelcomeScreen();
          return const Screen2HowWeHelp();
        }

        final userInfoAsync = ref.watch(userInfoProvider);
        return userInfoAsync.when(
          data: (profile) {
            final assessmentAsync = ref.watch(assessmentCompletionProvider);
            return assessmentAsync.when(
              data: (isAssessmentDone) {
                if (profile?.onboardingCompleted == true || isAssessmentDone) {
                  if (isAssessmentDone) {
                    StorageService.setOnboardingComplete(); // Sync local cache for next launch
                  }
                  return _routeToMainApp(ref);
                }
                if (!hasTappedGetStarted) return const WelcomeScreen();
                return const Screen2HowWeHelp();
              },
              loading: () {
                if (!hasTappedGetStarted) return const WelcomeScreen();
                return const Screen2HowWeHelp();
              },
              error: (_, __) {
                if (profile?.onboardingCompleted == true) {
                  return _routeToMainApp(ref);
                }
                if (!hasTappedGetStarted) return const WelcomeScreen();
                return const Screen2HowWeHelp();
              },
            );
          },
          loading: () {
            if (!hasTappedGetStarted) return const WelcomeScreen();
            return const Screen2HowWeHelp();
          },
          error: (_, __) {
            if (!hasTappedGetStarted) return const WelcomeScreen();
            return const Screen2HowWeHelp();
          },
        );
      },
      loading: () {
        if (!hasTappedGetStarted) return const WelcomeScreen();
        return const Screen2HowWeHelp();
      },
      error: (_, __) => const Scaffold(
        body: Center(child: Text('Error loading auth state')),
      ),
    );
  }

  /// Dashboard vs daily streak — requires Firebase user + profile load.
  Widget _routeToMainApp(WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final bool showDailyFlashcards = StorageService.shouldShowDailyFlashcards();

    return authState.when(
      data: (user) {
        if (user == null) {
          return const WelcomeScreen();
        }

        final userInfoAsync = ref.watch(userInfoProvider);

        return userInfoAsync.when(
          data: (_) {
            if (showDailyFlashcards) {
              return const DailyStreakFlashcardsScreen();
            } else {
              return const Screen18Dashboard();
            }
          },
          loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => const Scaffold(
            body: Center(child: Text('Error loading user profile')),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => const Scaffold(
        body: Center(child: Text('Error loading auth state')),
      ),
    );
  }
}

