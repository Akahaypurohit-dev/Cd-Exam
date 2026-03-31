import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screen15_study_plan.dart';
import '../providers/settings_provider.dart';
import '../providers/exam_provider.dart';
import '../services/api/api_service.dart';
import '../models/models.dart';

class Screen14GeneratingPlan extends ConsumerStatefulWidget {
  const Screen14GeneratingPlan({super.key});

  @override
  ConsumerState<Screen14GeneratingPlan> createState() =>
      _Screen14GeneratingPlanState();
}

class _Screen14GeneratingPlanState extends ConsumerState<Screen14GeneratingPlan>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _widthAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration:
          const Duration(milliseconds: 1500), // Faster pulse for breathing
    )..repeat(reverse: true); // Breathing effect: Expand <-> Contract

    _widthAnimation = Tween<double>(begin: 0, end: 156).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    // Calculate plan and send data to backend, then navigate
    _generatePlanAndNavigate();
  }

  Future<void> _generatePlanAndNavigate() async {
    final sw = Stopwatch()..start();
    try {
      final settings = ref.read(settingsProvider);

      // Get all subjects to map focus areas to IDs
      List<String> focusAreaIds = [];
      if (settings.focusCategories.isNotEmpty) {
        try {
          final subjects = await ref.read(userSubjectsProvider.future);
          for (final categoryStr in settings.focusCategories) {
            final matchedSubject = subjects.firstWhere(
              (s) => s.name.toLowerCase() == categoryStr.toLowerCase(),
              orElse: () => Subject(
                  id: categoryStr, name: categoryStr, slug: '', weightage: 0),
            );
            // Backend expects slugs (e.g. 'project-mgmt-fundamentals'), not MongoDB IDs
            final slug = matchedSubject.slug.isNotEmpty
                ? matchedSubject.slug
                : categoryStr.toLowerCase().replaceAll(' ', '-');
            focusAreaIds.add(slug);
          }
        } catch (e) {
          debugPrint('⚠️ Could not fetch subjects to map slugs: $e');
          // Fallback: convert the category string to a slug ourselves
          focusAreaIds = settings.focusCategories
              .map((s) => s.toLowerCase().replaceAll(' ', '-'))
              .toList();
        }
      }

      // Create preferences map expected by the UserInfo model and backend
      final profile = UserExamProfile(
        userExamId: '', // Backend will identify user from token
        focusAreas: focusAreaIds,
        examDate: settings.examDate.isNotEmpty
            ? DateTime.tryParse(settings.examDate)
            : DateTime.now().add(const Duration(days: 90)),
        preferredStudyTime: settings.practiceSchedule.isNotEmpty
            ? settings.practiceSchedule
            : "Morning",
        onboardingCompleted: true,
        proficiencyLevel: settings.selfAssessmentLevel.isNotEmpty
            ? settings.selfAssessmentLevel
            : "Beginner",
        targetScoreGoal: settings.onboardingScoreGoal.isNotEmpty
            ? settings.onboardingScoreGoal
            : "Passing",
        dailyQuestionGoal: settings.onboardingDailyGoal.isNotEmpty
            ? (int.tryParse(settings.onboardingDailyGoal.split(' ')[0]) ?? 20)
            : 20,
      );

      await ApiService.updateUserProfile(profile);

      debugPrint("✅ Onboarding profile saved to backend.");
    } catch (e) {
      debugPrint("❌ Failed to save onboarding profile: $e");
    }

    // Ensure we fake at least some loading time so the user sees the breathing animation
    sw.stop();
    final elapsed = sw.elapsedMilliseconds;
    if (elapsed < 3000) {
      await Future.delayed(Duration(milliseconds: 3000 - elapsed));
    }

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        CupertinoPageRoute(
          builder: (context) => const Screen15StudyPlan(),
        ),
        (route) => false,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Generating Your Study Plan',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF002147),
              ),
            ),
            const SizedBox(height: 24),
            // Custom Loading Line
            Container(
              width: 156,
              height: 6,
              decoration: BoxDecoration(
                color: const Color(
                    0xFFF2F4F7), // Subtle background track matches typical app design
                borderRadius: BorderRadius.circular(3),
              ),
              child: Stack(
                alignment: Alignment
                    .center, // Center alignment ensures expansion from middle
                children: [
                  AnimatedBuilder(
                    animation: _widthAnimation,
                    builder: (context, child) {
                      return Container(
                        width: _widthAnimation.value,
                        height: 6,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2F80ED), // Primary Blue
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
