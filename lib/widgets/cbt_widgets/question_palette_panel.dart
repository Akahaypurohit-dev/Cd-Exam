import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../models/models.dart' hide QuestionOption;
import '../../providers/providers.dart';
import 'cbt_question_shape.dart';
import 'question_status_legend.dart';

class QuestionPalettePanel extends ConsumerWidget {
  final VoidCallback onQuestionSelected;
  final String sectionName;

  const QuestionPalettePanel({
    super.key,
    required this.onQuestionSelected,
    this.sectionName = 'General',
  });

  CbtQuestionStatus _determineStatus(
    Question question,
    SubmittedAnswer? answer,
    bool isMarked,
    bool isVisited,
  ) {
    if (answer != null && isMarked) {
      return CbtQuestionStatus.answeredAndMarked;
    } else if (isMarked) {
      return CbtQuestionStatus.markedForReview;
    } else if (answer != null) {
      return CbtQuestionStatus.answered;
    } else if (isVisited) {
      return CbtQuestionStatus.notAnswered;
    } else {
      return CbtQuestionStatus.notVisited;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizSessionAsync = ref.watch(quizSessionProvider);
    final visitedQuestions = ref.watch(visitedQuestionsProvider);
    final markedQuestions = ref.watch(markedForReviewProvider);

    return quizSessionAsync.when(
      data: (session) {
        if (session == null) {
          return const Center(child: Text('No active session'));
        }

        final questions = session.questions;
        int answeredCount = 0;
        int notAnsweredCount = 0;
        int notVisitedCount = 0;
        int markedCount = 0;
        int answeredAndMarkedCount = 0;

        // Calculate counts
        for (final q in questions) {
          final answer =
              session.answers.where((a) => a.questionId == q.id).lastOrNull;
          final isMarked = markedQuestions.contains(q.id);
          final isVisited = visitedQuestions.contains(q.id);

          final status = _determineStatus(q, answer, isMarked, isVisited);

          switch (status) {
            case CbtQuestionStatus.answered:
              answeredCount++;
              break;
            case CbtQuestionStatus.notAnswered:
              notAnsweredCount++;
              break;
            case CbtQuestionStatus.notVisited:
              notVisitedCount++;
              break;
            case CbtQuestionStatus.markedForReview:
              markedCount++;
              break;
            case CbtQuestionStatus.answeredAndMarked:
              answeredAndMarkedCount++;
              break;
          }
        }

        return Container(
          width: 320, // Typical drawer width
          color: const Color(0xFFF8FAFC),
          child: Column(
            children: [
              // Profile Section (Mocked for CBT)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border:
                      Border(bottom: BorderSide(color: Colors.grey.shade300)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        border: Border.all(color: Colors.grey.shade400),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Icon(Icons.person,
                          size: 40, color: Colors.grey),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'John Doe',
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Legend
              QuestionStatusLegend(
                answeredCount: answeredCount,
                notAnsweredCount: notAnsweredCount,
                notVisitedCount: notVisitedCount,
                markedCount: markedCount,
                answeredAndMarkedCount: answeredAndMarkedCount,
              ),

              // Section Header
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: const Color(0xFF4A8BCC), // Blue header like reference
                child: Text(
                  sectionName,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),

              // Questions Grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4, // 4 items per row in drawer
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: questions.length,
                  itemBuilder: (context, index) {
                    final q = questions[index];
                    final answer = session.answers
                        .where((a) => a.questionId == q.id)
                        .lastOrNull;
                    final isMarked = markedQuestions.contains(q.id);
                    final isVisited = visitedQuestions.contains(q.id);

                    final status =
                        _determineStatus(q, answer, isMarked, isVisited);

                    return CbtQuestionShape(
                      questionNumber: index + 1,
                      status: status,
                      size: 48,
                      onTap: () {
                        // Update current question
                        ref.read(currentQuestionIndexProvider.notifier).state =
                            index;
                        // Mark as visited
                        ref
                            .read(visitedQuestionsProvider.notifier)
                            .update((state) {
                          return {...state, q.id};
                        });
                        // Close palette if needed
                        onQuestionSelected();
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const Center(child: Text('Error loading palette')),
    );
  }
}
