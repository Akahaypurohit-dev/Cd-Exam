import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'package:cd_exam/services/auth_service.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import '../utils/haptic_helper.dart';
import '../services/api/api_service.dart';
import '../services/storage_service.dart';
import 'screen_dashboard_home.dart';
import 'screen2_how_we_help.dart';
import '../widgets/custom_loading_overlay.dart';
import '../providers/exam_provider.dart';
import '../utils/error_handler.dart';
import '../widgets/bouncing_wrapper.dart';

class ScreenLogin extends ConsumerStatefulWidget {
  const ScreenLogin({super.key});

  @override
  ConsumerState<ScreenLogin> createState() => _ScreenLoginState();
}

class _ScreenLoginState extends ConsumerState<ScreenLogin> {
  bool _isLoading = false;

  Future<void> _handleSignIn(Future<dynamic> Function() signInMethod) async {
    HapticHelper.lightImpact();
    setState(() {
      _isLoading = true;
    });

    try {
      final credential = await signInMethod();
      if (credential != null && mounted) {
        ref.invalidate(userSubjectsProvider);
        ref.invalidate(userExamMeProvider);
        // Backend sync happens in bg, but let's quickly check profile
        bool routeToDashboard = false;
        try {
          final userExam = await ApiService.getUserExamMe();
          if (userExam != null &&
              userExam.templateId == '69ab8b4165c494ac914a2c39') {
            await StorageService.setOnboardingComplete();
            routeToDashboard = true;
          }
        } catch (e) {
          debugPrint('Profile check error during login: $e');
        }

        if (mounted) {
          if (routeToDashboard) {
            Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                  builder: (context) => const ScreenDashboardHome()),
              (route) => false,
            );
          } else {
            Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                  builder: (context) => const Screen2HowWeHelp()),
              (route) => false,
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.show(context, e.toString(), title: 'Sign In Failed');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleGuestSignIn() async {
    HapticHelper.lightImpact();
    setState(() {
      _isLoading = true;
    });

    try {
      await AuthService.signInAnonymously();
      if (AuthService.currentUser != null && mounted) {
        ref.invalidate(userSubjectsProvider);
        ref.invalidate(userExamMeProvider);
        bool routeToDashboard = false;
        try {
          final userExam = await ApiService.getUserExamMe();
          if (userExam != null &&
              userExam.templateId == '69ab8b4165c494ac914a2c39') {
            await StorageService.setOnboardingComplete();
            routeToDashboard = true;
          }
        } catch (e) {
          debugPrint('Profile check error during guest login: $e');
        }

        if (mounted) {
          if (routeToDashboard) {
            Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                  builder: (context) => const ScreenDashboardHome()),
              (route) => false,
            );
          } else {
            Navigator.pushAndRemoveUntil(
              context,
              CupertinoPageRoute(
                  builder: (context) => const Screen2HowWeHelp()),
              (route) => false,
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.show(context, e.toString(), title: 'Sign In Failed');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading:
            false, // Don't show back arrow if meant to be root
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 1),

              // Logo
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    'E',
                    style: AppTextStyles.h1.copyWith(
                      fontSize: 80.sp,
                      color: AppColors.primaryDark,
                      height: 1,
                    ),
                  ),
                  Container(
                    width: 16.w,
                    height: 16.w,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ),

              SizedBox(height: 24.h),

              Text(
                'Welcome Back',
                style: AppTextStyles.h1.copyWith(
                  color: AppColors.primaryDark,
                  fontSize: 24.sp,
                ),
              ),

              SizedBox(height: 16.h),

              Text(
                'Sign in to continue your learning journey and track your CAPM exam progress.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 14.sp,
                  height: 1.5,
                ),
              ),

              const Spacer(flex: 1),

              if (_isLoading)
                const CustomLoadingOverlay(message: 'Authenticating...')
              else ...[
                // Google Login Button
                BouncingWrapper(
                  child: SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: OutlinedButton.icon(
                      onPressed: () =>
                          _handleSignIn(AuthService.signInWithGoogle),
                      style: OutlinedButton.styleFrom(
                        side:
                            const BorderSide(color: AppColors.border, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.textPrimary,
                      ),
                      icon: Image.asset(
                        'assets/images/google.png',
                        height: 24.w,
                        width: 24.w,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.g_mobiledata_rounded,
                              color: AppColors.primary,
                              size: 18.w,
                            ),
                          );
                        },
                      ),
                      label: Text(
                        'Continue with Google',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 16.h),

                // Apple Login Button (Only show on iOS or Mac)
                if (!kIsWeb && (Platform.isIOS || Platform.isMacOS))
                  Padding(
                    padding: EdgeInsets.only(top: 16.h),
                    child: BouncingWrapper(
                      child: SizedBox(
                        width: double.infinity,
                        height: 56.h,
                        child: OutlinedButton.icon(
                          onPressed: () =>
                              _handleSignIn(AuthService.signInWithApple),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                                color: AppColors.border, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12.r),
                            ),
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                          ),
                          icon:
                              Icon(Icons.apple, color: Colors.white, size: 28.w),
                          label: Text(
                            'Continue with Apple',
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                SizedBox(height: 24.h),

                // Divider
                Row(
                  children: [
                    const Expanded(child: Divider(color: AppColors.border)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        'OR',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textTertiary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: AppColors.border)),
                  ],
                ),

                SizedBox(height: 24.h),

                // Guest Login Button
                BouncingWrapper(
                  child: SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: TextButton(
                      onPressed: _handleGuestSignIn,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                      child: Text(
                        'Continue as Guest',
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                          fontSize: 14.sp,
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}
