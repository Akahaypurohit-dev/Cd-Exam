import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screen16_study_plan.dart'; // Destination

class Screen15GeneratingPlan extends StatefulWidget {
  const Screen15GeneratingPlan({super.key});

  @override
  State<Screen15GeneratingPlan> createState() => _Screen15GeneratingPlanState();
}

class _Screen15GeneratingPlanState extends State<Screen15GeneratingPlan>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    // Animation duration: 8 seconds (between 5-10s as requested)
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    // Start animation
    _controller.forward();

    // Listen for completion
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _navigateToNextScreen();
      }
    });
  }

  void _navigateToNextScreen() {
    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(builder: (_) => const Screen16StudyPlan()),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020E21),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Generating Your Study Plan',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white, // Dark Navy Blue text
                ),
              ),
              const SizedBox(height: 24),
              // Custom Progress Bar
              AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return Container(
                    height: 8,
                    width: 150, // Fixed width for the track
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E0E0), // Light grey track
                      borderRadius: BorderRadius.circular(4),
                    ),
                    alignment: Alignment
                        .center, // Center alignment for center-out expansion
                    child: Container(
                      height: 8,
                      width: 150 * _animation.value, // Grows based on animation
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E88E5), // Blue fill
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
