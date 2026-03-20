import 'package:flutter/material.dart';
import '../google_fonts_shim.dart';
import 'screen17_premium_plans.dart';

class Screen16StudyPlan extends StatelessWidget {
  const Screen16StudyPlan({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020E21),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              Text(
                'Your Study plan',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 40),
              // Graph Section
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 0.0), // No padding for full width graph
                  child: CustomPaint(
                    painter: StudyPlanGraphPainter(),
                    child: Container(),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              // Text Content
              Text(
                "Based on your inputs, We've created a personalized study plan for you.",
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 16),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: const Color(0xFFB0B8C1), // Grey text
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: 'By '),
                    TextSpan(
                      text: '15 Feb',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const TextSpan(
                      text: ', you should achieve your score goal,\nand by ',
                    ),
                    TextSpan(
                      text: '25 Feb',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const TextSpan(
                      text: ', you will feel highly confident for\nthe exam.',
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // Next Button
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const Screen17PremiumPlans(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2F80ED), // Primary Blue
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Next',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class StudyPlanGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2F80ED)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF2F80ED).withOpacity(0.2),
          const Color(0xFF2F80ED).withOpacity(0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Axis lines
    final axisPaint = Paint()
      ..color = const Color(0xFF3A4B5F)
      ..strokeWidth = 1;

    final textStyle = GoogleFonts.poppins(
      color: const Color(0xFFB0B8C1),
      fontSize: 12,
    );

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    // Margins
    const leftMargin = 40.0;
    const bottomMargin = 30.0;
    final graphWidth = size.width - leftMargin;
    final graphHeight = size.height - bottomMargin;

    // Draw Y Axis Labels
    final yLabels = ['90%', '71%', '52%', '33%', '14%'];
    final yPositions = [0.0, 0.25, 0.5, 0.75, 1.0]; // Relative positions

    for (int i = 0; i < yLabels.length; i++) {
        textPainter.text = TextSpan(text: yLabels[i], style: textStyle);
        textPainter.layout();
        final y = graphHeight * yPositions[i];
        
        // Center vertically on the tick, aligned left
        textPainter.paint(canvas, Offset(0, y - textPainter.height / 2));
    }

    // Draw Axis lines
    // Vertical Y axis line
    canvas.drawLine(
        const Offset(leftMargin, 0),
        Offset(leftMargin, graphHeight),
        axisPaint
    );
    
    // Horizontal X axis line
     canvas.drawLine(
        Offset(leftMargin, graphHeight),
        Offset(size.width, graphHeight),
        axisPaint
    );

    // Draw X Axis Labels
    final xLabels = ['Today', '19 Feb', '25 Feb'];
    final xPositions = [0.0, 0.75, 1.0]; 

    for (int i = 0; i < xLabels.length; i++) {
        textPainter.text = TextSpan(text: xLabels[i], style: textStyle);
        textPainter.layout();
        
        double x = leftMargin + (graphWidth * xPositions[i]);
        
        if (i == 0) {
             x += 10;
        } else if (i == xLabels.length - 1) {
             x -= textPainter.width;
        } else {
             x -= textPainter.width / 2;
        }

        textPainter.paint(canvas, Offset(x, graphHeight + 10));
    }

    // Draw Curve
    final path = Path();
    path.moveTo(leftMargin, graphHeight); // Start at bottom left (14%)

    // Helper for relative coordinates
    double x(double relX) => leftMargin + (graphWidth * relX);
    double y(double relY) => graphHeight - (graphHeight * relY);

    // The curve needs to go from 0,0 (relative) to 1.0,1.0 (relative)
    // But visual Y is inverted (0 is top). My y() helper handles inversion if relY is 0..1 (0=bottom, 1=top)
    
    // Key points to approximate the wavy S-curve:
    // Start: (0,0)
    // 3 distinct "bumps" or waves up.
    
    // Wave 1
    path.cubicTo(
      x(0.1), y(0.05), // Control 1
      x(0.15), y(0.15), // Control 2
      x(0.25), y(0.2), // End 1
    );
    
    // Wave 2
    path.cubicTo(
      x(0.35), y(0.25), 
      x(0.4), y(0.4), 
      x(0.5), y(0.55),
    );
    
    // Wave 3
    path.cubicTo(
      x(0.6), y(0.7),
      x(0.65), y(0.75),
      x(0.75), y(0.8),
    );

    // Final stretch to top right
    path.cubicTo(
        x(0.85), y(0.85),
        x(0.9), y(0.95),
        x(1.0), y(1.0)
    );

    canvas.drawPath(path, paint);

    // Draw Fill
    final fillPath = Path.from(path);
    fillPath.lineTo(x(1.0), graphHeight);
    fillPath.lineTo(leftMargin, graphHeight);
    fillPath.close();
    
    canvas.drawPath(fillPath, fillPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
