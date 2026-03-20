import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class Screen3Content extends StatelessWidget {
  const Screen3Content({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Illustration Placeholder
                    SizedBox(
                      height: MediaQuery.of(context).size.height * 0.35,
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          // Placeholder representation of the illustration
                          // Books stack (bottom)
                          Positioned(
                            bottom: 20,
                            child: Container(
                              width: 200,
                              height: 120,
                              decoration: BoxDecoration(
                                color: AppColors.primaryLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                  child: Icon(Icons.menu_book,
                                      size: 60, color: AppColors.primary)),
                            ),
                          ),
                          // Person with trophy (top)
                          Positioned(
                            top: 20,
                            child: Column(
                              children: [
                                const Icon(Icons.emoji_events,
                                    size: 60,
                                    color: AppColors.accentYellow), // Trophy
                                const SizedBox(height: 8),
                                Container(
                                  width: 60,
                                  height: 100,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryDark,
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                  child: const Icon(Icons.person,
                                      color: Colors.white, size: 40),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Title
                    Text(
                      'Proven Success',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 24,
                        color: AppColors.primaryDark,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Subtitle
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        '96% of our users have successfully passed their exams by following our study plan.',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
