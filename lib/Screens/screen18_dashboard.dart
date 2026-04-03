import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.darkBackground : Colors.white;
    final navBg = isDark ? const Color(0xFF1E293B) : AppColors.primary;

    return Scaffold(
      backgroundColor: bgColor,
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
      bottomNavigationBar: CurvedNavigationBar(
        index: selectedIndex,
        height: 60,
        backgroundColor: bgColor,
        color: navBg,
        buttonBackgroundColor: navBg,
        animationDuration: const Duration(milliseconds: 300),
        animationCurve: Curves.easeOutCubic,
        items: const [
          Icon(Icons.home_rounded, size: 28, color: Colors.white),
          Icon(Icons.bar_chart_rounded, size: 28, color: Colors.white),
          Icon(Icons.chat_bubble_rounded, size: 28, color: Colors.white),
          Icon(Icons.menu_book_rounded, size: 28, color: Colors.white),
          Icon(Icons.sticky_note_2_rounded, size: 28, color: Colors.white),
          Icon(Icons.settings_rounded, size: 28, color: Colors.white),
        ],
        onTap: (index) {
          HapticHelper.selectionClick();
          ref.read(navigationProvider.notifier).setIndex(index);
        },
      ),
    );
  }
}
