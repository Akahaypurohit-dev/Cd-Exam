import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class Screen9PracticeSchedule extends ConsumerStatefulWidget {
  const Screen9PracticeSchedule({super.key});

  @override
  ConsumerState<Screen9PracticeSchedule> createState() =>
      _Screen9PracticeScheduleState();
}

class _Screen9PracticeScheduleState
    extends ConsumerState<Screen9PracticeSchedule> {
  final List<String> _schedules = [
    'Morning',
    'Afternoon',
    'Evening',
  ];

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final selectedSchedule = settings.practiceSchedule;

    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Title
          Text(
            'Practice Schedule',
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          // Subtitle
          Text(
            'Select your preferred study times.',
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
            itemCount: _schedules.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final schedule = _schedules[index];
              final isSelected = selectedSchedule == schedule;
              return GestureDetector(
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .setPracticeSchedule(schedule);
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
                    schedule,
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
