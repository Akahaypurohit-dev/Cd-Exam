import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../providers/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../providers/auth_provider.dart';
import '../providers/settings_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'screen7_self_assessment.dart';
import 'screen8_score_goal.dart';
import 'screen9_practice_schedule.dart';
import 'screen10_enable_notifications.dart';
import 'screen11_track_across_apps.dart';
import 'screen12_focus_areas.dart';
import 'screen13_quiz_intro.dart';
import 'screen14_generating_plan.dart';
import 'screen_daily_goal.dart';
import 'screen_cbt_assessment.dart';
import 'screen18_dashboard.dart';
import '../services/storage_service.dart';
import '../providers/exam_provider.dart';
import '../widgets/bouncing_wrapper.dart';
import '../services/api/api_service.dart';

class Screen6AssessmentWelcome extends ConsumerStatefulWidget {
  const Screen6AssessmentWelcome({super.key});

  @override
  ConsumerState<Screen6AssessmentWelcome> createState() =>
      _Screen6AssessmentWelcomeState();
}

class _Screen6AssessmentWelcomeState
    extends ConsumerState<Screen6AssessmentWelcome> {
  late PageController _pageController;
  int _currentPage = 0;
  final int _totalPages = 9;

  bool _isSigningIn = false;
  String? _errorMessage;

  Future<void> _handleGoogleSignIn() async {
    if (!mounted) return;
    setState(() {
      _isSigningIn = true;
      _errorMessage = null;
    });

    try {
      debugPrint('👤 Tapped Sign in with Google on AssessmentWelcome. Performing Google Sign-In...');
          
      final authState = ref.read(authStateProvider);
      final user = authState.value;
      UserCredential? userCredential;
      
      try {
        if (user != null && user.isAnonymous) {
          userCredential = await AuthService.linkWithGoogle();
        } else {
          userCredential = await AuthService.signInWithGoogle();
        }
      } catch (authError) {
        if (mounted) {
          setState(() {
            _errorMessage = authError.toString().replaceAll('Exception: ', '');
          });
        }
        rethrow;
      }

      if (userCredential != null && mounted) {
        ref.invalidate(userSubjectsProvider);
        ref.invalidate(userExamMeProvider);
        bool isOnboardingCompleted = false;
        try {
          final profile = await ApiService.getUserProfile();
          if (profile != null && profile.onboardingCompleted) {
            isOnboardingCompleted = true;
          }
        } catch (e) {
          debugPrint('Error fetching profile after sign-in: $e');
        }

        if (mounted) {
          setState(() {
            _isSigningIn = false;
          });
          
          await _showSuccessDialog();
          
          if (mounted) {
            if (isOnboardingCompleted) {
              await StorageService.setOnboardingComplete();
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(
                    builder: (context) => const Screen18Dashboard()),
                (route) => false,
              );
            } else {
              _nextPage();
            }
          }
        }
      }
    } catch (e) {
      debugPrint('❌ Google Sign in error in Welcome: $e');
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception: ', '');
        });
      }
    } finally {
      if (mounted && _isSigningIn) {
        setState(() {
          _isSigningIn = false;
        });
      }
    }
  }

  Future<void> _showSuccessDialog() async {
    if (!mounted) return;

    // Show the dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        // Auto-dismiss after 1.5 seconds
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.rectangle,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: AppColors.primary,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Login Successful',
                  style: AppTextStyles.h2.copyWith(
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Returning to assessment...',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Wait for the same duration as the auto-dismiss timer
    await Future.delayed(const Duration(milliseconds: 1500));
  }

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }



  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() async {
    if (_currentPage == 0) {
      // If user is proceeding past the initial welcome screen without logging in, log them in as a guest
      final user = ref.read(authStateProvider).value;
      if (user == null || (user.isAnonymous && StorageService.isLoggedOutLocally())) {
        try {
          debugPrint('👤 Proceeding as Guest. Starting Anonymous Sign-In...');
          await AuthService.signInAnonymously();
          if (mounted) {
            ref.invalidate(userSubjectsProvider);
            ref.invalidate(userExamMeProvider);
          }
        } catch (e) {
          debugPrint('❌ Guest auth failed: $e');
        }
      }
    }

    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      // 8 is the last page before CBT starts
      final examId = ref.read(currentExamIdProvider);
      if (examId != null) {
        try {
          // Check if already taken using the assessment completion API which is the source of truth
          final isCompleted =
              await ref.read(assessmentCompletionProvider.future);
          if (isCompleted) {
            await StorageService.setOnboardingComplete();
            if (mounted) {
              Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(
                    builder: (context) => const Screen18Dashboard()),
                (route) => false,
              );
            }
            return;
          }

          // Initialize quiz session directly via provider
          await ref.read(quizSessionProvider.notifier).startQuiz(
              examId: examId, templateId: '69ab8b4165c494ac914a2c39');
        } catch (e) {
          debugPrint('❌ Start quiz failed: $e');
        }
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          CupertinoPageRoute(
              builder: (context) => const ScreenCbtAssessment(
                    templateId: '69ab8b4165c494ac914a2c39',
                  )),
        );
      }
    }
  }

  // Calculate progress: 0.0 for Welcome (page 0), then 1/8, 2/8... 8/8 for others
  double get _progressValue {
    if (_currentPage == 0) return 0.0;
    return _currentPage / (_totalPages - 1);
  }

  bool _isNextEnabled(SettingsState settings) {
    switch (_currentPage) {
      case 0:
        return true; // Welcome content
      case 1:
        return settings.selfAssessmentLevel.isNotEmpty; // Screen7SelfAssessment
      case 2:
        return settings.onboardingDailyGoal.isNotEmpty; // ScreenDailyGoal
      case 3:
        return settings.onboardingScoreGoal.isNotEmpty; // Screen8ScoreGoal
      case 4:
        return settings.practiceSchedule.isNotEmpty; // Screen9PracticeSchedule
      case 5:
        return true; // Screen10EnableNotifications (optional)
      case 6:
        return true; // Screen11TrackAcrossApps (optional)
      case 7:
        return settings.focusCategories.isNotEmpty; // Screen12FocusAreas
      case 8:
        return true; // Screen13QuizIntro
      default:
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final settingsState = ref.watch(settingsProvider);

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            AnimatedOpacity(
              opacity: _currentPage == 8 ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 300),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.0, 0.45, 1.0],
                    colors: [
                      AppColors.primaryLight,
                      Color(0xFFEFEEE9),
                      Colors.white,
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  // Header Row: Progress Bar only (Back Button REMOVED)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Row(
                      children: [
                        // const SizedBox(width: 44), // Placeholder if we wanted to balance center, but likely not needed
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Stack(
                                children: [
                                  // Background Line
                                  Container(
                                    height: 8,
                                    width: double.infinity,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  // Foreground Progress Line
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 500),
                                    curve: Curves.easeInOut,
                                    height: 8,
                                    width:
                                        constraints.maxWidth * _progressValue,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        // Only show Skip on Exam Date (2) and Quiz Intro (8) - logic preserved from original
                        if (_currentPage == 2 || _currentPage == 8)
                          Padding(
                            padding: const EdgeInsets.only(left: 16.0),
                            child: GestureDetector(
                              onTap: () {
                                if (_currentPage == 8) {
                                  // Navigate to generating plan screen from quiz intro
                                  Navigator.push(
                                    context,
                                    CupertinoPageRoute(
                                      builder: (context) =>
                                          const Screen14GeneratingPlan(),
                                    ),
                                  );
                                } else {
                                  // For other pages (like exam date), just go to next page
                                  _nextPage();
                                }
                              },
                              child: Text(
                                'Skip',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics:
                          const NeverScrollableScrollPhysics(), // Prevent backward swiping
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      children: [
                        _buildWelcomeContent(authState),
                        const Screen7SelfAssessment(),
                        const ScreenDailyGoal(),
                        const Screen8ScoreGoal(),
                        const Screen9PracticeSchedule(),
                        const Screen10EnableNotifications(),
                        const Screen11TrackAcrossApps(),
                        const Screen12FocusAreas(),
                        const Screen13QuizIntro(),
                        // Future screens will go here
                      ],
                    ),
                  ),

                  // Shared Next Button (Fixed at bottom)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: BouncingWrapper(
                      child: SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed:
                              _isNextEnabled(settingsState) ? _nextPage : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor:
                                AppColors.primary.withOpacity(0.5),
                            disabledForegroundColor:
                                Colors.white.withOpacity(0.5),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            _currentPage == 8 ? 'Start Assessment' : 'Next',
                            style: AppTextStyles.button,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeContent(AsyncValue<User?> authState) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 2),
        // Logo
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'E',
              style: AppTextStyles.h1.copyWith(
                fontSize: 80,
                color: AppColors.primaryDark,
                height: 1,
              ),
            ),
            Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: AppColors.primary, // Bright Blue
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),

        const Spacer(flex: 1),

        // Title
        Text(
          'Welcome to Edushift',
          style: AppTextStyles.h1.copyWith(
            color: AppColors.primaryDark,
          ),
        ),

        const SizedBox(height: 16),

        // Subtitle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Text(
            "Before beginning, let's get to know you so we can create your personalized study plan.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ),

        const Spacer(flex: 1),

        // Google Sign-In / Account Link Button (only show if anonymous or not signed in)
        authState.when(
          data: (user) {
            if (user != null && !user.isAnonymous) {
              // User is already fully signed in with a permanent account, don't show button
              return const SizedBox.shrink();
            }

            // Show Google Sign-In button for anonymous users to upgrade their account
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _isSigningIn
                      ? const SizedBox(
                          height: 48,
                          child: Center(
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : BouncingWrapper(
                          child: SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: OutlinedButton.icon(
                              onPressed: _handleGoogleSignIn,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: AppColors.border,
                                  width: 1.5,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.textPrimary,
                              ),
                              icon: Image.asset(
                                'assets/images/google.png',
                                height: 20,
                                width: 20,
                                errorBuilder: (context, error, stackTrace) {
                                  return Container(
                                    width: 20,
                                    height: 20,
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.g_mobiledata_rounded,
                                      color: AppColors.primary,
                                      size: 16,
                                    ),
                                  );
                                },
                              ),
                              label: Text(
                                'Sign in with Google',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),

                  // Error message
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.accentRed.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.accentRed.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: AppColors.accentRed,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.accentRed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                ],
              ),
            );
          },
          loading: () => const SizedBox(
            height: 48,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, __) => const SizedBox.shrink(),
        ),

        const Spacer(flex: 1),
      ],
    );
  }
}
