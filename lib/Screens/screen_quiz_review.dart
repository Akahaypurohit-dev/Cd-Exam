import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:cd_exam/config/app_colors.dart';
import '../utils/haptic_helper.dart';
import '../services/api/api_service.dart';
import '../services/storage_service.dart';
import 'screen18_dashboard.dart';
import 'screen14_generating_plan.dart';
import 'dart:async';
import 'package:confetti/confetti.dart';
import '../widgets/bouncing_wrapper.dart';

String formatMarkdownContent(String text) {
  return text
      .replaceAll('<b>', '**')
      .replaceAll('</b>', '**')
      .replaceAll('<strong>', '**')
      .replaceAll('</strong>', '**')
      .replaceAll('<i>', '*')
      .replaceAll('</i>', '*')
      .replaceAll('<em>', '*')
      .replaceAll('</em>', '*')
      .replaceAll('<br>', '\n')
      .replaceAll('<br/>', '\n')
      .replaceAll('\\n', '\n');
}

// Data classes
class QuestionOption {
  final String id;
  final String text;

  QuestionOption({required this.id, required this.text});
}

class QuestionResult {
  final String id;
  final String text;
  final String correctOptionId;
  final String? selectedOptionId;
  final bool isCorrect;
  final bool isSkipped;
  final bool isSaved;
  final String explanation;
  final List<QuestionOption> options;
  final String category;

  QuestionResult({
    required this.id,
    required this.text,
    required this.correctOptionId,
    this.selectedOptionId,
    required this.isCorrect,
    required this.isSkipped,
    required this.isSaved,
    required this.explanation,
    required this.options,
    required this.category,
  });
}

class ScreenQuizReview extends StatefulWidget {
  final int totalTime;
  final int correctAnswers;
  final int incorrectAnswers;
  final int skippedAnswers;
  final List<QuestionResult> questions;

  const ScreenQuizReview({
    super.key,
    required this.totalTime,
    required this.correctAnswers,
    required this.incorrectAnswers,
    required this.skippedAnswers,
    required this.questions,
  });

  @override
  State<ScreenQuizReview> createState() => _ScreenQuizReviewState();
}

class _ScreenQuizReviewState extends State<ScreenQuizReview> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 3));

    // Check score to fire confetti
    final totalQuestions = widget.questions.length;
    final percentage = totalQuestions > 0
        ? ((widget.correctAnswers / totalQuestions) * 100).round()
        : 0;

    if (percentage >= 70) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) _confettiController.play();
      });
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalQuestions = widget.questions.length;
    final percentage = totalQuestions > 0
        ? ((widget.correctAnswers / totalQuestions) * 100).round()
        : 0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.0, 0.45, 1.0],
                colors: [
                  AppColors.primaryLight,
                  Color(0xFFEFEEE9),
                  Colors.white,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),

                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Score Card
                        FadeInDown(
                            duration: const Duration(milliseconds: 600),
                            child: _buildScoreCard(percentage)),
                        const SizedBox(height: 24),

                        // Stats Summary
                        FadeInDown(
                            duration: const Duration(milliseconds: 600),
                            delay: const Duration(milliseconds: 200),
                            child: _buildStatsSummary()),
                        const SizedBox(height: 24),

                        // Questions Review
                        _buildQuestionsReview(),
                      ],
                    ),
                  ),
                ),

                // Footer
                _buildFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              HapticHelper.lightImpact();
              Navigator.of(context).pushAndRemoveUntil(
                CupertinoPageRoute(
                  builder: (context) => const Screen18Dashboard(),
                ),
                (route) => false,
              );
            },
            icon: Icon(Icons.close,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF1F2937)),
          ),
          Expanded(
            child: Text(
              'Quiz Results',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(width: 48), // For symmetry
        ],
      ),
    );
  }

  Widget _buildScoreCard(int percentage) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Your Score',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 16),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: percentage.toDouble()),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Text(
                '${val.toInt()}%',
                style: GoogleFonts.poppins(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: widget.correctAnswers.toDouble()),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              return Text(
                '${val.toInt()}/${widget.questions.length} Correct',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : const Color(0xFF64748B),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSummary() {
    final minutes = (widget.totalTime / 60).floor();
    final seconds = widget.totalTime % 60;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Correct',
                widget.correctAnswers.toString(),
                const Color(0xFF10B981),
                Icons.check_circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Incorrect',
                widget.incorrectAnswers.toString(),
                const Color(0xFFEF4444),
                Icons.cancel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Skipped',
                widget.skippedAnswers.toString(),
                const Color(0xFFF59E0B),
                Icons.skip_next,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Time Taken',
                '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                const Color(0xFF3B82F6),
                Icons.timer,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, Color color, IconData icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Builder(builder: (context) {
            final intValue = int.tryParse(value);
            if (intValue != null) {
              return TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: intValue.toDouble()),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutCubic,
                builder: (context, val, child) {
                  return Text(
                    val.toInt().toString(),
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : const Color(0xFF0F172A),
                    ),
                  );
                },
              );
            }
            return Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF0F172A),
              ),
            );
          }),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : const Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsReview() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Review Questions',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.darkTextPrimary : const Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 16),
        ...widget.questions.asMap().entries.map((entry) {
          final index = entry.key;
          final question = entry.value;
          return FadeInUp(
            duration: const Duration(milliseconds: 500),
            delay: Duration(milliseconds: 300 + (index * 100)),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildQuestionCard(index + 1, question),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildQuestionCard(int questionNumber, QuestionResult question) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: question.isSkipped 
                      ? const Color(0xFFFFFBEB)
                      : question.isCorrect
                          ? const Color(0xFFECFDF5)
                          : const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  question.isSkipped 
                      ? 'Question $questionNumber (Skipped)'
                      : 'Question $questionNumber',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: question.isSkipped
                        ? const Color(0xFFF59E0B)
                        : question.isCorrect
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                  ),
                ),
              ),
              const Spacer(),
              Icon(
                question.isSkipped
                    ? Icons.remove_circle
                    : question.isCorrect ? Icons.check_circle : Icons.cancel,
                color: question.isSkipped
                    ? const Color(0xFFF59E0B)
                    : question.isCorrect
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                size: 24,
              ),
            ],
          ),
          const SizedBox(height: 16),
          MarkdownBody(
            data: formatMarkdownContent(question.text),
            styleSheet: MarkdownStyleSheet(
              p: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF1F2937),
                height: 1.5,
              ),
              strong: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF1F2937),
                height: 1.5,
              ),
              em: GoogleFonts.poppins(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: isDark
                    ? AppColors.darkTextPrimary
                    : const Color(0xFF1F2937),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...question.options.map((option) {
            final isCorrect = option.id == question.correctOptionId;
            final isSelected = option.id == question.selectedOptionId;

            Color backgroundColor;
            Color borderColor;
            IconData? icon;

            if (isCorrect) {
              backgroundColor = const Color(0xFFECFDF5);
              borderColor = const Color(0xFF10B981);
              icon = Icons.check;
            } else if (isSelected && !isCorrect) {
              backgroundColor = const Color(0xFFFEF2F2);
              borderColor = const Color(0xFFEF4444);
              icon = Icons.close;
            } else {
              backgroundColor = Colors.white;
              borderColor = const Color(0xFFE5E7EB);
              icon = null;
            }

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  Text(
                    option.id,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      option.text,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : const Color(0xFF374151),
                      ),
                    ),
                  ),
                  if (icon != null)
                    Icon(
                      icon,
                      color: isCorrect
                          ? const Color(0xFF10B981)
                          : const Color(0xFFEF4444),
                      size: 20,
                    ),
                ],
              ),
            );
          }),
          const SizedBox(height: 12),
          // AI Explain Button
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => _showAIExplanation(context, question.id),
              icon: const Icon(Icons.auto_awesome,
                  size: 16, color: Color(0xFF3B82F6)),
              label: Text(
                'Explain with AI',
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF3B82F6),
                ),
              ),
              style: TextButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          if (question.explanation.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCardBackground
                    : const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline,
                    color: Color(0xFF3B82F6),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: MarkdownBody(
                      data: formatMarkdownContent(question.explanation),
                      styleSheet: MarkdownStyleSheet(
                        p: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : const Color(0xFF4B5563),
                          height: 1.5,
                        ),
                        strong: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.darkTextPrimary
                              : const Color(0xFF1F2937),
                          height: 1.5,
                        ),
                        em: GoogleFonts.poppins(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: isDark
                              ? AppColors.darkTextSecondary
                              : const Color(0xFF4B5563),
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showAIExplanation(BuildContext context, String questionId) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AIExplanationSheet(questionId: questionId),
    );
  }

  Widget _buildFooter() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: BouncingWrapper(
          child: ElevatedButton(
            onPressed: () async {
              HapticHelper.lightImpact();
              final isFirstTime = !StorageService.isOnboardingComplete();
              await StorageService.setOnboardingComplete();
              if (!context.mounted) return;
              if (isFirstTime) {
                // First-time user: follow the same flow as Skip —
                // GeneratingPlan → StudyPlan → PremiumPlan → Flashcard (once/day) → Dashboard
                Navigator.of(context).pushAndRemoveUntil(
                  CupertinoPageRoute(
                    builder: (context) => const Screen14GeneratingPlan(),
                  ),
                  (route) => false,
                );
              } else {
                // Returning user: go straight to the Dashboard
                Navigator.of(context).pushAndRemoveUntil(
                  CupertinoPageRoute(
                    builder: (context) => const Screen18Dashboard(),
                  ),
                  (route) => false,
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(100),
              ),
              elevation: 0,
            ),
            child: Text(
              !StorageService.isOnboardingComplete() ? 'Continue' : 'Back to Dashboard',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AIExplanationSheet extends StatefulWidget {
  final String questionId;
  const _AIExplanationSheet({required this.questionId});

  @override
  State<_AIExplanationSheet> createState() => _AIExplanationSheetState();
}

class _AIExplanationSheetState extends State<_AIExplanationSheet> {
  String _explanation = '';
  bool _isLoading = true;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    _startExplanation();
  }

  Future<void> _startExplanation() async {
    final cachedExpl = StorageService.getCachedAiExplanation(widget.questionId);
    if (cachedExpl != null && cachedExpl.isNotEmpty) {
      if (mounted) {
        setState(() {
          _explanation = cachedExpl;
          _isLoading = false;
        });
      }
      return;
    }

    try {
      final stream = ApiService.aiExplainStream(widget.questionId);

      await for (final chunk in stream) {
        if (_isDisposed) break;

        setState(() {
          _explanation += chunk;
          if (_isLoading && chunk.isNotEmpty) {
            _isLoading = false;
          }
        });
      }

      if (_isDisposed) return;
      
      if (_explanation.isNotEmpty) {
        StorageService.cacheAiExplanation(widget.questionId, _explanation);
      }

      if (_isLoading) {
        setState(() {
          _explanation = 'No explanation received from AI.';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (_isDisposed) return;

      setState(() {
        _explanation = 'Error: Failed to fetch explanation. $e';
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.7,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.auto_awesome, color: Color(0xFF3B82F6)),
                  const SizedBox(width: 10),
                  Text(
                    'AI explanation',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.close,
                    color: isDark ? Colors.white70 : Colors.black54),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              child: _isLoading && _explanation.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(color: AppColors.primary),
                          const SizedBox(height: 16),
                          Text(
                            'AI is thinking...',
                            style: GoogleFonts.poppins(
                                color:
                                    isDark ? Colors.white70 : Colors.black54),
                          ),
                        ],
                      ),
                    )
                  : MarkdownBody(
                      data: formatMarkdownContent(_explanation),
                      styleSheet: MarkdownStyleSheet(
                        p: GoogleFonts.poppins(
                          fontSize: 15,
                          color: isDark ? Colors.white : Colors.black87,
                          height: 1.6,
                        ),
                        strong: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                          height: 1.6,
                        ),
                        em: GoogleFonts.poppins(
                          fontSize: 15,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white : Colors.black87,
                          height: 1.6,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
