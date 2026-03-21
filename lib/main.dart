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
    // 1. Check if user has actively tapped "Get Started"
    final hasTappedGetStarted = ref.watch(hasTappedGetStartedProvider);
    
    // 2. Check local storage for onboarding status
    final bool localIsOnboardingComplete = StorageService.isOnboardingComplete();

    // 3. Early return for Welcome Screen
    if (!hasTappedGetStarted && !localIsOnboardingComplete) {
      return const WelcomeScreen();
    }

    // 4. If onboarding is NOT complete, immediately show onboarding screen
    // This provides the "Instant" feel the user requested.
    if (!localIsOnboardingComplete) {
      return const Screen2HowWeHelp();
    }

    // 5. If onboarding IS complete, we need auth and user info to decide 
    // between Dashboard or Daily Streak.
    final authState = ref.watch(authStateProvider);
    final bool showDailyFlashcards = StorageService.shouldShowDailyFlashcards();

    return authState.when(
      data: (user) {
        if (user == null) {
          // Fallback if auth is lost but onboarding was complete
          return const WelcomeScreen();
        }

        final userInfoAsync = ref.watch(userInfoProvider);

        return userInfoAsync.when(
          data: (userInfo) {
            // Success: Route based on Daily Flashcards setting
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
