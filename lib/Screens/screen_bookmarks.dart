import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:animate_do/animate_do.dart';
import '../config/app_colors.dart';
import '../providers/bookmark_provider.dart';
import '../models/api_models.dart';
import '../models/question_model.dart';
import '../services/ai_service.dart';
import '../widgets/error_illustration.dart';
import '../utils/haptic_helper.dart';
import '../services/storage_service.dart';

class ScreenBookmarks extends ConsumerStatefulWidget {
  const ScreenBookmarks({super.key});

  @override
  ConsumerState<ScreenBookmarks> createState() => _ScreenBookmarksState();
}

class _ScreenBookmarksState extends ConsumerState<ScreenBookmarks> {
  @override
  Widget build(BuildContext context) {
    final bookmarksAsync = ref.watch(bookmarksProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkBackground
            : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back,
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.darkTextPrimary
                  : AppColors.textPrimary),
          onPressed: () {
            HapticHelper.lightImpact();
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Saved Questions',
          style: GoogleFonts.poppins(
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.darkTextPrimary
                : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          bookmarksAsync.maybeWhen(
            data: (response) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  '${response.total} saved',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        child: bookmarksAsync.when(
          data: (response) {
            final items = response.items;
            if (items.isEmpty) {
              return KeyedSubtree(
                key: const ValueKey('empty_state'),
                child: _buildEmptyState(),
              );
            }

            return ListView.builder(
              key: const ValueKey('bookmarks_list'),
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final bookmark = items[index];
                return FadeInUp(
                  key: ValueKey('anim_${bookmark.question.id}'),
                  duration: const Duration(milliseconds: 400),
                  delay: Duration(milliseconds: (index * 50).clamp(0, 500)),
                  child: _QuestionCard(
                    key: ValueKey('card_${bookmark.question.id}'),
                    question: bookmark.question,
                    onUnbookmark: () {
                      HapticHelper.lightImpact();
                      ref
                          .read(bookmarkStatusProvider(bookmark.question.id)
                              .notifier)
                          .toggle();
                    },
                  ),
                );
              },
            );
          },
          loading: () => const Center(
            key: ValueKey('loading'),
            child: CircularProgressIndicator(),
          ),
          error: (error, stack) => KeyedSubtree(
            key: const ValueKey('error'),
            child: ErrorIllustration(
              type: IllustrationType.error,
              title: 'Error Loading Bookmarks',
              message: error.toString(),
              onRetry: () => ref.refresh(bookmarksProvider),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const ErrorIllustration(
      type: IllustrationType.empty,
      title: 'No Saved Questions',
      message: 'Your bookmarked questions will appear here for quick review.',
    );
  }
}

class _QuestionCard extends StatefulWidget {
  final Question question;
  final VoidCallback? onUnbookmark;
  const _QuestionCard({super.key, required this.question, this.onUnbookmark});

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool _showExplanation = false;
  String _aiExplanation = '';
  bool _isExplaining = false;

  void _explainWithAi() async {
    final cachedExpl = StorageService.getCachedAiExplanation(widget.question.id);
    if (cachedExpl != null && cachedExpl.isNotEmpty) {
      if (mounted) {
        setState(() {
          _showExplanation = true;
          _isExplaining = false;
          _aiExplanation = cachedExpl;
        });
      }
      return;
    }

    setState(() {
      _showExplanation = true;
      _isExplaining = true;
      _aiExplanation = '';
    });

    try {
      await for (final response in AiService.streamExplain(
          AiExplainRequest(
            questionId: widget.question.id,
            prompt: 'Please provide a detailed and proper explanation.'
          ))) {
        debugPrint('Chunk: ${response.text}');
        if (mounted) {
          setState(() {
            _aiExplanation += response.text;
            if (response.done) {
              _isExplaining = false;
              StorageService.cacheAiExplanation(widget.question.id, _aiExplanation);
            }
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiExplanation = 'Error generating explanation: $e';
          _isExplaining = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCardBackground : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? Border.all(color: AppColors.darkBorder) : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.primary.withOpacity(0.1)
                        : const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.question.metadata.category,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.primaryLight
                          : const Color(0xFF2563EB),
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                widget.question.metadata.difficulty.toUpperCase(),
                style: GoogleFonts.poppins(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color:
                      _getDifficultyColor(widget.question.metadata.difficulty),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            widget.question.content,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color:
                  isDark ? AppColors.darkTextPrimary : const Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 16),
          ...widget.question.options.map((opt) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: opt.key == widget.question.correctAnswer
                            ? const Color(0xFF10B981)
                            : (isDark
                                ? AppColors.darkBorder
                                : const Color(0xFFF1F5F9)),
                      ),
                      child: Center(
                        child: Text(
                          opt.key,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: opt.key == widget.question.correctAnswer
                                ? Colors.white
                                : (isDark
                                    ? AppColors.darkTextSecondary
                                    : const Color(0xFF64748B)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        opt.text,
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: opt.key == widget.question.correctAnswer
                              ? const Color(0xFF059669)
                              : (isDark
                                  ? AppColors.darkTextSecondary
                                  : const Color(0xFF475569)),
                          fontWeight: opt.key == widget.question.correctAnswer
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
          const Divider(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () {
                  HapticHelper.lightImpact();
                  if (!_showExplanation) {
                    if (_aiExplanation.isNotEmpty) {
                      setState(() => _showExplanation = true);
                    } else {
                      _explainWithAi();
                    }
                  }
                },
                icon: const Icon(Icons.auto_awesome, size: 18),
                label: Text(_isExplaining ? 'Thinking...' : 'AI Explain'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF7C3AED),
                ),
              ),
              Row(
                children: [
                  if (_showExplanation)
                    IconButton(
                      onPressed: () {
                        HapticHelper.lightImpact();
                        setState(() => _showExplanation = false);
                      },
                      icon: const Icon(Icons.keyboard_arrow_up),
                      tooltip: 'Hide explanation',
                    ),
                  if (widget.onUnbookmark != null)
                    IconButton(
                      onPressed: widget.onUnbookmark,
                      icon: const Icon(Icons.bookmark_remove_outlined),
                      color: const Color(0xFFEF4444),
                      tooltip: 'Remove bookmark',
                    ),
                ],
              ),
            ],
          ),
          if (_showExplanation)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkCardBackground
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : const Color(0xFFE2E8F0)),
              ),
              child: _aiExplanation.isEmpty && _isExplaining
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(8.0),
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : MarkdownBody(
                      data: _aiExplanation,
                      styleSheet: MarkdownStyleSheet(
                        p: GoogleFonts.poppins(
                            fontSize: 13,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : const Color(0xFF334155)),
                      ),
                    ),
            ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return const Color(0xFF10B981);
      case 'medium':
        return const Color(0xFFF59E0B);
      case 'hard':
        return const Color(0xFFEF4444);
      default:
        return Colors.grey;
    }
  }
}
