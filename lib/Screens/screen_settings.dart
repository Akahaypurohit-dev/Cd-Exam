import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cd_exam/Screens/screen16_premium_plan.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cd_exam/providers/settings_provider.dart';
import 'package:cd_exam/providers/auth_provider.dart';
import 'package:cd_exam/services/auth_service.dart';
import 'package:cd_exam/screens/welcome_screen.dart';
import 'package:cd_exam/utils/haptic_helper.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';

// Import newly created screens
import 'package:cd_exam/Screens/screen_contact_us.dart';
import 'package:cd_exam/Screens/screen_terms.dart';
import 'package:cd_exam/Screens/screen_privacy.dart';
import 'package:cd_exam/widgets/common_header.dart';

class ScreenSettings extends ConsumerStatefulWidget {
  const ScreenSettings({super.key});

  @override
  ConsumerState<ScreenSettings> createState() => _ScreenSettingsState();
}

class _ScreenSettingsState extends ConsumerState<ScreenSettings> {
  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            CommonHeader(
              onPremiumPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const Screen16PremiumPlan(),
                  ),
                );
              },
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 0),
              child: Row(
                children: [
                  Text(
                    'PMI CAPM',
                    style: AppTextStyles.label.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            // Settings Title
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20.h),
              child: Center(
                child: Text(
                  'Settings',
                  style: AppTextStyles.h2,
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // User Profile Section
                    _buildUserProfile(),

                    SizedBox(height: 24.h),

                    // Premium Banner
                    _buildPremiumBanner(),

                    SizedBox(height: 32.h),

                    // Study Settings Section
                    _buildSectionHeader('Study Settings'),
                    SizedBox(height: 16.h),

                    _buildLabel('Focus Categories'),
                    _buildDropdownButton(
                      text: settings.focusCategories.isEmpty
                          ? 'Select categories...'
                          : '${settings.focusCategories.length} selected',
                      onTap: () {
                        HapticHelper.lightImpact();
                        _showFocusCategoriesDialog();
                      },
                    ),

                    _buildLabel('Difficulty'),
                    _buildDropdownButton(
                      text: settings.selectedDifficulty,
                      onTap: () {
                        HapticHelper.lightImpact();
                        _showDifficultyDialog();
                      },
                      hasDropdownIcon: true,
                    ),

                    _buildLabel('Daily Goal'),
                    _buildDropdownButton(
                      text: settings.selectedDailyGoal,
                      onTap: () {
                        HapticHelper.lightImpact();
                        _showDailyGoalDialog();
                      },
                      hasDropdownIcon: true,
                    ),

                    _buildLabel('Score Goal'),
                    _buildDropdownButton(
                      text: settings.selectedScoreGoal,
                      onTap: () {
                        HapticHelper.lightImpact();
                        _showScoreGoalDialog();
                      },
                      hasDropdownIcon: true,
                    ),

                    SizedBox(height: 32.h),

                    // User Preferences Section
                    _buildSectionHeader('User Preferences'),
                    SizedBox(height: 16.h),

                    _buildLabel('Notifications'),
                    _buildSwitchItem(
                      text: 'Enable Notifications',
                      value: settings.notifications,
                      onChanged: (val) {
                        HapticHelper.selectionClick();
                        notifier.toggleNotifications(val);
                      },
                    ),

                    SizedBox(height: 32.h),

                    // Community Section
                    _buildSectionHeader('Community'),
                    SizedBox(height: 16.h),

                    _buildActionItem('Rate us', () {
                      HapticHelper.lightImpact();
                    }),
                    _buildActionItem('Share with a Friend', () {
                      HapticHelper.lightImpact();
                    }),

                    SizedBox(height: 32.h),

                    // Legal Section
                    _buildSectionHeader('Legal'),
                    SizedBox(height: 16.h),

                    _buildActionItem('Contact Us', () {
                      HapticHelper.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ScreenContactUs(),
                        ),
                      );
                    }),
                    _buildActionItem('Terms of Service', () {
                      HapticHelper.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ScreenTerms(),
                        ),
                      );
                    }),
                    _buildActionItem('Privacy Policy', () {
                      HapticHelper.lightImpact();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ScreenPrivacy(),
                        ),
                      );
                    }),

                    SizedBox(height: 32.h),

                    // Progress Section
                    _buildSectionHeader('Progress'),
                    SizedBox(height: 16.h),

                    _buildActionItem('Reset Progress', () {
                      HapticHelper.mediumImpact();
                      _showResetConfirmationDialog();
                    }),

                    SizedBox(height: 32.h),

                    // Account Section
                    _buildSectionHeader('Account'),
                    SizedBox(height: 16.h),

                    if (ref.watch(currentUserProvider)?.isAnonymous == true) ...[
                      _buildActionItem('Link Google Account', () async {
                        HapticHelper.lightImpact();
                        try {
                          // Show loading indicator
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          final result = await AuthService.linkWithGoogle();

                          // Close loading indicator
                          if (mounted) Navigator.pop(context);

                          if (result != null && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Account linked successfully!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                            setState(() {}); // trigger rebuild to hide linking buttons
                          }
                        } catch (e) {
                          // Close loading indicator
                          if (mounted) Navigator.pop(context);

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to link account: ${e.toString().replaceAll('Exception: ', '')}',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }),
                      _buildActionItem('Link Apple Account', () async {
                        HapticHelper.lightImpact();
                        try {
                          // Show loading indicator
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (context) => const Center(
                              child: CircularProgressIndicator(),
                            ),
                          );

                          final result = await AuthService.linkWithApple();

                          // Close loading indicator
                          if (mounted) Navigator.pop(context);

                          if (result != null && mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Account linked successfully!',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                            setState(() {}); // trigger rebuild to hide linking buttons
                          }
                        } catch (e) {
                          // Close loading indicator
                          if (mounted) Navigator.pop(context);

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Failed to link account: ${e.toString().replaceAll('Exception: ', '')}',
                                  style: GoogleFonts.poppins(),
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      }),
                    ],

                    _buildActionItem('Logout', () {
                      HapticHelper.mediumImpact();
                      _showLogoutConfirmationDialog();
                    }),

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

  Widget _buildPremiumBanner() {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const Screen16PremiumPlan(),
          ),
        );
      },
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 20.w),
        decoration: BoxDecoration(
          color: const Color(
              0xFF1D58D8), // Adjust to match image closer if needed, looks like a solid blue or gradient
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1D58D8).withOpacity(0.3),
              offset: Offset(0, 8.h),
              blurRadius: 16.r,
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              'Go Premium',
              style: GoogleFonts.poppins(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 4.h),
            Text(
              'Unlock all Content',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: AppTextStyles.h3.copyWith(
        color: const Color(0xFF0F172A),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, top: 4.h),
      child: Text(
        text,
        style: GoogleFonts.poppins(
          fontSize: 16.sp,
          fontWeight: FontWeight.w400,
          color: const Color(0xFF1E293B), // Darker grey for labels
        ),
      ),
    );
  }

  Widget _buildDropdownButton({
    required String text,
    required VoidCallback onTap,
    bool hasDropdownIcon = true,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 16.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              offset: Offset(0, 2.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0F172A),
              ),
            ),
            if (hasDropdownIcon)
               Icon(
                Icons.keyboard_arrow_down,
                color: const Color(0xFF64748B),
                size: 20.w,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchItem({
    required String text,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.symmetric(
          horizontal: 16.w,
          vertical:
              8.h), // slightly less vertical padding to accommodate switch height
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            offset: Offset(0, 2.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0F172A),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF2563EB), // Blue active
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: const Color(0xFFCBD5E1), // Grey inactive
            trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
          ),
        ],
      ),
    );
  }

  Widget _buildActionItem(String text, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              offset: Offset(0, 2.h),
              blurRadius: 4.r,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFocusCategoriesDialog() {
    final settings = ref.read(settingsProvider);
    List<String> currentSelections = List.from(settings.focusCategories);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.r)),
              child: Container(
                padding: EdgeInsets.all(20.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child:
                              const Icon(Icons.close, color: Color(0xFF0F172A)),
                        ),
                        Text(
                          'Focus Categories',
                          style: GoogleFonts.poppins(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        SizedBox(width: 24.w),
                      ],
                    ),
                    SizedBox(height: 16.h),
                    Text(
                      'This categories will appear once you start 10/20 quick questions quizes or daily quiz',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14.sp,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    SizedBox(height: 24.h),
                    // Categories
                    _buildCategoryCheckbox(
                      'I. Project Management Fundamentals and Core Concepts',
                      currentSelections,
                      (val) {
                        setState(() {
                          if (val!) {
                            currentSelections.add(
                                'I. Project Management Fundamentals and Core Concepts');
                          } else {
                            currentSelections.remove(
                                'I. Project Management Fundamentals and Core Concepts');
                          }
                        });
                      },
                    ),
                    _buildCategoryCheckbox(
                      'II. Predictive, Plan-Based Methodologies',
                      currentSelections,
                      (val) {
                        setState(() {
                          if (val!) {
                            currentSelections.add(
                                'II. Predictive, Plan-Based Methodologies');
                          } else {
                            currentSelections.remove(
                                'II. Predictive, Plan-Based Methodologies');
                          }
                        });
                      },
                    ),
                    _buildCategoryCheckbox(
                      'III. Agile Frameworks/Methodologies',
                      currentSelections,
                      (val) {
                        setState(() {
                          if (val!) {
                            currentSelections
                                .add('III. Agile Frameworks/Methodologies');
                          } else {
                            currentSelections
                                .remove('III. Agile Frameworks/Methodologies');
                          }
                        });
                      },
                    ),
                    _buildCategoryCheckbox(
                      'IV. Business Analysis Frameworks',
                      currentSelections,
                      (val) {
                        setState(() {
                          if (val!) {
                            currentSelections
                                .add('IV. Business Analysis Frameworks');
                          } else {
                            currentSelections
                                .remove('IV. Business Analysis Frameworks');
                          }
                        });
                      },
                    ),

                    SizedBox(height: 24.h),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          ref
                              .read(settingsProvider.notifier)
                              .updateFocusCategories(currentSelections);
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14.h),
                          elevation: 0,
                        ),
                        child: Text(
                          'Save',
                          style: GoogleFonts.poppins(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDifficultyDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDifficultyOption('Beginner'),
                SizedBox(height: 16.h),
                _buildDifficultyOption('Intermediate'),
                SizedBox(height: 16.h),
                _buildDifficultyOption('Advanced'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDifficultyOption(String value) {
    return GestureDetector(
      onTap: () {
        ref.read(settingsProvider.notifier).setDifficulty(value);
        Navigator.pop(context);
      },
      child: Container(
        width: double.infinity,
        color: Colors.transparent, // Ensure hit test works on full width
        child: Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
    );
  }

  void _showDailyGoalDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDailyGoalOption('10 questions / day', 'Casual'),
                SizedBox(height: 16.h),
                _buildDailyGoalOption('20 questions / day', 'Regular'),
                SizedBox(height: 16.h),
                _buildDailyGoalOption('30 questions / day', 'Serious'),
                SizedBox(height: 16.h),
                _buildDailyGoalOption('50 questions / day', 'Intense'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDailyGoalOption(String title, String subtitle) {
    return GestureDetector(
      onTap: () {
        ref.read(settingsProvider.notifier).setDailyGoal(title);
        Navigator.pop(context);
      },
      child: Container(
        width: double.infinity,
        color: Colors.transparent,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: const Color(0xFF0F172A), // Dark text for title
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF475569), // Lighter text for subtitle
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showScoreGoalDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 20.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildScoreGoalOption('Passing'),
                SizedBox(height: 16.h),
                _buildScoreGoalOption('High Pass'),
                SizedBox(height: 16.h),
                _buildScoreGoalOption('Mastery'),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildScoreGoalOption(String value) {
    return GestureDetector(
      onTap: () {
        ref.read(settingsProvider.notifier).setScoreGoal(value);
        Navigator.pop(context);
      },
      child: Container(
        width: double.infinity,
        color: Colors.transparent,
        child: Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryCheckbox(
    String title,
    List<String> currentSelections,
    ValueChanged<bool?> onChanged,
  ) {
    // Check if strict match or line-broken match
    // Ideally use keys or exact strings.
    // Logic: check if currentSelections contains title.
    bool isChecked = currentSelections.contains(title);

    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 12.w),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE2E8F0)),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            SizedBox(
              height: 24.w,
              width: 24.w,
              child: Checkbox(
                value: isChecked,
                onChanged: onChanged,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.r)),
                activeColor: const Color(0xFF2563EB),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14.sp,
                  color: const Color(0xFF334155),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile() {
    final user = ref.watch(currentUserProvider);

    if (user == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            offset: Offset(0, 2.h),
            blurRadius: 4.r,
          ),
        ],
      ),
      child: Row(
        children: [
          // User Avatar
          CircleAvatar(
            radius: 28.r,
            backgroundColor: const Color(0xFF2563EB),
            backgroundImage:
                user.photoURL != null ? NetworkImage(user.photoURL!) : null,
            child: user.photoURL == null
                ? Text(
                    (user.displayName != null && user.displayName!.isNotEmpty)
                        ? user.displayName!.substring(0, 1).toUpperCase()
                        : 'U',
                    style: GoogleFonts.poppins(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
          SizedBox(width: 16.w),
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName ?? 'User',
                  style: GoogleFonts.poppins(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2.h),
                Text(
                  user.email ?? '',
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    color: const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Logout',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          content: Text(
            'Are you sure you want to logout? You will need to sign in again to access the app.',
            style: GoogleFonts.poppins(
              color: const Color(0xFF64748B),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                // Close dialog
                Navigator.pop(context);

                // Show loading indicator
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (context) => const Center(
                    child: CircularProgressIndicator(),
                  ),
                );

                try {
                  HapticHelper.mediumImpact();
                  // Logout
                  await AuthService.signOut();

                  // Close loading indicator
                  if (mounted) Navigator.pop(context);

                  // Invalidate core providers to clear data ghosting
                  ref.invalidate(currentUserProvider);
                  ref.invalidate(authStateProvider);
                  // We could invalidate others like quizProvider, etc if needed.

                  // Navigate to welcome screen
                  if (mounted) {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const WelcomeScreen(),
                      ),
                      (route) => false,
                    );
                  }
                } catch (e) {
                  // Close loading indicator
                  if (mounted) Navigator.pop(context);

                  // Show error
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed to logout: ${e.toString()}',
                          style: GoogleFonts.poppins(),
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              child: Text(
                'Logout',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showResetConfirmationDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Reset Progress',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0F172A),
            ),
          ),
          content: Text(
            'Are you sure you want to reset all progress? This action cannot be undone and will restart the onboarding process.',
            style: GoogleFonts.poppins(
              color: const Color(0xFF64748B),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                HapticHelper.mediumImpact();
                Navigator.pop(context);
                
                // Show loading slightly if doing heavy async reset
                ref.read(settingsProvider.notifier).resetAllProgress();
                
                // If it logs out, we should sign out. Assume 'reset all progress' means deleting anonymous account or wiping local data.
                if (ref.read(currentUserProvider)?.isAnonymous == true) {
                    await AuthService.signOut();
                }
                
                ref.invalidate(currentUserProvider);
                ref.invalidate(authStateProvider);

                if (mounted) {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                    (route) => false,
                  );
                }
              },
              child: Text(
                'Reset',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: Colors.red,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
