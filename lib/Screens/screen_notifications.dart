import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'package:cd_exam/config/app_constants.dart';
import '../providers/settings_provider.dart';
import 'screen_focus_areas.dart';
import '../widgets/bouncing_wrapper.dart';

class ScreenNotifications extends ConsumerStatefulWidget {
  const ScreenNotifications({super.key});

  @override
  ConsumerState<ScreenNotifications> createState() =>
      _ScreenNotificationsState();
}

class _ScreenNotificationsState extends ConsumerState<ScreenNotifications>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _floatAnimation = Tween<double>(begin: 0, end: 10).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: Column(
            children: [
              const SizedBox(height: AppDimensions.paddingM),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back,
                        color: Colors.white, size: AppDimensions.iconSizeL),
                  ),

                  // Progress Bar
                  Expanded(
                    child: Padding(
                      padding:
                          const EdgeInsets.only(left: AppDimensions.paddingM),
                      child: Stack(
                        children: [
                          Container(
                            height: 6,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          Container(
                            height: 6,
                            width: 250, // Roughly 70-80%
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Title
              Text(
                'Enable Notifications',
                textAlign: TextAlign.center,
                style: AppTextStyles.heading2,
              ),
              const SizedBox(height: 12),
              // Subtitle
              Text(
                'We will use notifications to remind you to study at your selected times. You can turn this off in the settings anytime.',
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyMediumSecondary,
              ),

              const SizedBox(height: 40),

              // Central Illustration (Notification Mockup)
              SizedBox(
                width: double.infinity,
                height: 300,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Background App Grid Mock
                    SizedBox(
                      width: 260,
                      height: 380, // Extends down
                      child: GridView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                        itemCount: 20,
                        itemBuilder: (context, index) {
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                          );
                        },
                      ),
                    ),

                    // Notification Banner with Floating Animation
                    AnimatedBuilder(
                      animation: _floatAnimation,
                      builder: (context, child) {
                        return Positioned(
                          top: 0 + _floatAnimation.value, // Floating effect
                          child: child!,
                        );
                      },
                      child: Container(
                        width: 320,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Icon
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white24),
                              ),
                              child: Image.asset('assets/icons/N1.png',
                                  width: 20, height: 20),
                            ),
                            const SizedBox(width: 16),
                            // Text
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  RichText(
                                    text: TextSpan(
                                      style: AppTextStyles.bodyMedium
                                          .copyWith(fontSize: 14, height: 1.4),
                                      children: const [
                                        TextSpan(
                                            text: 'Time to Study!',
                                            style: TextStyle(
                                                fontWeight: FontWeight.bold)),
                                        TextSpan(
                                            text:
                                                ' - Let\'s get a quick session in before your next break.'),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  // Fake Lines
                                  Container(
                                      height: 4,
                                      width: double.infinity,
                                      color: Colors.white12,
                                      margin: const EdgeInsets.only(bottom: 6)),
                                  Container(
                                      height: 4,
                                      width: 100,
                                      color: Colors.white12),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Next / Enable Buttons
              Consumer(
                builder: (context, ref, child) {
                  final notificationsEnabled =
                      ref.watch(settingsProvider).notifications;

                  return Column(
                    children: [
                      if (notificationsEnabled)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: AppColors.accentGreen.withOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(AppDimensions.radiusL),
                            border: Border.all(
                                color: AppColors.accentGreen.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.check_circle,
                                  color: AppColors.accentGreen),
                              const SizedBox(width: 8),
                              Text(
                                'Already Allowed',
                                style: AppTextStyles.label.copyWith(
                                  color: AppColors.accentGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        BouncingWrapper(
                          child: SizedBox(
                            width: double.infinity,
                            height: AppDimensions.buttonHeight,
                            child: ElevatedButton(
                              onPressed: () {
                                ref
                                    .read(settingsProvider.notifier)
                                    .toggleNotifications(true);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusL),
                                ),
                              ),
                              child: Text(
                                'Enable Notifications',
                                style: AppTextStyles.button,
                              ),
                            ),
                          ),
                        ),
                      if (!notificationsEnabled) const SizedBox(height: 16),
                      BouncingWrapper(
                        child: SizedBox(
                          width: double.infinity,
                          height: AppDimensions.buttonHeight,
                          child: TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                CupertinoPageRoute(
                                    builder: (_) => const ScreenFocusAreas()),
                              );
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(AppDimensions.radiusL),
                              ),
                            ),
                            child: Text(
                              notificationsEnabled ? 'Next' : 'Skip for now',
                              style: AppTextStyles.button.copyWith(
                                color: notificationsEnabled
                                    ? AppColors.primary
                                    : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
