import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class Screen7SelfAssessment extends ConsumerStatefulWidget {
  const Screen7SelfAssessment({super.key});

  @override
  ConsumerState<Screen7SelfAssessment> createState() =>
      _Screen7SelfAssessmentState();
}

class _Screen7SelfAssessmentState extends ConsumerState<Screen7SelfAssessment> {
  final List<String> _levels = [
    'Beginner',
    'Intermediate',
    'Advanced',
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final selectedLevel = settings.selfAssessmentLevel;

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Title
          Text(
            'Self-Assessment',
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          // Subtitle
          Text(
            'How confident are you with PMI CAPM?',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          // Options
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: _levels.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final level = _levels[index];
              final isSelected = selectedLevel == level;
              return GestureDetector(
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .setSelfAssessmentLevel(level);
                },
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primaryLight : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: 1, // Reference shows thin border
                    ),
                  ),
                  child: Text(
                    level,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500, // Semi-bold feel
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 40), // Bottom cushion
        ],
      ),
    );
  }
}
