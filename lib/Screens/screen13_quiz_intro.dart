import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class Screen13QuizIntro extends StatelessWidget {
  const Screen13QuizIntro({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 48), // Top padding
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
              'We\'ll start a Quick assessment quiz to\nevaluate your knowledge.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textTertiary,
              ),
            ),

            // Illustration
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20.0),
                child: Center(
                  child: Image.asset(
                    'assets/images/G3.png',
                    width: double
                        .infinity, // Ensures max possible width while maintaining aspect ratio via BoxFit.contain
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
