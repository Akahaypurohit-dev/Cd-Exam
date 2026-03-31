import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cbt_question_shape.dart';

class QuestionStatusLegend extends StatelessWidget {
  final int answeredCount;
  final int notAnsweredCount;
  final int notVisitedCount;
  final int markedCount;
  final int answeredAndMarkedCount;

  const QuestionStatusLegend({
    super.key,
    required this.answeredCount,
    required this.notAnsweredCount,
    required this.notVisitedCount,
    required this.markedCount,
    required this.answeredAndMarkedCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade300, width: 1),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _LegendItem(
                  status: CbtQuestionStatus.answered,
                  count: answeredCount,
                  label: 'Answered',
                ),
              ),
              Expanded(
                child: _LegendItem(
                  status: CbtQuestionStatus.notAnswered,
                  count: notAnsweredCount,
                  label: 'Not\nAnswered',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _LegendItem(
                  status: CbtQuestionStatus.notVisited,
                  count: notVisitedCount,
                  label: 'Not Visited',
                ),
              ),
              Expanded(
                child: _LegendItem(
                  status: CbtQuestionStatus.markedForReview,
                  count: markedCount,
                  label: 'Marked for\nReview',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LegendItem(
                status: CbtQuestionStatus.answeredAndMarked,
                count: answeredAndMarkedCount,
                label: '',
                isFullWidth: true,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0, top: 4.0),
                  child: Text(
                    'Answered & Marked for Review\n(will be considered for evaluation)',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: Colors.black87,
                      height: 1.2,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final CbtQuestionStatus status;
  final int count;
  final String label;
  final bool isFullWidth;

  const _LegendItem({
    required this.status,
    required this.count,
    required this.label,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CbtQuestionShape(
              questionNumber:
                  count, // Using questionNumber to show the count inside the shape
              status: status,
              onTap: () {}, // Legend not clickable
              size: 36,
            ),
          ],
        ),
        if (!isFullWidth && label.isNotEmpty) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
                height: 1.2,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

