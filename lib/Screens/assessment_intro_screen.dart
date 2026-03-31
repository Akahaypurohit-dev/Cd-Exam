import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/config/app_text_styles.dart';
import 'package:cd_exam/config/app_constants.dart';
import 'package:cd_exam/Screens/screen7_exam_date.dart'; // We will navigate to 7 eventually
import '../widgets/bouncing_wrapper.dart';

class AssessmentIntroScreen extends StatefulWidget {
  const AssessmentIntroScreen({super.key});

  @override
  State<AssessmentIntroScreen> createState() => _AssessmentIntroScreenState();
}

class _AssessmentIntroScreenState extends State<AssessmentIntroScreen>
    with TickerProviderStateMixin {
  late PageController _pageController;
  int _currentPage = 0;

  // Progress Animation
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();

    // Animate progress bar across steps
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _progressAnimation =
        Tween<double>(begin: 0.1, end: 0.33).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOut,
    ));

    _progressController.forward(); // Start at first step width
  }

  @override
  void dispose() {
    _pageController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
      // Animate progress bar to next segment
      double nextEnd = (_currentPage + 2) / 3.0; // 0.33 -> 0.66 -> 1.0
      _progressController.duration = const Duration(milliseconds: 500);
      _progressController.animateTo(nextEnd);

      setState(() {
        _currentPage++;
      });
    } else {
      // Navigate to Exam Date Screen (Screen 7 was requested to stay, but integrated)
      // Actually per plan, Screen 7 is next after this flow
      Navigator.push(
        context,
        CupertinoPageRoute(builder: (_) => const Screen7ExamDate()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppDimensions.paddingL),
          child: Column(
            children: [
              const SizedBox(height: AppDimensions.paddingM),
              // Top Bar with Back Button & Progress
              Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_currentPage > 0) {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                        double prevEnd = (_currentPage) / 3.0;
                        _progressController.animateTo(prevEnd);
                        setState(() {
                          _currentPage--;
                        });
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: const Icon(Icons.arrow_back,
                        color: AppColors.textPrimary,
                        size: AppDimensions.iconSizeL),
                  ),
                  const SizedBox(width: AppDimensions.paddingM),
                  // Progress Bar
                  Expanded(
                    child: AnimatedBuilder(
                      animation: _progressController,
                      builder: (context, child) {
                        return Stack(
                          children: [
                            // Track
                            Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            // Fill
                            LayoutBuilder(builder: (ctx, constraints) {
                              return Container(
                                height: 6,
                                width: constraints.maxWidth *
                                    _progressController.value,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              );
                            })
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppDimensions.paddingXL),

              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics:
                      const NeverScrollableScrollPhysics(), // Disable swipe to force button use for flow control
                  children: [
                    _buildStep1Welcome(),
                    _buildStep2SelfAssessment(),
                    _buildStep3AssessmentIntro(),
                  ],
                ),
              ),

              const SizedBox(height: AppDimensions.paddingL),

              // Next Button
              BouncingWrapper(
                child: SizedBox(
                  width: double.infinity,
                  height: AppDimensions.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusL),
                      ),
                    ),
                    child: Text(
                      _currentPage == 0 ? "Let's Start" : 'Next',
                      style: AppTextStyles.button,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1Welcome() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        Text('E.',
            style: AppTextStyles.heading1.copyWith(fontSize: 80, height: 1)),
        const SizedBox(height: AppDimensions.paddingL),
        Text('Welcome to Edushift', style: AppTextStyles.heading2),
        const SizedBox(height: AppDimensions.paddingM),
        Text(
          'Before beginning, let\'s get to know you so we can create your personalized study plan.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLargeSecondary.copyWith(height: 1.5),
        ),
        const Spacer(flex: 2),
      ],
    );
  }

  Widget _buildStep2SelfAssessment() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        // Illustration placeholder or icon could go here
        const Icon(Icons.psychology_outlined,
            size: 80, color: AppColors.primary),
        const SizedBox(height: AppDimensions.paddingL),
        Text('Self Assessment', style: AppTextStyles.heading2),
        const SizedBox(height: AppDimensions.paddingM),
        Text(
          'We will ask you 5 quick questions to understand your current level.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLargeSecondary.copyWith(height: 1.5),
        ),
        const Spacer(flex: 2),
      ],
    );
  }

  Widget _buildStep3AssessmentIntro() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        const Icon(Icons.timer_outlined, size: 80, color: AppColors.primary),
        const SizedBox(height: AppDimensions.paddingL),
        Text('Quick Check', style: AppTextStyles.heading2),
        const SizedBox(height: AppDimensions.paddingM),
        Text(
          'Let\'s see where you stand. Don\'t worry, this isn\'t the real exam yet!',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodyLargeSecondary.copyWith(height: 1.5),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}
