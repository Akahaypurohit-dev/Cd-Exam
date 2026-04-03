import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../services/auth_service.dart';
import '../utils/haptic_helper.dart';
import '../providers/auth_provider.dart';
import '../widgets/bouncing_wrapper.dart';
import '../providers/exam_provider.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    // Eagerly initialize auth in the background
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startBackgroundAuth();
    });
  }

  Future<void> _startBackgroundAuth() async {
    try {
      debugPrint(
          '👤 WelcomeScreen loaded. Eagerly starting Anonymous Sign-In...');
      // Eagerly sign in without awaiting navigation.
      await AuthService.signInAnonymously();
      
      if (mounted) {
        ref.invalidate(userSubjectsProvider);
        ref.invalidate(userExamMeProvider);
      }
    } catch (e) {
      debugPrint('Background auth failed quietly: $e');
      if (mounted) {
        // Show a non-blocking toast
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Background sync issue. You can still continue.',
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white)),
            backgroundColor: AppColors.accentRed,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _handleGetStarted() {
    HapticHelper.lightImpact();
    // Optimistic navigation: instantly tell main.dart to route to next screen!
    ref.read(hasTappedGetStartedProvider.notifier).state = true;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: Stack(
          children: [
            // Background Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.45, 1.0],
                  colors: [
                    AppColors.primaryLight,
                    Color(0xFFEFEEE9), // Matches S11.png background
                    Colors.white,
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    // Logo: Edushift
                    Text(
                      'Edushift',
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 40.sp, // Made larger
                        fontWeight: FontWeight.w900, // Black/Heavy weight
                        color: AppColors.accentOrange,
                        letterSpacing: -0.5,
                      ),
                    ),

                    // Centered and Expanded Image
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24.h),
                          child: Image.asset(
                            'assets/images/G2.png',
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),

                    // Title
                    Text(
                      'PMI CAPM Exam Prep',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(
                        color: AppColors.primaryDark,
                        fontSize: 28.sp,
                        fontWeight: FontWeight.w900,
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Subtitle
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        "Your journey to acing the PMI CAPM exam starts here. Let's get you set up for success!",
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          fontSize: 16.sp,
                          height: 1.5,
                        ),
                      ),
                    ),

                    SizedBox(height: 48.h),

                    // Options
                    SizedBox(
                      width: double.infinity,
                      height: 56.h,
                      child: BouncingWrapper(
                        child: ElevatedButton(
                          onPressed: _handleGetStarted,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: EdgeInsets.zero, // Removed default padding to fix bottom alignment cut-off
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Spacer(), // Flex 1 to evenly balance the right Expanded
                              Text(
                                'Get Started',
                                style: AppTextStyles.button.copyWith(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Expanded(
                                child: Align(
                                  alignment: Alignment.centerRight,
                                  child: Padding(
                                    padding: EdgeInsets.only(right: 24.w),
                                    child: Text(
                                      '✦',
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 24.sp, // Scaled down slightly for vertical harmony
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
