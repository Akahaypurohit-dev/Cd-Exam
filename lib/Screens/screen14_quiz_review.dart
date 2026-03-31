import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class Screen14QuizReview extends StatefulWidget {
//   const Screen14QuizReview({Key? key}) : super(key: key);

//   @override
//   State<Screen14QuizReview> createState() => _Screen14QuizReviewState();
// }

// class _Screen14QuizReviewState extends State<Screen14QuizReview> with SingleTickerProviderStateMixin {
//   String _selectedTab = 'Incorrect'; // Default based on requirements/images showing Incorrect tab details

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF020E21), // Dark Navy
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         centerTitle: true,
//         automaticallyImplyLeading: false,
//         title: Text(
//           'Quiz Review',
//           style: GoogleFonts.poppins(
//             fontSize: 20,
//             fontWeight: FontWeight.bold,
//             color: Colors.white,
//           ),
//         ),
//       ),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Stats Grid
//               Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0F1B2D),
//                   borderRadius: BorderRadius.circular(20),
//                   border: Border.all(color: Colors.white.withOpacity(0.1)),
//                 ),
//                 child: Column(
//                   children: [
//                     Row(
//                       children: [
//                         _buildStatItem('Time', '0:10'),
//                         _buildStatItem('Score', '0%'),
//                       ],
//                     ),
//                     const SizedBox(height: 16),
//                     Row(
//                       children: [
//                         _buildStatItem('Correct Answers', '0'),
//                         _buildStatItem('Incorrect Answers', '5'),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),

//               const SizedBox(height: 32),

//               // Category Progress
//               Text(
//                 'Category Progress',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               _buildCategoryProgress('I. Project Management Fundamentals\nand Core Concepts', '0/2 Correct', 0.0),
//               _buildCategoryProgress('II. Predictive, Plan-Based\nMethodologies', '0/1 Correct', 0.0),
//               _buildCategoryProgress('III. Agile Frameworks/Methodologies', '0/1 Correct', 0.0),
//               _buildCategoryProgress('IV. Business Analysis Frameworks', '0/1 Correct', 0.0),

//               const SizedBox(height: 32),

//               // Answer Summary
//               Text(
//                 'Answer Summary',
//                 style: GoogleFonts.poppins(
//                   fontSize: 18,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Tabs
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   _buildTab('All'),
//                   _buildTab('Correct'),
//                   _buildTab('Incorrect'),
//                   _buildTab('Saved'),
//                 ],
//               ),
//               const SizedBox(height: 24),

//               // Tab Content
//               _buildTabContent(),

//               const SizedBox(height: 32),

//               // Next Button
//               SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: () {
//                      // Action for Next (Maybe go to home or dashboard root)
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF1E88E5),
//                     elevation: 0,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                   ),
//                   child: Text(
//                     'Next',
//                     style: GoogleFonts.poppins(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 24),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildStatItem(String label, String value) {
//     return Expanded(
//       child: Container(
//         padding: const EdgeInsets.symmetric(vertical: 16),
//         margin: const EdgeInsets.symmetric(horizontal: 4),
//         decoration: BoxDecoration(
//           color: const Color(0xFF020E21),
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Column(
//           children: [
//             Text(
//               label,
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 color: Colors.white70,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               value,
//               style: GoogleFonts.poppins(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildCategoryProgress(String title, String status, double progress) {
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 16.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Text(
//                   title,
//                   style: GoogleFonts.poppins(
//                     fontSize: 14,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 status,
//                 style: GoogleFonts.poppins(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFF1E88E5), // Blue text for status
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Stack(
//             children: [
//               Container(
//                 height: 6,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0F1B2D), // Darker track
//                   borderRadius: BorderRadius.circular(3),
//                 ),
//               ),
//               Container(
//                 height: 6,
//                 width: double.infinity * progress, // Use Constraints normally, but here mocked 0.0
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF1E88E5),
//                   borderRadius: BorderRadius.circular(3),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTab(String label) {
//     bool isSelected = _selectedTab == label;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedTab = label;
//         });
//       },
//       child: Column(
//         children: [
//           Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
//               color: isSelected ? Colors.white : Colors.white60,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Container(
//             height: 2,
//             width: 40, // Fixed small width indicator
//             color: isSelected ? Colors.white : Colors.transparent,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildTabContent() {
//     if (_selectedTab == 'Saved') {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(vertical: 40.0),
//           child: Text(
//             'No bookmarked questions yet. Start a quiz and tap the bookmark icon on any question you want to save.',
//             textAlign: TextAlign.center,
//             style: GoogleFonts.poppins(
//               color: Colors.white60,
//               fontSize: 14,
//             ),
//           ),
//         ),
//       );
//     }

//     // For 'Incorrect', 'All', 'Correct' (mocking Incorrect content as per image 2)
//     if (_selectedTab == 'Incorrect' || _selectedTab == 'All') {
//       return Column(
//         children: [
//           _buildQuestionCard(
//             'A project team is using Agile (Scrum) to manage a software development project. The team holds a short, time-boxed meeting each day to share progress, coordinate work, and surface blockers. What type of meeting is this?',
//             'Incorrect',
//             [
//               {'text': 'Kick-off Meeting', 'type': 'user_incorrect'},
//               {'text': 'Steering Committee Meeting', 'type': 'neutral'},
//               {'text': 'Daily Stand-up', 'type': 'correct'},
//               {'text': 'Lessons Learned Meeting', 'type': 'neutral'},
//             ]
//           ),
//           const SizedBox(height: 16),
//           _buildQuestionCard(
//             'Jordan is in the executing phase of a project. They are directing and managing project work to produce deliverables according to the project management plan and coordinating resources and tasks across the team. Which project management knowledge area best fits this activity?',
//             'Incorrect',
//             [
//               {'text': 'Project Procurement Management Knowledge Area', 'type': 'user_incorrect'}, // Approximation from partial text
//               // Assuming other options aren't fully visible or relevant for layout demo
//             ],
//             isPartial: true
//           ),
//         ],
//       );
//     }

//     return const SizedBox.shrink(); // Placeholder for Correct
//   }

//   Widget _buildQuestionCard(String question, String status, List<Map<String, String>> options, {bool isPartial = false}) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: const Color(0xFF1C131D), // Dark reddish bg for incorrect card
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(Icons.close, color: Color(0xFFE53935), size: 20),
//               const SizedBox(width: 8),
//               Text(
//                 status,
//                 style: GoogleFonts.poppins(
//                   color: const Color(0xFFE53935), // Red
//                   fontWeight: FontWeight.bold,
//                   fontSize: 14,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(
//             question,
//             style: GoogleFonts.poppins(
//               color: Colors.white,
//               fontSize: 14,
//               height: 1.5,
//             ),
//           ),
//           const SizedBox(height: 16),

//           if (!isPartial)
//             ...options.map((opt) {
//               Color textColor = Colors.white;
//               Widget? icon;

//               if (opt['type'] == 'user_incorrect') {
//                 textColor = const Color(0xFFE53935);
//                 icon = const Icon(Icons.cancel, color: Color(0xFFE53935), size: 20);
//               } else if (opt['type'] == 'correct') {
//                 textColor = const Color(0xFF43A047); // Green
//                 icon = const Icon(Icons.check_circle, color: Color(0xFF43A047), size: 20);
//               }

//               return Padding(
//                 padding: const EdgeInsets.only(bottom: 8.0),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: Text(
//                         opt['text']!,
//                         style: GoogleFonts.poppins(
//                           color: textColor,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ),
//                     if (icon != null) icon,
//                   ],
//                 ),
//               );
//             }).toList(),

//           if (!isPartial)
//             Padding(
//               padding: const EdgeInsets.only(top: 12.0),
//               child: Row(
//                 children: [
//                   Text(
//                     'Show Explanation',
//                     style: GoogleFonts.poppins(
//                       color: Colors.white,
//                       fontSize: 14,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   const SizedBox(width: 4),
//                   const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'screen15_generating_plan.dart';

class Screen14QuizReview extends StatefulWidget {
  const Screen14QuizReview({super.key});

  @override
  State<Screen14QuizReview> createState() => _Screen14QuizReviewState();
}

class _Screen14QuizReviewState extends State<Screen14QuizReview>
    with SingleTickerProviderStateMixin {
  String _selectedTab =
      'Incorrect'; // Default based on requirements/images showing Incorrect tab details

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020E21), // Dark Navy
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Text(
          'Quiz Review',
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats Grid
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F1B2D),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.1)),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        _buildStatItem('Time', '0:10'),
                        _buildStatItem('Score', '0%'),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildStatItem('Correct Answers', '0'),
                        _buildStatItem('Incorrect Answers', '5'),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Category Progress
              Text(
                'Category Progress',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              _buildCategoryProgress(
                  'I. Project Management Fundamentals\nand Core Concepts',
                  '0/2 Correct',
                  0.0),
              _buildCategoryProgress(
                  'II. Predictive, Plan-Based\nMethodologies',
                  '0/1 Correct',
                  0.0),
              _buildCategoryProgress(
                  'III. Agile Frameworks/Methodologies', '0/1 Correct', 0.0),
              _buildCategoryProgress(
                  'IV. Business Analysis Frameworks', '0/1 Correct', 0.0),

              const SizedBox(height: 32),

              // Answer Summary
              Text(
                'Answer Summary',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 16),

              // Tabs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildTab('All'),
                  _buildTab('Correct'),
                  _buildTab('Incorrect'),
                  _buildTab('Saved'),
                ],
              ),
              const SizedBox(height: 24),

              // Tab Content
              _buildTabContent(),

              const SizedBox(height: 32),

              // Next Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      CupertinoPageRoute(
                          builder: (_) => const Screen15GeneratingPlan()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E88E5),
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
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF020E21),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryProgress(String title, String status, double progress) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                status,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E88E5), // Blue text for status
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // FIXED: Using LayoutBuilder instead of double.infinity * progress
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                children: [
                  Container(
                    height: 6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F1B2D), // Darker track
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Container(
                    height: 6,
                    width: constraints.maxWidth *
                        progress, // FIXED: Now using actual width
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E88E5),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String label) {
    bool isSelected = _selectedTab == label;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedTab = label;
        });
      },
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected ? Colors.white : Colors.white60,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            height: 2,
            width: 40, // Fixed small width indicator
            color: isSelected ? Colors.white : Colors.transparent,
          ),
        ],
      ),
    );
  }

  Widget _buildTabContent() {
    if (_selectedTab == 'Saved') {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40.0),
          child: Text(
            'No bookmarked questions yet. Start a quiz and tap the bookmark icon on any question you want to save.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white60,
              fontSize: 14,
            ),
          ),
        ),
      );
    }

    // For 'Incorrect', 'All', 'Correct' (mocking Incorrect content as per image 2)
    if (_selectedTab == 'Incorrect' || _selectedTab == 'All') {
      return Column(
        children: [
          _buildQuestionCard(
              'A project team is using Agile (Scrum) to manage a software development project. The team holds a short, time-boxed meeting each day to share progress, coordinate work, and surface blockers. What type of meeting is this?',
              'Incorrect', [
            {'text': 'Kick-off Meeting', 'type': 'user_incorrect'},
            {'text': 'Steering Committee Meeting', 'type': 'neutral'},
            {'text': 'Daily Stand-up', 'type': 'correct'},
            {'text': 'Lessons Learned Meeting', 'type': 'neutral'},
          ]),
          const SizedBox(height: 16),
          _buildQuestionCard(
              'Jordan is in the executing phase of a project. They are directing and managing project work to produce deliverables according to the project management plan and coordinating resources and tasks across the team. Which project management knowledge area best fits this activity?',
              'Incorrect',
              [
                {
                  'text': 'Project Procurement Management Knowledge Area',
                  'type': 'user_incorrect'
                }, // Approximation from partial text
                // Assuming other options aren't fully visible or relevant for layout demo
              ],
              isPartial: true),
        ],
      );
    }

    return const SizedBox.shrink(); // Placeholder for Correct
  }

  Widget _buildQuestionCard(
      String question, String status, List<Map<String, String>> options,
      {bool isPartial = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1C131D), // Dark reddish bg for incorrect card
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.close, color: Color(0xFFE53935), size: 20),
              const SizedBox(width: 8),
              Text(
                status,
                style: GoogleFonts.poppins(
                  color: const Color(0xFFE53935), // Red
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            question,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          if (!isPartial)
            ...options.map((opt) {
              Color textColor = Colors.white;
              Widget? icon;

              if (opt['type'] == 'user_incorrect') {
                textColor = const Color(0xFFE53935);
                icon = const Icon(Icons.cancel,
                    color: Color(0xFFE53935), size: 20);
              } else if (opt['type'] == 'correct') {
                textColor = const Color(0xFF43A047); // Green
                icon = const Icon(Icons.check_circle,
                    color: Color(0xFF43A047), size: 20);
              }

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        opt['text']!,
                        style: GoogleFonts.poppins(
                          color: textColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    if (icon != null) icon,
                  ],
                ),
              );
            }),
          if (!isPartial)
            Padding(
              padding: const EdgeInsets.only(top: 12.0),
              child: Row(
                children: [
                  Text(
                    'Show Explanation',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.keyboard_arrow_down,
                      color: Colors.white, size: 20),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
