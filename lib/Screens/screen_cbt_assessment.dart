import 'package:flutter/cupertino.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/providers.dart';
import '../services/storage_service.dart';
import '../models/models.dart' hide QuestionOption;
import '../widgets/cbt_widgets/question_palette_panel.dart';
import 'screen_quiz_review.dart';
import 'screen18_dashboard.dart';
import '../utils/haptic_helper.dart';
import '../widgets/custom_loading_overlay.dart';
import '../config/app_colors.dart';
import 'package:animate_do/animate_do.dart';
import '../widgets/bouncing_wrapper.dart';

class ScreenCbtAssessment extends ConsumerStatefulWidget {
  final String title;
  final String? templateId;
  const ScreenCbtAssessment({super.key, this.title = 'Assessment', this.templateId});

  @override
  ConsumerState<ScreenCbtAssessment> createState() =>
      _ScreenCbtAssessmentState();
}

class _ScreenCbtAssessmentState extends ConsumerState<ScreenCbtAssessment> {
  Timer? _timer;
  int _secondsRemaining = 600; // 10 minutes mock, replace with actual if exists

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late PageController _pageController;

  // Local state for the current question's selected option
  String? _localSelectedOptionId;
  DateTime _lastInteractionTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    _pageController =
        PageController(initialPage: ref.read(currentQuestionIndexProvider));
    _lastInteractionTime = DateTime.now();
    _startTimer();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final quizNotifier = ref.read(quizSessionProvider.notifier);
      final restored = await quizNotifier.tryRestoreLocalSession(ref);

      if (!mounted) return;
      var quizSession = ref.read(quizSessionProvider).value;

      if (!restored || quizSession == null || quizSession.questions.isEmpty) {
        final examId = ref.read(currentExamIdProvider);
        if (examId != null) {
          if (widget.templateId != null) {
            await quizNotifier.startQuiz(examId: examId, templateId: widget.templateId);
          } else {
            await quizNotifier.startQuiz(examId: examId);
          }
        } else {
          await quizNotifier.startStaticCbtSimulation();
        }

        if (!mounted) return;
        quizSession = ref.read(quizSessionProvider).value;

        if (quizSession != null && quizSession.questions.isNotEmpty) {
          _initializeTimer(quizSession);
          debugPrint('📝 STARTING SESSION ID: ${quizSession.id}');
          final firstQuestionId = quizSession.questions.first.id;
          ref.read(visitedQuestionsProvider.notifier).update((state) {
            return {...state, firstQuestionId};
          });
          _syncLocalOptionWithState(firstQuestionId, quizSession);
          _saveCbtState();
        }
      } else {
        // Successfully restored
        _initializeTimer(quizSession);
        debugPrint('📝 RESTORED SESSION ID: ${quizSession.id}');
        final index = ref.read(currentQuestionIndexProvider);
        if (index < quizSession.questions.length) {
          if (_pageController.hasClients) {
            _pageController.jumpToPage(index);
          }
          _syncLocalOptionWithState(
              quizSession.questions[index].id, quizSession);
        }
      }
    });
  }

  void _saveCbtState() {
    StorageService.saveCbtState(
      ref.read(visitedQuestionsProvider).toList(),
      ref.read(markedForReviewProvider).toList(),
      ref.read(currentQuestionIndexProvider),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      final quizSessionAsync = ref.read(quizSessionProvider);
      final session = quizSessionAsync.value;
      if (session == null) return;

      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
        _handleTimeUp();
      }
    });
  }

  void _initializeTimer(QuizSession session) {
    if (session.expiresAt != null) {
      final remaining = session.expiresAt!.difference(DateTime.now()).inSeconds;
      setState(() {
        _secondsRemaining = remaining > 0 ? remaining : 0;
      });
    } else {
      final totalLimit = session.durationSeconds ?? 600;
      final timeTaken = session.timeTakenSeconds ?? 
                        session.answers.fold<int>(0, (sum, a) => sum + (a.timeSpent ?? 0));
      
      // We only want to use timeTaken explicitly, because subtracting DateTime.now() from startTime 
      // will cause the timer to jump to 0 if the user left the app for a while.
      final remaining = (totalLimit - timeTaken).toInt();
      setState(() {
        _secondsRemaining = remaining > 0 ? remaining : 0;
      });
    }
  }

  Future<void> _handleTimeUp() async {
    CustomLoadingOverlay.show(context, message: 'Time Up! Submitting exam...');
    await _completeTest();
    if (mounted) {
      CustomLoadingOverlay.hide(context);
    }
  }

  String get _timerText {
    final hours = (_secondsRemaining / 3600).floor().toString().padLeft(2, '0');
    final minutes =
        ((_secondsRemaining % 3600) / 60).floor().toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  void _syncLocalOptionWithState(String questionId, QuizSession session) {
    final existingAnswer =
        session.answers.where((a) => a.questionId == questionId).lastOrNull;

    setState(() {
      _localSelectedOptionId = existingAnswer?.selectedOption;
    });
  }

  void _handleOptionSelect(String optionId) {
    setState(() {
      _localSelectedOptionId = optionId;
    });
    // In actual CBT, you may cache, but saving strictly happens on "Save & Next"
    // Option is tracked locally but not submitted to state/backend yet.
  }

  void _markVisited(String questionId) {
    ref.read(visitedQuestionsProvider.notifier).update((state) {
      return {...state, questionId};
    });
    _saveCbtState();
  }

  Future<void> _goToQuestion(int index, QuizSession session) async {
    if (index >= 0 && index < session.questions.length) {
      final prevIndex = ref.read(currentQuestionIndexProvider);
      final fromQuestion = session.questions[prevIndex];
      final toQuestion = session.questions[index];

      final now = DateTime.now();
      final delta = now.difference(_lastInteractionTime).inSeconds;
      _lastInteractionTime = now;

      // Sync progress to backend before navigating away
      final response =
          await ref.read(quizSessionProvider.notifier).navigateToQuestion(
                fromQuestionId: fromQuestion.id,
                toQuestionId: toQuestion.id,
                selectedOption: _localSelectedOptionId,
                markedForReview:
                    ref.read(markedForReviewProvider).contains(fromQuestion.id),
                timeDeltaSeconds: delta,
              );

      if (!mounted) return;

      // If backend auto-submitted (e.g. timeout), transition to result screen
      if (response != null && response['data']?['autoSubmitted'] == true) {
        if (mounted) _completeTest();
        return;
      }

      ref.read(currentQuestionIndexProvider.notifier).state = index;
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
      _markVisited(toQuestion.id);
      _syncLocalOptionWithState(toQuestion.id, session);
      _saveCbtState();
    }
  }

  void _saveAndNext(QuizSession session, int currentIndex) {
    final currentQuestion = session.questions[currentIndex];
    if (_localSelectedOptionId != null) {
      ref.read(quizSessionProvider.notifier).submitAnswer(
            questionId: currentQuestion.id,
            answer: _localSelectedOptionId!,
            timeSpent: 1,
          );
      // If this question was previously marked for review but the user has
      // now answered it and pressed "Save & Next", remove the review mark
      // so it shows as green (answered) in the palette and counts as answered.
      final marked = ref.read(markedForReviewProvider);
      if (marked.contains(currentQuestion.id)) {
        ref.read(markedForReviewProvider.notifier).update((state) {
          final newState = Set<String>.from(state);
          newState.remove(currentQuestion.id);
          return newState;
        });
        _saveCbtState();
      }
    }
    _goToQuestion(currentIndex + 1, session);
  }

  void _clearResponse(QuizSession session, int currentIndex) {
    setState(() {
      _localSelectedOptionId = null;
    });
    final currentQuestion = session.questions[currentIndex];
    ref.read(quizSessionProvider.notifier).clearAnswer(currentQuestion.id);
  }

  Future<void> _markForReview(QuizSession session, int currentIndex) async {
    final currentQuestion = session.questions[currentIndex];
    ref.read(markedForReviewProvider.notifier).update((state) {
      final newState = Set<String>.from(state);
      if (newState.contains(currentQuestion.id)) {
        newState.remove(currentQuestion.id);
      } else {
        newState.add(currentQuestion.id);
      }
      return newState;
    });
    _saveCbtState();
    
    if (_localSelectedOptionId != null) {
      ref.read(quizSessionProvider.notifier).submitAnswer(
            questionId: currentQuestion.id,
            answer: _localSelectedOptionId!,
            timeSpent: 1,
          );
    }
    
    // Jump to next
    await _goToQuestion(currentIndex + 1, session);
  }

  Future<bool> _onWillPop() async {
    // Invalidate history so this attempt immediately shows as "IN PROGRESS".
    ref.invalidate(quizHistoryProvider);
    ref.invalidate(dashboardStatsProvider); // Also refresh dashboard recent activity
    return true;
  }

  void _showSubmitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Submit Test'),
        content: const Text('Are you sure you want to submit your test?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (context.mounted) Navigator.pop(context);
              _completeTest();
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  Future<void> _completeTest() async {
    final currentIndex = ref.read(currentQuestionIndexProvider);
    final quizAsync = ref.read(quizSessionProvider);
    final preSubmitSession = quizAsync.value;

    if (preSubmitSession != null) {
      final currentQuestion = preSubmitSession.questions[currentIndex];
      final now = DateTime.now();
      final timeDelta = now.difference(_lastInteractionTime).inSeconds;

      if (_localSelectedOptionId != null) {
        ref.read(quizSessionProvider.notifier).submitAnswer(
              questionId: currentQuestion.id,
              answer: _localSelectedOptionId!,
              timeSpent: timeDelta,
            );
      }

      // Persist final answer + time for the last question before submission.
      // toQuestionId is null here; the provider will use fromQuestionId as fallback.
      await ref.read(quizSessionProvider.notifier).navigateToQuestion(
            fromQuestionId: currentQuestion.id,
            toQuestionId: null,
            selectedOption: _localSelectedOptionId,
            markedForReview:
                ref.read(markedForReviewProvider).contains(currentQuestion.id),
            timeDeltaSeconds: timeDelta,
          );

      if (!mounted) return;
    }

    if (!mounted) return;

    // completeQuiz() always returns a session now (with local fallback on error).
    // Double-fallback: if it still returns null, use the pre-submit session.
    QuizSession? completedSession;
    try {
      completedSession =
          await ref.read(quizSessionProvider.notifier).completeQuiz();
    } catch (e) {
      debugPrint('⚠️ completeQuiz threw unexpectedly: $e');
    }

    if (!mounted) return;

    if (completedSession == null) {
      // If we couldn't submit/evaluate, pre-submit CBT sessions may be
      // sanitized (no correct answers from backend). Avoid showing a 0%
      // result that looks real.
      if (!mounted) return;
      HapticHelper.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quiz failed to submit. Please restart and try again.'),
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        CupertinoPageRoute(builder: (_) => const Screen18Dashboard()),
        (route) => false,
      );
      return;
    }

    if (!context.mounted || completedSession == null) return;

    final totalTime = completedSession.durationSecondsValue;
    
    final questionResults = _buildQuestionResults(completedSession);

    int correctCount = 0;
    int incorrectCount = 0;
    int skippedCount = 0;

    for (var q in questionResults) {
      if (q.isSkipped) {
        skippedCount++;
      } else if (q.isCorrect) {
        correctCount++;
      } else {
        incorrectCount++;
      }
    }

    Navigator.pushReplacement(
      context,
      CupertinoPageRoute(
        builder: (context) => ScreenQuizReview(
          totalTime: totalTime,
          correctAnswers: correctCount,
          incorrectAnswers: incorrectCount,
          skippedAnswers: skippedCount,
          questions: questionResults,
        ),
      ),
    );
  }

  List<QuestionResult> _buildQuestionResults(QuizSession session) {
    // We use the same matching logic as in ScreenStats to ensure consistency
    // but keep it here for strict typing of QuestionResult
    final serverPerQ = {for (var pq in session.perQuestion) pq.questionId: pq};

    return session.questions.map((question) {
      final serverQ = serverPerQ[question.id];
      final userAnswer = session.answers.firstWhere(
        (a) => a.questionId == question.id,
        orElse: () => SubmittedAnswer(questionId: question.id),
      );

      String correctOpt = (serverQ?.correctOption ?? question.correctAnswer);
      String? selectedOpt =
          serverQ?.selectedOption ?? userAnswer.selectedOption;

      // A question is only skipped if it has no answer.
      // If the user marked it for review BUT also selected an answer,
      // it counts as answered (green), not skipped.
      final isSkipped = selectedOpt == null;

      // Backend may return option TEXT instead of A/B/C/D keys.
      if (selectedOpt != null &&
          !question.options.any((o) => o.key == selectedOpt) &&
          question.options.any((o) => o.text == selectedOpt)) {
        selectedOpt =
            question.options.firstWhere((o) => o.text == selectedOpt).key;
      }
      if (!question.options.any((o) => o.key == correctOpt) &&
          question.options.any((o) => o.text == correctOpt)) {
        correctOpt =
            question.options.firstWhere((o) => o.text == correctOpt).key;
      }

      bool isCorrect = false;
      if (!isSkipped && selectedOpt != null) {
        isCorrect = (selectedOpt == correctOpt);
      }

      return QuestionResult(
        id: question.id,
        text: question.content,
        correctOptionId: correctOpt,
        selectedOptionId: selectedOpt,
        isCorrect: isCorrect,
        isSkipped: isSkipped,
        isSaved: selectedOpt != null,
        explanation: serverQ?.explanation ??
            question.explanation ??
            'No explanation available',
        options: question.options
            .map((opt) => QuestionOption(id: opt.key, text: opt.text))
            .toList(),
        category: question.metadata.category,
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final quizSessionAsync = ref.watch(quizSessionProvider);
    final currentIndex = ref.watch(currentQuestionIndexProvider);

    return WillPopScope(
      onWillPop: _onWillPop,
      child: quizSessionAsync.when(
        data: (session) {
          if (session == null || session.questions.isEmpty) {
            return const Scaffold(
                body: Center(child: Text('No active quiz session')));
          }

          // Listener to sync PageController when navigating via Drawer palette
          ref.listen<int>(currentQuestionIndexProvider, (prev, next) {
            if (_pageController.hasClients &&
                _pageController.page?.round() != next) {
              _pageController.jumpToPage(next);
              final nextQuestion = session.questions[next];
              _markVisited(nextQuestion.id);
              _syncLocalOptionWithState(nextQuestion.id, session);
            }
          });

          return Scaffold(
            key: _scaffoldKey,
            backgroundColor: Colors.white,
            endDrawer: Container(
              margin: EdgeInsets.only(
                top: kToolbarHeight + MediaQuery.of(context).padding.top,
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
                child: Drawer(
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                    ),
                  ),
                  child: QuestionPalettePanel(
                    sectionName: session.questions[currentIndex].metadata.category,
                    onQuestionSelected: () {
                      Navigator.pop(context); // Close drawer
                    },
                  ),
                ),
              ),
            ),
            appBar: _buildAppBar(session, currentIndex),
            body: Stack(
              children: [
                // Global background
                Container(
                  color: const Color(0xFFF8FAFC),
                ),
                LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 800;
                final questionArea = Column(
                  children: [
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        physics:
                            const NeverScrollableScrollPhysics(), // Disable swipe jumping
                        itemCount: session.questions.length,
                        itemBuilder: (context, index) {
                          final currentQuestion = session.questions[index];
                          return Column(
                            children: [
                              FadeInDown(
                                duration: const Duration(milliseconds: 400),
                                child: _buildQuestionHeader(index, currentQuestion),
                              ),
                              Expanded(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      FadeIn(
                                        duration: const Duration(milliseconds: 600),
                                        child: Text(
                                          currentQuestion.content,
                                          style: GoogleFonts.poppins(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black87,
                                            height: 1.6,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 32),
                                      ...currentQuestion.options.asMap().entries.map((entry) =>
                                          FadeInUp(
                                            duration: const Duration(milliseconds: 400),
                                            delay: Duration(milliseconds: 100 * entry.key),
                                            child: _buildRadioOption(
                                                entry.value, session, index),
                                          )),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    _buildBottomActionBar(session, currentIndex),
                  ],
                );

                if (isWide) {
                  return Row(
                    children: [
                      Expanded(child: questionArea),
                      Container(
                        width: 320,
                        decoration: BoxDecoration(
                          border: Border(
                              left: BorderSide(color: Colors.grey.shade300)),
                        ),
                        child: QuestionPalettePanel(
                          sectionName:
                              session.questions[currentIndex].metadata.category,
                          onQuestionSelected: () {}, // No drawer to close
                        ),
                      ),
                    ],
                  );
                }

                return questionArea;
              },
            ),
          ],
        ),
      );
        },
        loading: () => Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Loading your assessment...',
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
        error: (e, _) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load assessment',
                    style: GoogleFonts.poppins(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    e.toString().contains('429') || e.toString().contains('ATTEMPT_DAILY_LIMIT_REACHED')
                      ? 'Daily limit reached (1 per day).' 
                      : (e.toString().contains('This session is still in progress')
                          ? 'This session is already in progress. Please check your history.'
                          : e.toString().replaceAll('Exception:', '')),
                    textAlign: TextAlign.center,
                    style:
                        GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      final examId = ref.read(currentExamIdProvider);
                      if (examId != null) {
                        if (widget.title == 'Daily Quiz') {
                          ref
                              .read(quizSessionProvider.notifier)
                              .startDailyQuiz(examId: examId);
                        } else if (widget.templateId != null) {
                          ref
                              .read(quizSessionProvider.notifier)
                              .startQuiz(examId: examId, templateId: widget.templateId, questionCount: widget.templateId == '69ab8b4165c494ac914a2c39' ? 10 : null);
                        } else {
                          ref
                              .read(quizSessionProvider.notifier)
                              .startQuiz(examId: examId);
                        }
                      } else {
                        ref
                            .read(quizSessionProvider.notifier)
                            .startStaticCbtSimulation();
                      }
                    },
                    child: const Text('Try Again'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Go Back'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(QuizSession session, int currentIndex) {
    final currentQuestionId = session.questions[currentIndex].id;

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.black87),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => _onWillPop().then((shouldPop) {
          if (shouldPop && context.mounted) {
            Navigator.pop(context);
          }
        }),
      ),
      title: Text(
        widget.title,
        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 16, fontWeight: FontWeight.w600),
      ),
      actions: [
        Consumer(
          builder: (context, ref, child) {
            final bookmarkState =
                ref.watch(bookmarkStatusProvider(currentQuestionId));
            final isBookmarked = bookmarkState.value ?? false;

            return IconButton(
              icon: Icon(
                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                color: isBookmarked ? AppColors.primary : Colors.black54,
              ),
              tooltip: isBookmarked ? 'Remove Bookmark' : 'Bookmark Question',
              onPressed: () {
                ref
                    .read(bookmarkStatusProvider(currentQuestionId).notifier)
                    .toggle();
              },
            );
          },
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_outlined, color: Color(0xFFEF4444), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    _timerText,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFFEF4444),
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.grid_view_rounded, color: Colors.black54),
          onPressed: () {
            _scaffoldKey.currentState?.openEndDrawer();
          },
        ),
      ],
    );
  }

  Widget _buildQuestionHeader(int index, Question question) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            offset: const Offset(0, 2),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                'Question ${index + 1}',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Single Choice',
                  style: GoogleFonts.poppins(
                    color: Colors.blue.shade700,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption(
      dynamic option, QuizSession session, int questionIndex) {
    final String optionId = option.key;
    final currentIndex = ref.read(currentQuestionIndexProvider);
    final String? answerId = (currentIndex == questionIndex)
        ? _localSelectedOptionId
        : session.answers
            .where((a) => a.questionId == session.questions[questionIndex].id)
            .lastOrNull
            ?.selectedOption;

    final bool isSelected = answerId == optionId;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () {
          if (currentIndex == questionIndex) {
            _handleOptionSelect(optionId);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFE3F2FD) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isSelected ? const Color(0xFF1E88E5) : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              if (!isSelected)
                BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  offset: const Offset(0, 2),
                  blurRadius: 4,
                ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2, right: 16),
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color:
                      isSelected ? const Color(0xFF1E88E5) : Colors.transparent,
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF1E88E5)
                        : Colors.grey.shade400,
                    width: 2,
                  ),
                ),
                child: isSelected
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              Expanded(
                child: Text(
                  option.text as String,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    color:
                        isSelected ? const Color(0xFF1976D2) : Colors.black87,
                    fontWeight:
                        isSelected ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(QuizSession session, int currentIndex) {
    final isLast = currentIndex == session.questions.length - 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -4),
            blurRadius: 12,
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: BouncingWrapper(
                    child: OutlinedButton(
                      onPressed: () => _markForReview(session, currentIndex),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: const BorderSide(color: Color(0xFF8B5CF6)),
                        backgroundColor: const Color(0xFF8B5CF6).withOpacity(0.05),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Mark/Review',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                            color: const Color(0xFF8B5CF6),
                            fontWeight: FontWeight.w600,
                            fontSize: 13),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: BouncingWrapper(
                    child: TextButton(
                      onPressed: () => _clearResponse(session, currentIndex),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        'Clear Answer',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                            fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  flex: 2,
                  child: BouncingWrapper(
                    child: ElevatedButton(
                      onPressed: isLast
                          ? null
                          : () => _saveAndNext(session, currentIndex),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        disabledBackgroundColor: Colors.grey.shade300,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: Text(
                        'Save & Next',
                        style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14),
                      ),
                    ),
                  ),
                ),
                if (isLast) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 1,
                    child: BouncingWrapper(
                      child: ElevatedButton(
                        onPressed: _showSubmitConfirmation,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: Text(
                          'Submit Test',
                          style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
