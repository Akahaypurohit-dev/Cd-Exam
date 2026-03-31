import 'package:flutter/cupertino.dart';
import 'package:cd_exam/Screens/assessment_intro_screen.dart';
import 'package:flutter/material.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'package:cd_exam/config/app_constants.dart';
import 'package:cd_exam/models/onboarding_model.dart';
import '../widgets/bouncing_wrapper.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPageModel> _pages = [
    // Page 1: How we help (replacing Screen 2)
    OnboardingPageModel(
      title: 'How we will help you\npass the exam?',
      features: [
        OnboardingFeature(
          icon: Icons.calendar_today_outlined,
          title: 'Personalized Study Plan',
          description:
              'We\'ll ask you a few questions to create a study plan that fits your knowledge and schedule.',
        ),
        OnboardingFeature(
          icon: Icons.format_list_bulleted,
          title: 'Access to 1309+ Questions',
          description:
              'You\'ll get access to a 1309+ questions across 4 key topics for PMI CAPM.',
        ),
        OnboardingFeature(
          icon: Icons.star_border_outlined,
          title: 'Your Engagement',
          description:
              'You can take quizzes, get instant feedback, and see detailed reports after each one.',
        ),
        OnboardingFeature(
          icon: Icons.notifications_none_outlined,
          title: 'Motivation and Reminders',
          description:
              'We\'ll motivate you to keep going and remind you to study at your best times.',
        ),
        OnboardingFeature(
          icon: Icons.show_chart_rounded,
          title: 'Real-Time Progress',
          description:
              'Watch your progress, improve and focus on the areas that need the most attention.',
        ),
        OnboardingFeature(
          icon: Icons.workspace_premium_outlined,
          title: 'Join the 96%',
          description:
              'Be part of the majority who have successfully passed their exam using our app.',
        ),
      ],
    ),
    // Page 2: Proven Success (replacing Screen 3)
    OnboardingPageModel(
      title: 'Proven Success',
      features: [
        OnboardingFeature(
          icon: Icons.check_circle_outline,
          title: '98% Pass Rate',
          description:
              'Our users consistently outperform the national average with our tailored approach.',
        ),
        OnboardingFeature(
          icon: Icons.people_outline,
          title: 'Community Support',
          description:
              'Join thousands of other students in our active learning community.',
        ),
        OnboardingFeature(
          icon: Icons.school_outlined,
          title: 'Expert Verified',
          description:
              'All questions and study materials are vetted by industry certified experts.',
        ),
      ],
    ),
    // Page 3: Pass Guarantee (replacing Screen 4)
    OnboardingPageModel(
      title: 'Pass Guarantee',
      features: [
        OnboardingFeature(
          icon: Icons.security_outlined,
          title: '100% Money Back',
          description:
              'If you don\'t pass your exam, we will refund your subscription fully.',
        ),
        OnboardingFeature(
          icon: Icons.update,
          title: 'Lifetime Access',
          description:
              'Keep your access until you pass. We are with you all the way.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingL),
          child: Column(
            children: [
              // Header with Back Button
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_currentPage > 0) {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppColors.textPrimary,
                      size: AppDimensions.iconSizeL,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Page View
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingPageViewItem(page: _pages[index]);
                  },
                ),
              ),

              const SizedBox(height: AppDimensions.paddingM),

              // Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_pages.length, (index) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: 8,
                    width: _currentPage == index ? 32 : 8, // Animating width
                    decoration: BoxDecoration(
                      color: _currentPage == index
                          ? AppColors.primary
                          : AppColors.inactiveElement,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Button
              BouncingWrapper(
                child: SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _pages.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        Navigator.push(
                          context,
                          CupertinoPageRoute(
                              builder: (_) =>
                                  const AssessmentIntroScreen()), // Will implement next
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusL),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Next',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingPageViewItem extends StatelessWidget {
  final OnboardingPageModel page;

  const _OnboardingPageViewItem({super.key, required this.page});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title
        Center(
          child: Text(
            page.title,
            textAlign: TextAlign.center,
            style: AppTextStyles.heading1,
          ),
        ),
        const SizedBox(height: AppDimensions.paddingXL),

        // Features List
        Expanded(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: page.features.map((feature) {
                return Padding(
                  padding:
                      const EdgeInsets.only(bottom: AppDimensions.paddingL),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0),
                        child: Icon(
                          feature.icon,
                          color: AppColors.primary,
                          size: AppDimensions.iconSizeL,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.paddingM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              feature.title,
                              style:
                                  AppTextStyles.heading3.copyWith(fontSize: 16),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              feature.description,
                              style: AppTextStyles.bodyMediumSecondary
                                  .copyWith(height: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
