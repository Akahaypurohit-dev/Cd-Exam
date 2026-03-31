import 'package:flutter/material.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cd_exam/providers/navigation_provider.dart';
import 'package:cd_exam/utils/haptic_helper.dart';

import 'screen_dashboard_home.dart';
import 'screen_stats.dart';
import 'screen_chatbot.dart';
import 'screen_quizzes.dart';
import 'screen_results.dart';
import 'screen_settings.dart';

class Screen18Dashboard extends ConsumerStatefulWidget {
  const Screen18Dashboard({super.key});

  @override
  ConsumerState<Screen18Dashboard> createState() => _Screen18DashboardState();
}

class _Screen18DashboardState extends ConsumerState<Screen18Dashboard> {
  @override
  Widget build(BuildContext context) {
    final selectedIndex = ref.watch(navigationProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: selectedIndex,
        children: const [
          ScreenDashboardHome(),
          ScreenStats(),
          ScreenChatbot(),
          ScreenQuizzes(),
          ScreenResults(),
          ScreenSettings(),
        ],
      ),
      bottomNavigationBar: _DragNavBar(
        selectedIndex: selectedIndex,
        onIndexChanged: (index) {
          HapticHelper.selectionClick();
          ref.read(navigationProvider.notifier).setIndex(index);
        },
      ),
    );
  }
}

// ─── Custom Drag-Aware Navigation Bar ────────────────────────────────────────

class _DragNavBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onIndexChanged;

  const _DragNavBar({
    required this.selectedIndex,
    required this.onIndexChanged,
  });

  @override
  State<_DragNavBar> createState() => _DragNavBarState();
}

class _DragNavBarState extends State<_DragNavBar>
    with SingleTickerProviderStateMixin {
  static const int _itemCount = 6;
  static const double _barHeight = 68.0;
  static const double _indicatorSize = 48.0;

  late AnimationController _snapController;
  late Animation<double> _snapAnimation;

  // The "live" indicator position (0.0 → 1.0 across bar width)
  double _indicatorFraction = 0.0;
  // Where we started snapping from
  double _snapFrom = 0.0;
  bool _isDragging = false;
  int _lastHoveredIndex = -1;

  @override
  void initState() {
    super.initState();
    _indicatorFraction = widget.selectedIndex / (_itemCount - 1);
    _snapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void didUpdateWidget(_DragNavBar old) {
    super.didUpdateWidget(old);
    if (old.selectedIndex != widget.selectedIndex && !_isDragging) {
      _animateToIndex(widget.selectedIndex);
    }
  }

  void _animateToIndex(int index) {
    final target = index / (_itemCount - 1);
    _snapFrom = _indicatorFraction;
    _snapAnimation = Tween<double>(begin: _snapFrom, end: target).animate(
      CurvedAnimation(parent: _snapController, curve: Curves.easeInOutSine),
    )..addListener(() {
        setState(() => _indicatorFraction = _snapAnimation.value);
      });
    _snapController.forward(from: 0);
  }

  int _fractionToIndex(double fraction) {
    return (fraction * (_itemCount - 1)).round().clamp(0, _itemCount - 1);
  }

  void _onDragUpdate(DragUpdateDetails details, double barWidth) {
    _snapController.stop();
    final rawFraction = (_indicatorFraction * barWidth + details.delta.dx) / barWidth;
    setState(() {
      _indicatorFraction = rawFraction.clamp(0.0, 1.0);
    });

    // Trigger haptic + update hovered index as finger moves over each tab
    final hoveredIndex = _fractionToIndex(_indicatorFraction);
    if (hoveredIndex != _lastHoveredIndex) {
      _lastHoveredIndex = hoveredIndex;
      HapticHelper.selectionClick();
    }
  }

  void _onDragEnd(DragEndDetails details) {
    _isDragging = false;
    final snappedIndex = _fractionToIndex(_indicatorFraction);
    widget.onIndexChanged(snappedIndex);
    _animateToIndex(snappedIndex);
  }

  void _onTap(TapUpDetails details, double barWidth) {
    final fraction = details.localPosition.dx / barWidth;
    final tappedIndex = _fractionToIndex(fraction.clamp(0.0, 1.0));
    widget.onIndexChanged(tappedIndex);
    _animateToIndex(tappedIndex);
  }

  @override
  void dispose() {
    _snapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : Colors.white;
    final navBg = isDark ? const Color(0xFF1A2A42) : AppColors.primary;
    final iconColor = Colors.white.withOpacity(0.75);
    final activeIconColor = Colors.white;

    final icons = [
      Icons.home_outlined,
      Icons.analytics_outlined,
      Icons.chat_bubble_outline,
      Icons.menu_book_outlined,
      Icons.sticky_note_2_outlined,
      Icons.settings_outlined,
    ];

    return Container(
      color: bgColor,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: _barHeight,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final barWidth = constraints.maxWidth;
              final itemWidth = barWidth / _itemCount;
              final indicatorLeft =
                  _indicatorFraction * (barWidth - _indicatorSize) +
                      (_indicatorSize / 2 - _indicatorSize / 2);

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _onTap(d, barWidth),
                onHorizontalDragStart: (_) {
                  _isDragging = true;
                  _snapController.stop();
                  _lastHoveredIndex = _fractionToIndex(_indicatorFraction);
                },
                onHorizontalDragUpdate: (d) => _onDragUpdate(d, barWidth),
                onHorizontalDragEnd: _onDragEnd,
                child: Stack(
                  children: [
                    // Background pill / bar
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CurvedBarPainter(
                          color: navBg,
                          indicatorX: indicatorLeft + _indicatorSize / 2,
                          indicatorSize: _indicatorSize,
                        ),
                      ),
                    ),

                    // Sliding indicator circle
                    AnimatedPositioned(
                      duration: Duration.zero,
                      left: indicatorLeft,
                      top: (_barHeight - _indicatorSize) / 2 - 4,
                      child: Container(
                        width: _indicatorSize,
                        height: _indicatorSize,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.22),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),

                    // Icons row
                    Row(
                      children: List.generate(_itemCount, (i) {
                        final isActive = i == _fractionToIndex(_indicatorFraction);
                        return SizedBox(
                          width: itemWidth,
                          height: _barHeight,
                          child: Center(
                            child: AnimatedScale(
                              scale: isActive ? 1.18 : 1.0,
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOut,
                              child: Icon(
                                icons[i],
                                size: 24,
                                color: isActive ? activeIconColor : iconColor,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

// ─── Curved Bar Painter ───────────────────────────────────────────────────────

class _CurvedBarPainter extends CustomPainter {
  final Color color;
  final double indicatorX;
  final double indicatorSize;

  _CurvedBarPainter({
    required this.color,
    required this.indicatorX,
    required this.indicatorSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final bumpRadius = indicatorSize * 0.62;
    final bumpDepth = 14.0;

    final path = Path();
    path.moveTo(0, bumpDepth);

    final bumpLeft = indicatorX - bumpRadius * 1.3;
    final bumpRight = indicatorX + bumpRadius * 1.3;

    // Left flat segment
    path.lineTo(bumpLeft.clamp(0.0, size.width), bumpDepth);

    // Smooth bump (cubic bezier up and over indicator)
    path.cubicTo(
      indicatorX - bumpRadius * 0.9, bumpDepth,
      indicatorX - bumpRadius * 0.5, 0,
      indicatorX, 0,
    );
    path.cubicTo(
      indicatorX + bumpRadius * 0.5, 0,
      indicatorX + bumpRadius * 0.9, bumpDepth,
      bumpRight.clamp(0.0, size.width), bumpDepth,
    );

    // Right flat segment
    path.lineTo(size.width, bumpDepth);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    // Subtle top shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.08)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(path, shadowPaint);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CurvedBarPainter old) =>
      old.indicatorX != indicatorX || old.color != color;
}
