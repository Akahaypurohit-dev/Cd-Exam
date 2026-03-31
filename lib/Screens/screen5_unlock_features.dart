import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';
import 'screen6_assessment_welcome.dart';

class Screen5UnlockFeatures extends StatefulWidget {
  const Screen5UnlockFeatures({super.key});

  @override
  State<Screen5UnlockFeatures> createState() => _Screen5UnlockFeaturesState();
}

class _Screen5UnlockFeaturesState extends State<Screen5UnlockFeatures> {
  final PageController _testimonialController = PageController();
  int _currentTestimonial = 0;

  final List<Map<String, dynamic>> _testimonials = [
    {
      'name': 'Matthew A.',
      'rating': 5,
      'text':
          '"This app made studying for the PMI CAPM so much easier! Highly recommend!"',
      'image':
          null, // Placeholder if no image provided in assets, referencing screen
    },
    {
      'name': 'Chloe D.',
      'rating': 5,
      'text':
          '"Passed my Certified Associate in Project Management on the first try thanks to this app!"',
      'image': null,
    },
    {
      'name': 'Safea H.',
      'rating': 5,
      'text':
          '"The practice questions were spot-on for the actual PMI CAPM exam."',
      'image': null,
    },
  ];

  @override
  void dispose() {
    _testimonialController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pushReplacement(
                          context,
                          CupertinoPageRoute(
                              builder: (_) => const Screen6AssessmentWelcome()),
                        ),
                        child: const Icon(Icons.close,
                            size: 28, color: AppColors.primaryDark),
                      ),
                      Text(
                        'Restore',
                        style: AppTextStyles.bodyLarge.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary, // Bright Blue
                        ),
                      ),
                    ],
                  ),
                ),

                // Hero Title
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      Text(
                        'Unlock all features and get ahead! Your study success story starts here!',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.primaryDark,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Access all premium study tools and accelerate your learning journey today!',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Benefits List
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      _buildBenefitItem('1,299+ Exam Style Questions'),
                      _buildBenefitItem('Exam Simulator'),
                      _buildBenefitItem('Review Quiz Answers'),
                      _buildBenefitItem(
                          'Improve faster based on subject practice\nperformance analysis'),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                // Testimonials Carousel
                SizedBox(
                  height: 320, // Height for card + content
                  child: PageView.builder(
                    controller: _testimonialController,
                    onPageChanged: (index) {
                      setState(() {
                        _currentTestimonial = index;
                      });
                    },
                    itemCount: _testimonials.length,
                    itemBuilder: (context, index) {
                      final testimonial = _testimonials[index];
                      return _buildTestimonialCard(testimonial);
                    },
                  ),
                ),

                // Testimonial Dots
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_testimonials.length, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentTestimonial == index ? 24 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _currentTestimonial == index
                            ? AppColors.primary
                            : AppColors.border,
                        borderRadius: BorderRadius.circular(3),
                        shape: BoxShape.rectangle,
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 40),

                // Comparison Table
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(16), // Rounded container
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                        border: Border.all(color: AppColors.border)),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Table Header
                        Row(
                          children: [
                            Expanded(
                                flex: 2,
                                child: Text('Features',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold))),
                            Expanded(
                                flex: 1,
                                child: Text('Free',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold))),
                            Expanded(
                                flex: 1,
                                child: Text('Premium',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.bodyMedium.copyWith(
                                        fontWeight: FontWeight.bold))),
                          ],
                        ),
                        const Divider(height: 24, color: AppColors.divider),
                        _buildTableRow('1299+ Questions', '150', check: true),
                        _buildTableRow('Daily Question Limit', '20',
                            check: true),
                        _buildTableRow('Tailored Study Plan', null,
                            checkFree: true, check: true),
                        _buildTableRow('Progressive Difficulty', null,
                            checkFree: true, check: true),
                        _buildTableRow('Category Analytics', null,
                            checkFree: true, check: true),
                        _buildTableRow('Study Achievements', null,
                            checkFree: true, check: true),
                        _buildTableRow('Exam Simulator', null,
                            checkFree: false, check: true),
                        _buildTableRow('Review Answers', null,
                            checkFree: false, check: true),
                        _buildTableRow('Bookmark Questions', null,
                            checkFree: false, check: true),
                        _buildTableRow('Missed Questions Quiz', null,
                            checkFree: false, check: true),
                        _buildTableRow('20 Random Questions Quiz', null,
                            checkFree: false, check: true),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                // Pricing Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildPricingCard(
                          '1 Week', '₹ 1,199', '₹171.29/day', false, null),
                      _buildPricingCard('1 Month', '₹ 2,499', '₹83.30/day',
                          false, 'Better Deal'),
                      _buildPricingCard('6 Months', '₹ 5,900', '₹32.24/day',
                          true, 'Best deal'),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Footer
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shield_outlined,
                          size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text('Guaranteed with iTunes. Cancel anytime',
                          style: AppTextStyles.bodySmall
                              .copyWith(color: Colors.black)),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Terms of Service',
                          style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline)),
                      const SizedBox(width: 4),
                      Text('and', style: AppTextStyles.bodySmall),
                      const SizedBox(width: 4),
                      Text('Privacy Policy',
                          style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primary,
                              decoration: TextDecoration.underline)),
                    ],
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check, color: AppColors.primary, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.primaryDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(data['name'],
                  style: AppTextStyles.bodyLarge
                      .copyWith(fontWeight: FontWeight.bold)),
              Row(
                children: List.generate(
                    5,
                    (index) =>
                        const Icon(Icons.star, color: Colors.amber, size: 20)),
              )
            ],
          ),
          const SizedBox(height: 12),
          Text(data['text'],
              style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.bold, color: AppColors.primaryDark)),
          const SizedBox(height: 16),
          // Certificate Mockup
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                  color: Colors.grey[200],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!)),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.verified_user_outlined,
                        size: 40, color: Colors.grey),
                    const SizedBox(height: 8),
                    Text('Certificate Exam Report',
                        style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.grey, fontWeight: FontWeight.bold)),
                    Text('Score Performance: Pass',
                        style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.black, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTableRow(String feature, dynamic freeValue,
      {required bool check, bool checkFree = false}) {
    Widget buildCell(dynamic value, bool isCheck) {
      if (isCheck) {
        return const Icon(Icons.check, color: Colors.green, size: 20);
      }
      if (value is String) {
        return Text(value,
            textAlign: TextAlign.center,
            style:
                AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600));
      }
      // Empty for free column if not specified
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
              flex: 2,
              child: Text(feature,
                  style: AppTextStyles.bodySmall
                      .copyWith(color: AppColors.textSecondary))),
          Expanded(
              flex: 1,
              child: Center(
                  child: buildCell(freeValue, checkFree))), // Free Column
          Expanded(
              flex: 1,
              child: Center(
                  child:
                      buildCell(null, check))), // Premium Column (Always Check)
        ],
      ),
    );
  }

  Widget _buildPricingCard(String duration, String price, String daily,
      bool isSelected, String? badge) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 2 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4))
                      ]
                    : [],
              ),
              child: Column(
                children: [
                  Text(duration,
                      style: AppTextStyles.bodyMedium
                          .copyWith(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text(price,
                      style: AppTextStyles.bodyLarge
                          .copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(daily,
                      style:
                          AppTextStyles.bodySmall.copyWith(color: Colors.grey)),
                ],
              ),
            ),
            if (badge != null)
              Positioned(
                top: -10,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(badge,
                        style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 10,
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
