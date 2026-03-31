import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../google_fonts_shim.dart';
import 'dart:async';
import 'screen11_question3.dart';

class Screen10Question2 extends StatefulWidget {
  const Screen10Question2({super.key});

  @override
  State<Screen10Question2> createState() => _Screen10Question2State();
}

class _Screen10Question2State extends State<Screen10Question2> {
  // Timer State
  Timer? _timer;
  int _secondsElapsed = 48; // Start at 00:48 as per reference

  // Selection State
  String? _selectedOption;
  final List<Map<String, String>> _options = [
    {
      'id': 'A',
      'text':
          'Extend the Sprint and revise the Sprint Goal so the team can finish more work before ending the Sprint'
    },
    {
      'id': 'B',
      'text':
          'Decide which items meet the acceptance criteria and Definition of Done, accept those items, and give feedback about what is not acceptable'
    },
    {
      'id': 'C',
      'text':
          'Wait until the next Sprint Planning event to decide whether the work is acceptable'
    },
    {
      'id': 'D',
      'text':
          'Create a brand-new Sprint Backlog for the next Sprint during the Sprint Review'
    },
  ];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _secondsElapsed++;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    int min = seconds ~/ 60;
    int sec = seconds % 60;
    return '${min.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  void _onOptionSelected(String id) {
    setState(() {
      _selectedOption = id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020E21), // Dark Navy
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Top Title
              Center(
                child: Text(
                  'Quick Assessment',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Header Row: Question info + Timer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Text(
                        'Question 2 of 5',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Info Icon
                      const Icon(Icons.info_outline,
                          color: Color(0xFF1E88E5), size: 18),
                    ],
                  ),
                  // Timer Pill
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A1C24), // Dark reddish/brown tint
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _formatTime(_secondsElapsed),
                      style: GoogleFonts.poppins(
                        color: const Color(0xFFFFCDD2), // Light red text
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Progress Line
              Stack(
                children: [
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Container(
                    height: 4,
                    width: 140, // 40% (2/5)
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E88E5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Question Text
              RichText(
                text: TextSpan(
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 15,
                    height: 1.5,
                  ),
                  children: const [
                    TextSpan(text: 'During the '),
                    TextSpan(
                        text: 'Sprint Review',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(
                        text:
                            ', the team demonstrates the completed Increment. The Product Owner inspects the work against the agreed '),
                    TextSpan(
                        text: 'acceptance criteria',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: ' and the '),
                    TextSpan(
                        text: 'Definition of Done',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: '.\nWhat should the Product Owner do next?'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Options
              ..._options.map((option) {
                bool isSelected = _selectedOption == option['id'];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: GestureDetector(
                    onTap: () => _onOptionSelected(option['id']!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 16, horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF1E88E5)
                              : Colors.white.withOpacity(0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Letter Box
                          Container(
                            width: 24,
                            alignment: Alignment.center,
                            child: Text(
                              option['id']!,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Divider
                          Container(
                              width: 1,
                              height: 40,
                              color: Colors.white.withOpacity(0.1)),
                          const SizedBox(width: 16),
                          // Text
                          Expanded(
                            child: Text(
                              option['text']!,
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const Spacer(),

              // Footer Navigation
              Row(
                children: [
                  // Back Button
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      height: 56,
                      width: 56,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFF1E88E5)),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.arrow_back,
                          color: Color(0xFF1E88E5)),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Next Button
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton(
                        onPressed: _selectedOption != null
                            ? () {
                                Navigator.push(
                                  context,
                                  CupertinoPageRoute(
                                      builder: (_) =>
                                          const Screen11Question3()),
                                );
                              }
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E88E5),
                          disabledBackgroundColor: const Color(0xFF1A2639),
                          foregroundColor: Colors.white,
                          disabledForegroundColor: Colors.white38,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Next Question',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Bookmark Button
                  Container(
                    height: 56,
                    width: 56,
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFF1E88E5)),
                      borderRadius: BorderRadius.circular(16),
                      color: const Color(0xFF0F2646),
                    ),
                    child: const Icon(Icons.bookmark_border,
                        color: Color(0xFF1E88E5)),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
