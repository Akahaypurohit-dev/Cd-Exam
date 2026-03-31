import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'screen3_proven_success.dart';
import 'screen4_pass_guarantee.dart';
import 'screen5_unlock_features.dart';

class Screen2HowWeHelp extends StatefulWidget {
  const Screen2HowWeHelp({super.key});

  @override
  State<Screen2HowWeHelp> createState() => _Screen2HowWeHelpState();
}

class _Screen2HowWeHelpState extends State<Screen2HowWeHelp> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.animateToPage(
        _currentPage + 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      Navigator.push(
        context,
        CupertinoPageRoute(builder: (_) => const Screen5UnlockFeatures()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: const Color(
            0xFFF3F3EE), // Unifies PageView backgrounds to match S12/p1
        body: Stack(
          children: [
            // Background Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.3],
                  colors: [
                    AppColors.primaryLight, // Very light blue at top
                    Color(0xFFF3F3EE),
                  ],
                ),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  // Header Back Button REMOVED
                  const SizedBox(
                      height:
                          44), // Placeholder for spacing if needed, or just 8

                  // PageView Content
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      physics: const BouncingScrollPhysics(),
                      onPageChanged: (index) {
                        setState(() {
                          _currentPage = index;
                        });
                      },
                      children: [
                        _buildHowWeHelpContent(),
                        const Screen3Content(),
                        const Screen4Content(),
                      ],
                    ),
                  ),

                  // Controls (Pagination & Button)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 16.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Pagination Dots
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(3, (index) {
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: _currentPage == index ? 32 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: _currentPage == index
                                    ? AppColors.primary
                                    : Colors.grey.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(4),
                                shape: BoxShape.rectangle,
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 24),

                        // Next Button
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _nextPage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary, // #246bfd
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Text(
                              'Next',
                              style: AppTextStyles.button.copyWith(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHowWeHelpContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 16),
          // Title
          Text(
            'How we will help you\npass the exam?',
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 32),
          // Features List
          Expanded(
            child: ListView(
              physics: const BouncingScrollPhysics(),
              children: [
                _buildFeatureItem(
                  iconData: Icons.calendar_month_outlined,
                  title: 'Personalized Study Plan',
                  description:
                      "We'll ask you a few questions to create a study plan that fits your knowledge and schedule.",
                ),
                _buildFeatureItem(
                  iconData: Icons.format_list_bulleted_rounded,
                  title: 'Access to 1299+ Questions',
                  description:
                      "You'll get access to a 1299+ questions across 4 key topics for PMI CAPM.",
                ),
                _buildFeatureItem(
                  iconData: Icons.auto_awesome_outlined,
                  title: 'Your Engagement',
                  description:
                      "You can take quizzes, get instant feedback, and see detailed reports after each one.",
                ),
                _buildFeatureItem(
                  iconData: Icons.notifications_none_outlined,
                  title: 'Motivation and Reminders',
                  description:
                      "We'll motivate you to keep going and remind you to study at your best times.",
                ),
                _buildFeatureItem(
                  iconData: Icons.show_chart_rounded,
                  title: 'Real-Time Progress',
                  description:
                      "Watch your progress, improve and focus on the areas that need the most attention.",
                ),
                _buildFeatureItem(
                  iconData: Icons
                      .workspace_premium_outlined, // "Join the 96%" - Badge/Medal
                  title: 'Join the 96%',
                  description:
                      "Be part of the majority who have successfully passed their exam using our app.",
                  isLast: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData iconData,
    required String title,
    required String description,
    bool isLast = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon Container
          Container(
            padding: const EdgeInsets.all(0),
            alignment: Alignment.topLeft,
            child: Icon(
              iconData,
              size: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          // Text Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDark,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary, // or Colors.grey[600]
                    height: 1.4,
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
