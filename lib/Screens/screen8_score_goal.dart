import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class Screen8ScoreGoal extends ConsumerStatefulWidget {
  const Screen8ScoreGoal({super.key});

  @override
  ConsumerState<Screen8ScoreGoal> createState() => _Screen8ScoreGoalState();
}

class _Screen8ScoreGoalState extends ConsumerState<Screen8ScoreGoal> {
  final List<String> _goals = [
    'Passing',
    'High Pass',
    'Mastery',
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final selectedGoal = settings.onboardingScoreGoal;

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Title
          Text(
            'Score Goal',
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          // Subtitle
          Text(
            'What score are you aiming for?',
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
            itemCount: _goals.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final goal = _goals[index];
              final isSelected = selectedGoal == goal;
              return GestureDetector(
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .setOnboardingScoreGoal(goal);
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
                      width: 1,
                    ),
                  ),
                  child: Text(
                    goal,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
