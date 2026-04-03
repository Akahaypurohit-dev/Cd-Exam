import 'package:flutter/material.dart';

enum CbtQuestionStatus {
  notVisited,
  notAnswered,
  answered,
  markedForReview,
  answeredAndMarked,
}

class CbtQuestionShape extends StatelessWidget {
  final int questionNumber;
  final CbtQuestionStatus status;
  final VoidCallback onTap;
  final double size;

  const CbtQuestionShape({
    super.key,
    required this.questionNumber,
    required this.status,
    required this.onTap,
    this.size = 48.0,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color borderColor;
    Color textColor;

    switch (status) {
      case CbtQuestionStatus.notVisited:
        bgColor = const Color(0xFFF1F5F9); // Slate 100
        borderColor = const Color(0xFFE2E8F0); // Slate 200
        textColor = const Color(0xFF64748B); // Slate 500
        break;
      case CbtQuestionStatus.notAnswered:
        bgColor = const Color(0xFFFEF2F2); // Red 50
        borderColor = const Color(0xFFFCA5A5); // Red 300
        textColor = const Color(0xFFEF4444); // Red 500
        break;
      case CbtQuestionStatus.answered:
        bgColor = const Color(0xFF10B981); // Emerald 500
        borderColor = const Color(0xFF10B981);
        textColor = Colors.white;
        break;
      case CbtQuestionStatus.markedForReview:
        bgColor = const Color(0xFF8B5CF6); // Violet 500
        borderColor = const Color(0xFF8B5CF6);
        textColor = Colors.white;
        break;
      case CbtQuestionStatus.answeredAndMarked:
        bgColor = const Color(0xFF8B5CF6); // Violet 500
        borderColor = const Color(0xFF8B5CF6);
        textColor = Colors.white;
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor, width: 1.5),
                boxShadow: status != CbtQuestionStatus.notVisited
                    ? [
                        BoxShadow(
                          color: bgColor.withOpacity(0.3),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : null,
              ),
              child: Center(
                child: Text(
                  questionNumber.toString(),
                  style: TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.bold,
                    fontSize: size * 0.4,
                  ),
                ),
              ),
            ),
            if (status == CbtQuestionStatus.answeredAndMarked)
              Positioned(
                bottom: -2,
                right: -2,
                child: Container(
                  width: size * 0.35,
                  height: size * 0.35,
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}


