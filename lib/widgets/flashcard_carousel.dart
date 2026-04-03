import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_colors.dart';
import '../widgets/skeleton_loader.dart';
import '../providers/providers.dart';
import '../providers/bookmark_provider.dart';

class FlashcardUIItem {
  final String id;
  final String title;
  final String content;
  final String category;
  final List<Color> gradientColors;
  final IconData icon;
  final bool initialBookmarked;

  FlashcardUIItem({
    required this.id,
    required this.title,
    required this.content,
    required this.category,
    required this.gradientColors,
    required this.icon,
    required this.initialBookmarked,
  });
}

class FlashcardCarousel extends ConsumerStatefulWidget {
  const FlashcardCarousel({super.key});

  @override
  ConsumerState<FlashcardCarousel> createState() => _FlashcardCarouselState();
}

class _FlashcardCarouselState extends ConsumerState<FlashcardCarousel>
    with SingleTickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _entryAnimationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  int _currentPage = 0;

  final List<List<Color>> _gradients = [
    [const Color(0xFF4F46E5), const Color(0xFF818CF8)],
    [const Color(0xFFDB2777), const Color(0xFFF472B6)],
    [const Color(0xFF059669), const Color(0xFF34D399)],
    [const Color(0xFFD97706), const Color(0xFFFBBF24)],
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.92);
    _entryAnimationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));

    _fadeAnimation = CurvedAnimation(
        parent: _entryAnimationController, curve: Curves.easeOut);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _entryAnimationController, curve: Curves.easeOutQuart));

    _entryAnimationController.forward();
  }

  List<FlashcardUIItem> _mapToUIItems(List<dynamic> flashcardsList) {
    List<FlashcardUIItem> loadedItems = [];
    for (int i = 0; i < flashcardsList.length && i < 5; i++) {
      final flashcardMap = flashcardsList[i] as Map<String, dynamic>;

      final category =
          (flashcardMap['tags'] as List<dynamic>?)?.isNotEmpty == true
              ? flashcardMap['tags'].first.toString()
              : 'Q&A';

      String extractId(dynamic val) {
        if (val == null) return '';
        if (val is String) return val;
        if (val is Map) {
          return val['id']?.toString() ??
              val['_id']?.toString() ??
              val['\$oid']?.toString() ??
              val.toString();
        }
        return val.toString();
      }

      dynamic questionIdVal = flashcardMap['questionId'];
      if (questionIdVal == null && flashcardMap['question'] is Map) {
        final q = flashcardMap['question'] as Map;
        questionIdVal = q['_id'] ?? q['id'];
      }
      final id = extractId(
          questionIdVal ?? flashcardMap['_id'] ?? flashcardMap['id']);

      final initialBookmarked = (flashcardMap['bookmarked'] as bool?) ??
          (flashcardMap['source'] == 'bookmark');

      loadedItems.add(FlashcardUIItem(
        id: id,
        category: category,
        title: 'Review Question',
        content: flashcardMap['text'] as String? ?? 'No explanation provided.',
        gradientColors: _gradients[i % _gradients.length],
        icon: flashcardMap['source'] == 'bookmark'
            ? Icons.bookmark
            : Icons.lightbulb_outline,
        initialBookmarked: initialBookmarked,
      ));
    }
    return loadedItems;
  }

  @override
  void dispose() {
    _pageController.dispose();
    _entryAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final flashcardsAsync = ref.watch(dailyFlashcardsProvider);

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height:
                  MediaQuery.of(context).orientation == Orientation.landscape
                      ? MediaQuery.of(context).size.height * 0.45
                      : 160,
              child: flashcardsAsync.when(
                data: (flashcardsList) {
                  final flashcards = _mapToUIItems(flashcardsList);

                  if (flashcards.isEmpty) {
                    return Center(
                      child: Text(
                        'No Flashcards Today',
                        style: GoogleFonts.poppins(color: Colors.grey),
                      ),
                    );
                  }

                  return PageView.builder(
                    controller: _pageController,
                    itemCount: flashcards.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return FadeIn(
                        duration: const Duration(milliseconds: 500),
                        delay: Duration(milliseconds: 100 * index),
                        child: _FlashcardCard(item: flashcards[index]),
                      );
                    },
                  );
                },
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: SkeletonLoader(
                    width: double.infinity,
                    height: double.infinity,
                    borderRadius: 16,
                  ),
                ),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          color: Colors.red, size: 32),
                      const SizedBox(height: 8),
                      Text(
                        'Failed to load flashcards',
                        style: GoogleFonts.poppins(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            flashcardsAsync.maybeWhen(
              data: (list) => _buildPageIndicator(list.length.clamp(0, 5)),
              orElse: () => const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator(int count) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(count, (index) {
        final isActive = index == _currentPage;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 4,
          width: isActive ? 16 : 4,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.primary
                : AppColors.primary.withOpacity(0.2),
            borderRadius: BorderRadius.circular(2),
          ),
        );
      }),
    );
  }
}

/// Individual flashcard card that watches the shared [bookmarkStatusProvider].
/// Both this card (on the dashboard) and the Daily Cards screen use the same
/// provider, so a bookmark toggled in either place is instantly reflected
/// in the other.
class _FlashcardCard extends ConsumerWidget {
  final FlashcardUIItem item;

  const _FlashcardCard({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookmarkAsync = ref.watch(bookmarkStatusProvider(item.id));
    // Fall back to the initial value from the API while the provider loads.
    final isBookmarked = bookmarkAsync.value ?? item.initialBookmarked;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: item.gradientColors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: item.gradientColors.first.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle decorative circle
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Category chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        item.category.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Colors.white.withOpacity(0.95),
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    // Bookmark button — uses shared provider
                    GestureDetector(
                      onTap: () {
                        ref
                            .read(bookmarkStatusProvider(item.id).notifier)
                            .toggle();
                      },
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isBookmarked
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                          key: ValueKey(isBookmarked),
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Text(
                  item.content,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    height: 1.4,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const Spacer(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
