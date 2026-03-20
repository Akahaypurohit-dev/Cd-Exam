import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class Screen13QuizIntro extends StatelessWidget {
  const Screen13QuizIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // Title
                  Text(
                    'Quick Assessment Quiz',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.h1.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Subtitle
                  Text(
                    'We\'ll start a 5-question assessment quiz to\nevaluate your knowledge.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                  const SizedBox(height: 50),

                  // Illustration
                  SizedBox(
                    height: 380,
                    child: Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        // Main Document Card
                        Container(
                          width: 340,
                          height: 380,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: List.generate(
                              4,
                              (index) => _buildSkeletonItem(),
                            ),
                          ),
                        ),

                        // Question Mark - Large and Bold
                        Positioned(
                          top: 20,
                          right: 20,
                          child: Transform.rotate(
                            angle: 0.15,
                            child: Text(
                              '?',
                              style: AppTextStyles.h1.copyWith(
                                fontSize: 140,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primary.withOpacity(0.4),
                                height: 1.0,
                              ),
                            ),
                          ),
                        ),

                        // Great Job Tag
                        Positioned(
                          top: 120,
                          left: 0,
                          child: _buildTag(
                            icon: Icons.check_circle,
                            text: 'Great Job!',
                            iconColor: AppColors.accentGreen,
                            textColor: AppColors.accentGreen,
                          ),
                        ),

                        // Not Quite Tag
                        Positioned(
                          bottom: 60,
                          right: 0,
                          child: _buildTag(
                            icon: Icons.cancel,
                            text: 'Not Quite!',
                            iconColor: AppColors.accentRed,
                            textColor: AppColors.accentRed,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 60),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonItem() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 8,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                height: 8,
                width: 140,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTag({
    required IconData icon,
    required String text,
    required Color iconColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 18),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
