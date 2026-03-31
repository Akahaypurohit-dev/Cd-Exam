import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../google_fonts_shim.dart';
import 'screen18_dashboard.dart';

class Screen17PremiumPlans extends StatefulWidget {
  const Screen17PremiumPlans({super.key});

  @override
  State<Screen17PremiumPlans> createState() => _Screen17PremiumPlansState();
}

class _Screen17PremiumPlansState extends State<Screen17PremiumPlans> {
  int _selectedPlanIndex = 2; // Default to "6 Months" (Best Deal)
  int _currentTestimonialIndex = 0;
  late ScrollController _testimonialScrollController;

  final List<Map<String, dynamic>> _plans = [
    {
      'title': '1 Week',
      'price': '₹1,250.00',
      'daily': '₹178.57/day',
      'tag': null,
    },
    {
      'title': '1 Month',
      'price': '₹2,600.00',
      'daily': '₹86.67/day',
      'tag': 'Better Deal',
    },
    {
      'title': '6 Months',
      'price': '₹6,300.00',
      'daily': '₹34.43/day',
      'tag': 'Best deal',
    },
  ];

  @override
  void initState() {
    super.initState();
    _testimonialScrollController = ScrollController();
    _testimonialScrollController.addListener(_onTestimonialScroll);
  }

  @override
  void dispose() {
    _testimonialScrollController.removeListener(_onTestimonialScroll);
    _testimonialScrollController.dispose();
    super.dispose();
  }

  void _onTestimonialScroll() {
    if (!_testimonialScrollController.hasClients) return;

    // Item width (300) + margin (16) = 316
    const itemExtent = 316.0;
    final offset = _testimonialScrollController.offset;
    // Calculate index based on center of the item visibility or starting edge
    // Adding half extent to toggle when > 50% scrolled to next
    int newIndex = (offset / itemExtent + 0.5).floor();

    // Clamp index
    if (newIndex < 0) newIndex = 0;
    if (newIndex > 2) newIndex = 2; // We have 3 items

    if (_currentTestimonialIndex != newIndex) {
      setState(() {
        _currentTestimonialIndex = newIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020E21),
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable Content
            SingleChildScrollView(
              padding:
                  const EdgeInsets.only(bottom: 250), // Space for bottom sheet
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  _buildBenefitsList(),
                  _buildTestimonials(),
                  _buildFeatureTable(),
                  const SizedBox(height: 20),
                ],
              ),
            ),

            // Fixed Bottom Section
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _buildBottomSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    CupertinoPageRoute(
                        builder: (context) => const Screen18Dashboard()),
                  );
                },
              ),
              Text(
                'Restore',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Unlock all features and get\nahead! Your study success story\nstarts here!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Access all premium study tools and accelerate\nyour learning journey today!',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: const Color(0xFFB0B8C1),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefitsList() {
    final benefits = [
      '1,299+ Exam Style Questions',
      'Exam Simulator',
      'Review Quiz Answers',
      'Improve faster based on subject practice\nperformance analysis',
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      child: Column(
        children: benefits.map((benefit) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.check, color: Color(0xFF2F80ED), size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    benefit,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTestimonials() {
    final testimonials = [
      {
        'name': 'Matthew A.',
        'review':
            '"This app made studying for the\nPMI CAPM so much easier! Highly\nrecommend!"',
        'image': 'assets/images/certificate_sample.png', // Placeholder
        'color': Colors.white,
      },
      {
        'name': 'Chloe D.',
        'review':
            '"Passed my Certified Associate in\nProject Management on the first try\nthanks to this app!"',
        'image': 'assets/images/certificate_sample_2.png',
        'color': Colors.white,
      },
      {
        'name': 'Safea H.',
        'review':
            '"The practice questions were spot-on for\nthe actual PMI CAPM exam."',
        'image': 'assets/images/certificate_sample_3.png',
        'color': Colors.white,
      }
    ];

    return Column(
      children: [
        SingleChildScrollView(
          controller: _testimonialScrollController,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children:
                testimonials.map((t) => _buildTestimonialCard(t)).toList(),
          ),
        ),
        const SizedBox(height: 8),
        // Dots indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(3, (index) {
            final isActive = _currentTestimonialIndex == index;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: _buildDot(isActive),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildDot(bool isActive) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: 8,
      height: 8,
      decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isActive
              ? const Color(0xFF2F80ED)
              : Colors.grey.withOpacity(0.5)),
    );
  }

  Widget _buildTestimonialCard(Map<String, dynamic> data) {
    return Container(
      width: 300,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1829),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E2A3C)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                data['name'],
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: List.generate(
                    5,
                    (index) => const Icon(Icons.star,
                        color: Color(0xFFFFC107), size: 18)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            data['review'],
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          // Certificate Mockup
          Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              // Conceptual representation of the certificate image
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Certification Exam Report",
                        style: GoogleFonts.poppins(
                            color: Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Container(height: 1, color: Colors.grey[300]),
                    const SizedBox(height: 8),
                    Row(children: [
                      Text("Score Performance: ",
                          style: GoogleFonts.poppins(
                              color: Colors.black, fontSize: 12)),
                      Text("Pass",
                          style: GoogleFonts.poppins(
                              color: Colors.black,
                              fontSize: 12,
                              fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 20),
                    // Faux chart
                    Container(
                        height: 10,
                        width: double.infinity,
                        decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(5)),
                        child: Row(children: [
                          Expanded(
                              flex: 3,
                              child: Container(color: Colors.red[100])),
                          Expanded(
                              flex: 4,
                              child: Container(color: Colors.orange[100])),
                          Expanded(
                              flex: 3,
                              child: Container(color: Colors.green[100])),
                        ]))
                  ])),
        ],
      ),
    );
  }

  Widget _buildFeatureTable() {
    final features = [
      {'name': '1299+ Questions', 'free': '150', 'premium': 'check'},
      {'name': 'Daily Question Limit', 'free': '20', 'premium': 'check'},
      {'name': 'Tailored Study Plan', 'free': 'check', 'premium': 'check'},
      {'name': 'Progressive Difficulty', 'free': 'check', 'premium': 'check'},
      {'name': 'Category Analytics', 'free': 'check', 'premium': 'check'},
      {'name': 'Study Achievements', 'free': 'check', 'premium': 'check'},
      {'name': 'Exam Simulator', 'free': 'check_grey', 'premium': 'check'},
      {'name': 'Review Answers', 'free': 'check_grey', 'premium': 'check'},
      {'name': 'Bookmark Questions', 'free': 'check_grey', 'premium': 'check'},
      {
        'name': 'Missed Questions Quiz',
        'free': 'check_grey',
        'premium': 'check'
      },
      {
        'name': '20 Random Questions Quiz',
        'free': 'check_grey',
        'premium': 'check'
      },
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0B1829),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1E2A3C)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Text(
                    'Features',
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Free',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Premium',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: Color(0xFF1E2A3C), height: 1),
          const SizedBox(height: 8),
          // Rows
          ...features.map((f) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      f['name']!,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Center(child: _buildFeatureValue(f['free']!)),
                  ),
                  Expanded(
                    flex: 2,
                    child: Center(child: _buildFeatureValue(f['premium']!)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFeatureValue(String value) {
    if (value == 'check') {
      return const Icon(Icons.check, color: Color(0xFF27AE60), size: 20);
    } else if (value == 'check_grey') {
      return const Icon(Icons.check, color: Color(0xFF3A4B5F), size: 20);
    } else {
      return Text(
        value,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
      );
    }
  }

  Widget _buildBottomSection() {
    return Container(
      decoration: BoxDecoration(
          color: const Color(0xFF1F2937),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, -5))
          ]),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_plans.length, (index) {
              final plan = _plans[index];
              final isSelected = _selectedPlanIndex == index;
              final isBestDeal = plan['tag'] != null;

              return Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedPlanIndex = index;
                    });
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(
                            vertical: 16, horizontal: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B1829).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF2F80ED)
                                : Colors.grey.withOpacity(0.2),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            Text(
                              plan['title'],
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              plan['price'],
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                                height: 1,
                                color: Colors.grey.withOpacity(0.3),
                                width: 40),
                            const SizedBox(height: 4),
                            Text(
                              plan['daily'],
                              style: GoogleFonts.poppins(
                                color: const Color(0xFFB0B8C1),
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isBestDeal)
                        Positioned(
                          top: -12,
                          left: 0,
                          right: 0,
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2F80ED),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                plan['tag'],
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_user_outlined,
                  color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Guaranteed with Google Play. Cancel anytime',
                  style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Terms of Service',
                style: GoogleFonts.poppins(
                    color: const Color(0xFF2F80ED),
                    fontSize: 11,
                    decoration: TextDecoration.underline),
              ),
              Text(
                ' and ',
                style: GoogleFonts.poppins(color: Colors.white, fontSize: 11),
              ),
              Text(
                'Privacy Policy',
                style: GoogleFonts.poppins(
                    color: const Color(0xFF2F80ED),
                    fontSize: 11,
                    decoration: TextDecoration.underline),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
