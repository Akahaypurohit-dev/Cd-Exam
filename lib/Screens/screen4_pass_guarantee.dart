import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class Screen4Content extends StatelessWidget {
  const Screen4Content({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        children: [
          // Image: S3.png
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Image.asset(
                  'assets/images/S14.png',
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Title
          Text(
            'Pass Guarantee',
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(
              fontSize: 24,
              color: AppColors.primaryDark,
            ),
          ),

          const SizedBox(height: 16),

          // Subtitle
          Text(
            "We believe in your potential to pass the PMI CAPM exam with our assistance. If you don't succeed, we offer a money-back guarantee and will extend your subscription for free until you do.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
