import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';
import '../providers/exam_provider.dart';
import '../models/models.dart';

class Screen12FocusAreas extends ConsumerStatefulWidget {
  const Screen12FocusAreas({super.key});

  @override
  ConsumerState<Screen12FocusAreas> createState() => _Screen12FocusAreasState();
}

class _Screen12FocusAreasState extends ConsumerState<Screen12FocusAreas> {
  void _toggleAll(bool value, List<String> currentList, List<Subject> subjects) {
    if (value) {
      // Select All: store all IDs
      ref
          .read(settingsProvider.notifier)
          .updateFocusCategories(subjects.map((s) => s.id).toList());
    } else {
      // Deselect All
      ref.read(settingsProvider.notifier).updateFocusCategories([]);
    }
  }

  void _toggleItem(String topicId, List<String> currentList) {
    final newList = List<String>.from(currentList);
    if (newList.contains(topicId)) {
      newList.remove(topicId);
    } else {
      newList.add(topicId);
    }
    ref.read(settingsProvider.notifier).updateFocusCategories(newList);
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);
    final selectedCategories = settings.focusCategories;

    final subjectsAsync = ref.watch(userSubjectsProvider);

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          children: [
            const SizedBox(height: 24),
            // Title
            Text(
              'Focus Areas',
              textAlign: TextAlign.center,
              style: AppTextStyles.h1.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            // Subtitle
            Text(
              'Which topics do you want to concentrate on the most?',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),

            subjectsAsync.when(
              data: (subjects) {
                if (subjects.isEmpty) {
                  return const Text('No topics available.');
                }
                final selectedCount = selectedCategories.length;
                final isAllSelected = selectedCount == subjects.length &&
                    subjects.every((s) => selectedCategories.contains(s.id));

                return Column(
                  children: [
                    // Select All Header
                    Row(
                      children: [
                        // Custom Checkbox
                        GestureDetector(
                          onTap: () => _toggleAll(!isAllSelected, selectedCategories, subjects),
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: isAllSelected
                                  ? AppColors.primaryLight
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: isAllSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: 1.5,
                              ),
                            ),
                            child: isAllSelected
                                ? const Icon(Icons.check,
                                    size: 16, color: AppColors.primary)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Select All Categories',
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Selected Counter
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '$selectedCount of ${subjects.length} selected',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // List of Options
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: subjects.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        final subject = subjects[index];
                        final isSelected = selectedCategories.contains(subject.id);
                        return GestureDetector(
                          onTap: () => _toggleItem(subject.id, selectedCategories),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary.withOpacity(0.3)
                                    : AppColors.border,
                                width: 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: AppColors.primary
                                            .withOpacity(0.05),
                                        offset: const Offset(0, 4),
                                        blurRadius: 12,
                                      )
                                    ]
                                  : [],
                            ),
                            child: Text(
                              subject.name,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 15, // Slightly adjusted for readability
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary,
                                height: 1.4,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (e, stack) => Center(
                child: Text('Error loading subjects: $e'),
              ),
            ),
            const SizedBox(height: 40), // Bottom spacing
          ],
        ),
      ),
    );
  }
}
