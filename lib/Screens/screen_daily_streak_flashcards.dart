import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_colors.dart';
import '../services/storage_service.dart';
import '../services/api/api_service.dart';
import '../providers/bookmark_provider.dart';
import 'screen18_dashboard.dart';
import '../widgets/bouncing_wrapper.dart';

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

class DailyStreakFlashcardsScreen extends ConsumerStatefulWidget {
  final bool isManualOpen;

  const DailyStreakFlashcardsScreen({
    super.key,
    this.isManualOpen = false,
  });

  @override
  ConsumerState<DailyStreakFlashcardsScreen> createState() =>
      _DailyStreakFlashcardsScreenState();
}

class _DailyStreakFlashcardsScreenState
    extends ConsumerState<DailyStreakFlashcardsScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  bool _isLoading = true;

  List<FlashcardData> _flashcards = [];

  final List<Color> _categoryColors = [
    const Color(0xFF6366F1),
    const Color(0xFFEC4899),
    const Color(0xFF10B981),
    const Color(0xFFF59E0B),
  ];

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await Future.wait([
      _loadFlashcardsFromApi(),
    ]);

    setState(() {
      _isLoading = false;
    });

    if (!widget.isManualOpen) {
      // Mark as viewed immediately when the screen opens
      await StorageService.markDailyFlashcardsViewed();
    }
  }

  Future<void> _loadFlashcardsFromApi() async {
    try {
      final flashcardsList = await ApiService.getDailyFlashcards();

      List<FlashcardData> mappedData = [];
      for (int i = 0; i < flashcardsList.length && i < 5; i++) {
        final flashcardMap = flashcardsList[i] as Map<String, dynamic>;

        final category =
            (flashcardMap['tags'] as List<dynamic>?)?.isNotEmpty == true
                ? flashcardMap['tags'].first.toString()
                : 'General';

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
      debugPrint("❌ Failed to load flashcards: $e");
      _flashcards = [
        FlashcardData(
          id: 'fb1',
          category: 'Getting Started',
          term: 'Welcome to Daily Flashcards!',
          definition:
              "We couldn't load your personalized flashcards today. Check back later.",
          categoryColor: const Color(0xFF6366F1),
          icon: Icons.info_outline,
        )
      ];
    }
  }

  void _onClose() {
    if (widget.isManualOpen) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const Screen18Dashboard(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: _buildCurrentState(),
    );
  }

  Widget _buildCurrentState() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    return _buildFlashcardsState();
  }

  Widget _buildFlashcardsState() {
    return Container(
      key: const ValueKey('flashcards'),
      color: const Color(0xFFF1F5F9),
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daily Cards',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_currentPage + 1}/${_flashcards.length}',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                itemCount: _flashcards.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 12),
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 0.8,
                        child: _FlashcardItem(data: _flashcards[index]),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            // "Next" or "Finish" Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: BouncingWrapper(
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: () {
                      if (_currentPage < _flashcards.length - 1) {
                        _pageController.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      } else {
                        _onClose();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    child: Text(
                      _currentPage < _flashcards.length - 1
                          ? "Next Card"
                          : "Finish",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlashcardItem extends ConsumerStatefulWidget {
  final FlashcardData data;

  const _FlashcardItem({required this.data});

  @override
  ConsumerState<_FlashcardItem> createState() => _FlashcardItemState();
}

class _FlashcardItemState extends ConsumerState<_FlashcardItem> {
  bool _isLiking = false;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _toggleBookmark() async {
    if (_isLiking) return;
    setState(() => _isLiking = true);

    try {
      await ref.read(bookmarkStatusProvider(widget.data.id).notifier).toggle();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to update bookmark.")),
      );
    } finally {
      if (mounted) setState(() => _isLiking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkStatus = ref.watch(bookmarkStatusProvider(widget.data.id));
    final isBookmarked = bookmarkStatus.value ?? widget.data.isBookmarked;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: widget.data.categoryColor.withOpacity(0.1),
            blurRadius: 40,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          // Category Chip & Bookmark
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: widget.data.categoryColor,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              IconButton(
                onPressed: _toggleBookmark,
                icon: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? widget.data.categoryColor : Colors.grey,
                  size: 28,
                ),
              ),
            ],
          ),

          // Question Content - Centered in remaining space
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Text(
                  widget.data.definition,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 20, // Slightly larger for better readability
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
