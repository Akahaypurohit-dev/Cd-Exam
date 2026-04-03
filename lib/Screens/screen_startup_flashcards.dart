import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/app_colors.dart';
import '../services/api/api_service.dart';
import 'screen6_assessment_welcome.dart';

class FlashcardData {
  final String term;
  final String definition;
  final String category;
  final Color categoryColor;
  final IconData icon;
  final String id;
  bool isBookmarked;

  FlashcardData({
    required this.term,
    required this.definition,
    required this.category,
    required this.categoryColor,
    required this.icon,
    required this.id,
    this.isBookmarked = false,
  });
}

class ScreenStartupFlashcards extends StatefulWidget {
  const ScreenStartupFlashcards({super.key});

  @override
  State<ScreenStartupFlashcards> createState() =>
      _ScreenStartupFlashcardsState();
}

class _ScreenStartupFlashcardsState extends State<ScreenStartupFlashcards> {
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentPage = 0;
  bool _isLoading = true;

  List<FlashcardData> _flashcards = [];

  // Mapping configurations
  final List<Color> _categoryColors = [
    const Color(0xFF6366F1),
    const Color(0xFFEC4899),
    const Color(0xFF10B981),
    const Color(0xFFF59E0B),
  ];

  @override
  void initState() {
    super.initState();
    _loadFlashcardsFromApi();
  }

  Future<void> _loadFlashcardsFromApi() async {
    try {
      final flashcardsList = await ApiService.getDailyFlashcards();

      List<FlashcardData> mappedData = [];
      for (int i = 0; i < flashcardsList.length && i < 10; i++) {
        final flashcardMap = flashcardsList[i] as Map<String, dynamic>;

        final category =
            (flashcardMap['tags'] as List<dynamic>?)?.isNotEmpty == true
                ? flashcardMap['tags'].first.toString()
                : 'Review';

        // Check if bookmarked in local app state, or based on the 'source' field
        bool isBookmarked = flashcardMap['source'] == 'bookmark';

        final textContent =
            flashcardMap['text'] as String? ?? 'No content available';

        mappedData.add(FlashcardData(
          id: flashcardMap['questionId'] as String? ?? 'id-$i',
          category: category,
          term: textContent,
          definition: textContent,
          categoryColor: _categoryColors[i % _categoryColors.length],
          icon: isBookmarked ? Icons.bookmark : Icons.lightbulb_outline,
          isBookmarked: isBookmarked,
        ));
      }

      if (mappedData.isNotEmpty) {
        _flashcards = mappedData;
      }
    } catch (e) {
      debugPrint("❌ Failed to load sequence flashcards: $e");
      _flashcards = [
        FlashcardData(
          id: 'fb2',
          category: 'Motivation',
          term: 'Keep Going!',
          definition:
              'We are unable to load your flashcards right now. Check back soon.',
          categoryColor: const Color(0xFFF59E0B),
          icon: Icons.local_fire_department_outlined,
        ),
      ];
    }

    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _navigateToWelcome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
            const Screen6AssessmentWelcome(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            // Header / Progress
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.grey),
                    onPressed: _navigateToWelcome,
                  ),
                  Text(
                    '${_currentPage + 1} / ${_flashcards.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(width: 48), // Balance for close button
                ],
              ),
            ),

            // Progress Bar
            LinearProgressIndicator(
              value: (_currentPage + 1) / _flashcards.length,
              backgroundColor: Colors.grey[300],
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.primary),
              minHeight: 2,
            ),

            const SizedBox(height: 24),

            // Carousel
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _flashcards.isEmpty
                      ? const Center(child: Text("No Cards Today"))
                      : PageView.builder(
                          controller: _pageController,
                          physics: const BouncingScrollPhysics(),
                          itemCount: _flashcards.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPage = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            return AnimatedBuilder(
                              animation: _pageController,
                              builder: (context, child) {
                                // Simple scale effect for focus
                                double value = 1.0;
                                if (_pageController.position.haveDimensions) {
                                  value = _pageController.page! - index;
                                  value =
                                      (1 - (value.abs() * 0.2)).clamp(0.8, 1.0);
                                }
                                return Center(
                                  child: SizedBox(
                                    height: Curves.easeOut.transform(value) *
                                        MediaQuery.of(context).size.height *
                                        0.7,
                                    width: Curves.easeOut.transform(value) *
                                        MediaQuery.of(context).size.width *
                                        0.9,
                                    child: child,
                                  ),
                                );
                              },
                              child: _FlashcardItem(data: _flashcards[index]),
                            );
                          },
                        ),
            ),

            const SizedBox(height: 32),

            // Bottom hint
            Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: Text(
                'Tap to flip  •  Swipe to view next',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[500],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardItem extends StatefulWidget {
  final FlashcardData data;

  const _FlashcardItem({required this.data});

  @override
  State<_FlashcardItem> createState() => _FlashcardItemState();
}

class _FlashcardItemState extends State<_FlashcardItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _frontAnimation;
  late Animation<double> _backAnimation;
  bool _isFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(milliseconds: 600), vsync: this);

    _frontAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -pi / 2), weight: 50),
      TweenSequenceItem(tween: ConstantTween(-pi / 2), weight: 50),
    ]).animate(_controller);

    _backAnimation = TweenSequence([
      TweenSequenceItem(tween: ConstantTween(pi / 2), weight: 50),
      TweenSequenceItem(tween: Tween(begin: pi / 2, end: 0.0), weight: 50),
    ]).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_isFront) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
    _isFront = !_isFront;
  }

  bool _isBookmarking = false;

  Future<void> _toggleBookmark() async {
    if (_isBookmarking) return;
    setState(() => _isBookmarking = true);

    try {
      if (widget.data.isBookmarked) {
        await ApiService.removeBookmark(widget.data.id);
      } else {
        await ApiService.addBookmark(widget.data.id);
      }
      setState(() {
        widget.data.isBookmarked = !widget.data.isBookmarked;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update bookmark.")),
      );
    } finally {
      if (mounted) setState(() => _isBookmarking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flipCard,
      child: Stack(
        children: [
          // Front Card
          AnimatedBuilder(
            animation: _frontAnimation,
            builder: (context, child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(_frontAnimation.value),
                child: _isFront || _frontAnimation.value != -pi / 2
                    ? _buildCardSide(isFront: true)
                    : Container(),
              );
            },
          ),

          // Back Card
          AnimatedBuilder(
            animation: _backAnimation,
            builder: (context, child) {
              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.001)
                  ..rotateY(_backAnimation.value),
                child: !_isFront || _backAnimation.value != pi / 2
                    ? _buildCardSide(isFront: false)
                    : Container(),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCardSide({required bool isFront}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isFront) ...[
            // Front Content
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: widget.data.categoryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.data.category.toUpperCase(),
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: widget.data.categoryColor,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: _toggleBookmark,
                  icon: Icon(
                    widget.data.isBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: widget.data.isBookmarked
                        ? widget.data.categoryColor
                        : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Text(
              widget.data.term,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Tap to flip',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
          ] else ...[
            // Back Content
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(width: 48), // Padding equivalent
                Icon(
                  widget.data.icon,
                  size: 32,
                  color: widget.data.categoryColor,
                ),
                IconButton(
                  onPressed: _toggleBookmark,
                  icon: Icon(
                    widget.data.isBookmarked
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    color: widget.data.isBookmarked
                        ? widget.data.categoryColor
                        : Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              widget.data.definition,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
