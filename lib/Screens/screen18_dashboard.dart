import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    final selectedIndex = ref.watch(navigationProvider);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10.r,
            offset: Offset(0, -4.h),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          HapticHelper.selectionClick();
          ref.read(navigationProvider.notifier).setIndex(index);
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).brightness == Brightness.dark 
            ? AppColors.darkBackground 
            : Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: Theme.of(context).brightness == Brightness.dark 
            ? AppColors.darkTextSecondary 
            : const Color(0xFF64748B),
        selectedLabelStyle:
            GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w500),
        unselectedLabelStyle:
            GoogleFonts.poppins(fontSize: 12.sp, fontWeight: FontWeight.w500),
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined, size: 24.w),
            activeIcon: Icon(Icons.home_filled, size: 24.w),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined, size: 24.w),
            activeIcon: Icon(Icons.analytics, size: 24.w),
            label: 'Stats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline, size: 24.w),
            activeIcon: Icon(Icons.chat_bubble, size: 24.w),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu, size: 24.w),
            activeIcon: Icon(Icons.menu, size: 24.w),
            label: 'Quiz',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sticky_note_2_outlined, size: 24.w),
            activeIcon: Icon(Icons.sticky_note_2, size: 24.w),
            label: 'Results',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings_outlined, size: 24.w),
            activeIcon: Icon(Icons.settings, size: 24.w),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
