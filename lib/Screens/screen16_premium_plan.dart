import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cd_exam/Screens/screen18_dashboard.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'screen_daily_streak_flashcards.dart';
import '../models/models.dart';
import '../services/api/api_service.dart';
import '../services/storage_service.dart';

class Screen16PremiumPlan extends StatefulWidget {
  const Screen16PremiumPlan({super.key});

  @override
  State<Screen16PremiumPlan> createState() => _Screen16PremiumPlanState();
}

class _Screen16PremiumPlanState extends State<Screen16PremiumPlan> {
  int _currentTestimonialIndex = 0;
  final PageController _pageController = PageController(viewportFraction: 0.9);

  final List<Map<String, dynamic>> _testimonials = [
    {
      'name': 'Matthew A.',
      'rating': 5,
      'quote':
          '"This app made studying for the PMI CAPM so much easier! Highly recommend!"',
      'image': 'assets/images/certificate_1.png',
    },
    {
      'name': 'Chloe D.',
      'rating': 5,
      'quote':
          '"Passed my Certified Associate in Project Management on the first try thanks to this app!"',
      'image': 'assets/images/certificate_2.png',
    },
    {
      'name': 'Safea H.',
      'rating': 5,
      'quote':
          '"The practice questions were spot-on for the actual PMI CAPM exam."',
      'image': 'assets/images/certificate_3.png',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header with Close and Restore
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () async {
                      await StorageService.setOnboardingComplete();
                      try {
                        final existing = await ApiService.getUserProfile();
                        await ApiService.updateUserProfile(UserExamProfile(
                          userExamId: existing?.userExamId ?? '',
                          onboardingCompleted: true,
                          proficiencyLevel: existing?.proficiencyLevel,
                          targetScoreGoal: existing?.targetScoreGoal,
                          preferredStudyTime: existing?.preferredStudyTime,
                          focusAreas: existing?.focusAreas,
                          examDate: existing?.examDate,
                          dailyQuestionGoal: existing?.dailyQuestionGoal ?? 20,
                        ));
                      } catch (e) {
                        debugPrint(
                            '⚠️ Premium screen: could not sync onboarding to server: $e');
                      }
                      if (!mounted) return;
                      if (StorageService.shouldShowDailyFlashcards()) {
                        Navigator.pushReplacement(
                          context,
                          CupertinoPageRoute(
                              builder: (context) =>
                                  const DailyStreakFlashcardsScreen()),
                        );
                      } else {
                        Navigator.pushReplacement(
                          context,
                          CupertinoPageRoute(
                              builder: (context) => const Screen18Dashboard()),
                        );
                      }
                    },
                    child: const Icon(Icons.close,
                        size: 28, color: AppColors.primaryDark),
                  ),
                  TextButton(
                    onPressed: () {
                      // TODO: Implement Restore functionality
                    },
                    child: Text(
                      'Restore',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 40),
                child: Column(
                  children: [
                    // Main Title
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          Text(
                            'Unlock all features and get ahead! Your study success story starts here!',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.h2.copyWith(
                                color: AppColors.primaryDark, height: 1.3),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Access all premium study tools and accelerate your learning journey today!',
                            textAlign: TextAlign.center,
                            style:
                                AppTextStyles.bodyMedium.copyWith(height: 1.5),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Benefits List
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: [
                          _buildBenefitItem('1,299+ Exam Style Questions'),
                          _buildBenefitItem('Exam Simulator'),
                          _buildBenefitItem('Review Quiz Answers'),
                          _buildBenefitItem(
                              'Improve faster based on subject practice performance analysis'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Testimonials
                    SizedBox(
                      height: 380, // Adjustable based on content
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _testimonials.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentTestimonialIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return _buildTestimonialCard(_testimonials[index]);
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Dot Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_testimonials.length, (index) {
                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: _currentTestimonialIndex == index ? 24 : 8,
                          decoration: BoxDecoration(
                            color: _currentTestimonialIndex == index
                                ? AppColors.primary
                                : const Color(0xFFD1D5DB),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 40),

                    // Features Header
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Features',
                              style: AppTextStyles.h3,
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                'Free',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                'Premium',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryDark,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Pricing Cards
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        crossAxisAlignment:
                            CrossAxisAlignment.end, // Align bottom
                        children: [
                          Expanded(
                            child: _buildPricingCard(
                              duration: '1 Week',
                              price: '₹ 1,199',
                              perDay: '₹171.29/day',
                              isHighlighted: false,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildPricingCard(
                              duration: '1 Month',
                              price: '₹ 2,499',
                              perDay: '₹83.30/day',
                              isHighlighted: false,
                              badgeText: 'Better Deal',
                              badgeColor: const Color(0xFFE0E7FF),
                              badgeTextColor: const Color(0xFF3730A3),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _buildPricingCard(
                              duration: '6 Months',
                              price: '₹ 5,900',
                              perDay: '₹32.24/day',
                              isHighlighted: false,
                              badgeText: 'Best deal',
                              badgeColor: const Color(0xFFE0E7FF),
                              badgeTextColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Footer Text
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.verified_user_outlined,
                            size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          'Guaranteed with iTunes. Cancel anytime',
                          style: AppTextStyles.bodySmall.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Terms of Service',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        Text(
                          ' and ',
                          style: AppTextStyles.bodySmall,
                        ),
                        Text(
                          'Privacy Policy',
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 12,
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium.copyWith(
                color: const Color(0xFF1F2937),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 8), // Provide spacing between cards
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data['name'],
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
              Row(
                children: List.generate(
                    5,
                    (index) => const Icon(
                          Icons.star,
                          size: 18,
                          color: AppColors.accentYellow,
                        )),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            data['quote'],
            style: AppTextStyles.bodyMedium.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1F2937),
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          // Mocking the report image structure
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.backgroundLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Placeholder for the certificate image content
                  Container(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              color: Colors.grey[400],
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                    width: 80,
                                    height: 8,
                                    color: Colors.grey[400]),
                                const SizedBox(height: 4),
                                Container(
                                    width: 50,
                                    height: 6,
                                    color: Colors.grey[300]),
                              ],
                            )
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                            width: double.infinity,
                            height: 1,
                            color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text('Certification Exam Report',
                            style: GoogleFonts.poppins(
                                fontWeight: FontWeight.bold, fontSize: 14)),
                        const SizedBox(height: 8),
                        Container(
                            width: double.infinity,
                            height: 8,
                            color: Colors.grey[300]),
                        const SizedBox(height: 4),
                        Container(
                            width: 150, height: 8, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Row(children: [
                          Text('Score Performance: ',
                              style: GoogleFonts.poppins(fontSize: 12)),
                          Text('Pass',
                              style: GoogleFonts.poppins(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ]),
                        const SizedBox(height: 8),
                        // Mock progress bar
                        Container(
                          height: 8,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                  flex: 1,
                                  child: Container(
                                      color: const Color(0xFFFFE4E6))),
                              Expanded(
                                  flex: 1,
                                  child: Container(
                                      color: const Color(0xFFFEF3C7))),
                              Expanded(
                                  flex: 2,
                                  child: Container(
                                      color: const Color(0xFFD1FAE5))),
                            ],
                          ),
                        )
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPricingCard({
    required String duration,
    required String price,
    required String perDay,
    required bool isHighlighted,
    String? badgeText,
    Color? badgeColor,
    Color? badgeTextColor,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 12), // Space for badge
          padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.border,
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                duration,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFF4B5563),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                price,
                style: AppTextStyles.h3.copyWith(color: AppColors.primaryDark),
              ),
              const SizedBox(height: 8),
              Container(width: 30, height: 1, color: AppColors.border),
              const SizedBox(height: 8),
              Text(
                perDay,
                style: AppTextStyles.bodySmall
                    .copyWith(color: AppColors.textTertiary),
              ),
            ],
          ),
        ),
        if (badgeText != null)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  badgeText,
                  style: AppTextStyles.label.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
