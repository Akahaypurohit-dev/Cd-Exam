import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/providers.dart';

class ScreenQuestionPaper extends ConsumerWidget {
  const ScreenQuestionPaper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizSessionAsync = ref.watch(quizSessionProvider);
    final currentIndex = ref.watch(currentQuestionIndexProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E88E5), // Primary blue
        elevation: 0,
        title: Text(
          'Question Paper',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: quizSessionAsync.when(
        data: (session) {
          if (session == null || session.questions.isEmpty) {
            return const Center(child: Text('No active quiz session found'));
          }

          final totalQuestions = session.questions.length;
          final attemptedCount = session.answers.length;
          final unattemptedCount = totalQuestions - attemptedCount;

          return Column(
            children: [
              // Summary Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border:
                      Border(bottom: BorderSide(color: Colors.grey.shade200)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      offset: const Offset(0, 4),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryStat('Total', totalQuestions, Colors.blue),
                    _buildSummaryStat(
                        'Attempted', attemptedCount, Colors.green),
                    _buildSummaryStat(
                        'Unattempted', unattemptedCount, Colors.orange),
                  ],
                ),
              ),

              // Questions List
              Expanded(
                child: ListView.separated(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: totalQuestions,
                  separatorBuilder: (context, index) => const Divider(),
                  itemBuilder: (context, index) {
                    final question = session.questions[index];
                    final existingAnswer = session.answers
                        .where((a) => a.questionId == question.id)
                        .lastOrNull;
                    final isCurrent = index == currentIndex;
                    final isAttempted = existingAnswer != null;

                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 8),
                      title: Text(
                        'Q${index + 1}. ${question.content}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color:
                              isCurrent ? Colors.blue.shade800 : Colors.black87,
                          fontWeight:
                              isCurrent ? FontWeight.w600 : FontWeight.w500,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: isAttempted
                          ? Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                'Answered: ${existingAnswer.selectedOption}',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : null,
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isAttempted
                              ? Colors.green.shade50
                              : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isAttempted
                                ? Colors.green.shade200
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Text(
                          isAttempted ? 'Attempted' : 'Pending',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: isAttempted
                                ? Colors.green.shade700
                                : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      onTap: () {
                        // Navigate to specific question and close overview
                        ref.read(currentQuestionIndexProvider.notifier).state =
                            index;
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildSummaryStat(String label, int value, MaterialColor color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color.shade700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
