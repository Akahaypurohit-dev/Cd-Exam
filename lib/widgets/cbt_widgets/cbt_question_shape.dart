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
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _CbtShapePainter(status: status),
          child: Center(
            child: Text(
              questionNumber.toString(),
              style: TextStyle(
                color: _getTextColor(status),
                fontWeight: FontWeight.bold,
                fontSize: size * 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getTextColor(CbtQuestionStatus status) {
    if (status == CbtQuestionStatus.notVisited) {
      return Colors.black87;
    }
    return Colors.white;
  }
}

class _CbtShapePainter extends CustomPainter {
  final CbtQuestionStatus status;

  _CbtShapePainter({required this.status});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 1.0;

    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.black26
      ..strokeWidth = 1.0;

    final rect = Rect.fromLTWH(0, 0, size.width, size.height);

    switch (status) {
      case CbtQuestionStatus.notVisited:
        paint.color = const Color(0xFFE0E0E0); // Grey
        final rRect = RRect.fromRectAndRadius(rect, const Radius.circular(4));
        final gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.grey.shade300, Colors.grey.shade400],
        );
        paint.shader = gradient.createShader(rect);
        canvas.drawRRect(rRect, paint);
        canvas.drawRRect(rRect, borderPaint);
        paint.shader = null;
        break;

      case CbtQuestionStatus.notAnswered:
        // Red downward pointing shield/pentagon (Visited but skipped)
        paint.color = const Color(0xFFE94E27);
        const gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF36643), Color(0xFFD63C16)],
        );
        paint.shader = gradient.createShader(rect);

        final path = Path();
        path.moveTo(0, 0); // Top left
        path.lineTo(size.width, 0); // Top right
        path.lineTo(size.width, size.height * 0.65); // Right straight
        path.lineTo(size.width * 0.5, size.height); // Bottom point
        path.lineTo(0, size.height * 0.65); // Left straight
        path.close();

        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        paint.shader = null;
        break;

      case CbtQuestionStatus.answered:
        // Green upward pointing house/dome (Answered)
        paint.color = const Color(0xFF67B437);
        const gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7BCE49), Color(0xFF559A2A)],
        );
        paint.shader = gradient.createShader(rect);

        final path = Path();
        path.moveTo(size.width * 0.5, 0); // Top point
        path.lineTo(size.width, size.height * 0.35); // Right slant
        path.lineTo(size.width, size.height); // Right straight
        path.lineTo(0, size.height); // Bottom straight
        path.lineTo(0, size.height * 0.35); // Left straight
        path.close();

        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        paint.shader = null;
        break;

      case CbtQuestionStatus.markedForReview:
        // Purple circle
        paint.color = const Color(0xFF70428B);
        const gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8653A2), Color(0xFF5B3275)],
        );
        paint.shader = gradient.createShader(rect);

        canvas.drawCircle(
            Offset(size.width / 2, size.height / 2), size.width / 2, paint);
        canvas.drawCircle(Offset(size.width / 2, size.height / 2),
            size.width / 2, borderPaint);
        paint.shader = null;
        break;

      case CbtQuestionStatus.answeredAndMarked:
        // Purple circle with small green dot
        paint.color = const Color(0xFF70428B);
        const gradient = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF8653A2), Color(0xFF5B3275)],
        );
        paint.shader = gradient.createShader(rect);

        canvas.drawCircle(
            Offset(size.width / 2, size.height / 2), size.width / 2, paint);
        canvas.drawCircle(Offset(size.width / 2, size.height / 2),
            size.width / 2, borderPaint);
        paint.shader = null;

        final badgePaint = Paint()
          ..color = const Color(0xFF67B437)
          ..style = PaintingStyle.fill;
        final badgeBorder = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;

        final badgeRadius = size.width * 0.15;
        final badgeCenter = Offset(
          size.width * 0.85,
          size.height * 0.85,
        );

        canvas.drawCircle(badgeCenter, badgeRadius, badgePaint);
        canvas.drawCircle(badgeCenter, badgeRadius, badgeBorder);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _CbtShapePainter oldDelegate) {
    return oldDelegate.status != status;
  }
}


