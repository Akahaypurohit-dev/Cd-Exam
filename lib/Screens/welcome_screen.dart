import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import '../services/auth_service.dart';
import '../utils/haptic_helper.dart';
import '../providers/auth_provider.dart';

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
      debugPrint('👤 WelcomeScreen loaded. Eagerly starting Anonymous Sign-In...');
      // Eagerly sign in without awaiting navigation.
      await AuthService.signInAnonymously();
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
                  stops: [0.0, 0.4],
                  colors: [
                    AppColors.primaryLight, // Very light blue at top
                    Colors.white,
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: LayoutBuilder(builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            SizedBox(height: 20.h),
                            // Logo: prepia
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'prep',
                                  style: AppTextStyles.h1.copyWith(
                                    fontSize: 32.sp,
                                    color: AppColors.primaryDark,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Custom 'i' dot
                                    Container(
                                      width: 6.w,
                                      height: 6.w,
                                      decoration: const BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(height: 2.h), // Spacing between dot and stick
                                    Text(
                                      'ı', // Stick of 'i' (dotless i)
                                      style: AppTextStyles.h1.copyWith(
                                        fontSize: 32.sp,
                                        color: AppColors.primaryDark,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  'a',
                                  style: AppTextStyles.h1.copyWith(
                                    fontSize: 32.sp,
                                    color: AppColors.primaryDark,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ],
                            ),

                            const Spacer(flex: 2),

                            // Icon: Person + Gear
                            SizedBox(
                              width: 150.w,
                              height: 150.w,
                              child: Stack(
                                children: [
                                  Align(
                                    alignment: Alignment.center,
                                    child: Icon(
                                      Icons.person,
                                      size: 140.w,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    bottom: 0,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white, // Matches background
                                        borderRadius: BorderRadius.circular(40.r),
                                      ),
                                      padding: EdgeInsets.all(4.w),
                                      child: Icon(
                                        Icons.settings,
                                        size: 60.w,
                                        color: AppColors.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Spacer(flex: 1),

                            // Title
                            Text(
                              'PMI CAPM Exam Prep',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.h1.copyWith(
                                color: AppColors.primaryDark,
                                fontSize: 24.sp,
                              ),
                            ),

                            SizedBox(height: 16.h),

                            // Subtitle
                            Text(
                              "Your journey to acing the PMI CAPM exam starts here. Let's get you set up for success!",
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: 14.sp,
                                height: 1.5,
                              ),
                            ),

                            const Spacer(flex: 2),

                            // Options
                            SizedBox(
                              width: double.infinity,
                              height: 56.h,
                              child: ElevatedButton(
                                onPressed: _handleGetStarted,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                ),
                                child: Text(
                                  'Get Started',
                                  style: AppTextStyles.button.copyWith(fontSize: 16.sp),
                                ),
                              ),
                            ),

                            SizedBox(height: 40.h),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
