import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screen8_assessment_intro.dart';
import '../widgets/bouncing_wrapper.dart';

class ScreenFocusAreas extends StatefulWidget {
  const ScreenFocusAreas({super.key});

  @override
  State<ScreenFocusAreas> createState() => _ScreenFocusAreasState();
}

class _ScreenFocusAreasState extends State<ScreenFocusAreas> {
  final List<String> _options = [
    'I. Project Management Fundamentals and Core Concepts',
    'II. Predictive, Plan-Based Methodologies',
    'III. Agile Frameworks/Methodologies',
    'IV. Business Analysis Frameworks',
  ];

  List<String> _selectedOptions = [];

  void _toggleOption(String option) {
    setState(() {
      if (_selectedOptions.contains(option)) {
        _selectedOptions.remove(option);
      } else {
        _selectedOptions.add(option);
      }
    });
  }

  void _toggleAll(bool? value) {
    setState(() {
      if (value == true) {
        _selectedOptions = List.from(_options);
      } else {
        _selectedOptions.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool allSelected = _selectedOptions.length == _options.length;

    return Scaffold(
      backgroundColor: const Color(0xFF020E21), // Dark Navy
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back,
                        color: Colors.white, size: 28),
                  ),

                  // Progress Bar
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0),
                      child: Stack(
                        children: [
                          Container(
                            height: 6,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          Container(
                            height: 6,
                            width: 280, // Roughly 90%
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E88E5),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // Title
              Center(
                child: Text(
                  'Focus Areas',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // Subtitle
              Center(
                child: Text(
                  'Which topics do you want to concentrate on the most?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Select All Header
              Row(
                children: [
                  Theme(
                    data: ThemeData(unselectedWidgetColor: Colors.grey),
                    child: Checkbox(
                      value: allSelected,
                      onChanged: _toggleAll,
                      activeColor: const Color(0xFF1E88E5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                    ),
                  ),
                  Text(
                    'Select All Categories',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 12.0),
                child: Text(
                  '${_selectedOptions.length} of ${_options.length} selected',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // List Options
              ..._options.map((option) {
                final isSelected = _selectedOptions.contains(option);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GestureDetector(
                    onTap: () => _toggleOption(option),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 24),
                      decoration: BoxDecoration(
                        color: Colors.transparent, // Background transparent
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? Colors.white.withOpacity(
                                  0.5) // Light border when selected based on image? Or perhaps just lighter grey outline.
                              // Looking at image: Selection seems to trigger outline. Actually visual shows thin grey outline for unselected, maybe slightly brighter or same for selected.
                              // BUT, wait, the image shows "Select All" unchecked. The items below seem unselected (grey outline).
                              // If I look closely at image 2 (or the only image), "Select All Categories" is UNCHECKED.
                              // The items "I. ...", "II. ..." have thin grey borders.
                              // Let's assume standard behavior: Blue/Bright border when selected.
                              : Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        option,
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              }),

              const Spacer(),

              // Next Button
              BouncingWrapper(
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      // Navigate to next screen
                      Navigator.push(
                        context,
                        CupertinoPageRoute(
                            builder: (_) => const Screen8AssessmentIntro()),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E88E5), // Blue Button
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: Text(
                      'Next',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
