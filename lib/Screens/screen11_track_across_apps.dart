import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class Screen11TrackAcrossApps extends StatefulWidget {
  const Screen11TrackAcrossApps({super.key});

  @override
  State<Screen11TrackAcrossApps> createState() => _Screen11TrackAcrossAppsState();
}

class _Screen11TrackAcrossAppsState extends State<Screen11TrackAcrossApps> {
  @override
  void initState() {
    super.initState();
    // Request notification permission after a slight delay to allow screen transition to finish
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestNotificationPermission();
    });
  }

  Future<void> _requestNotificationPermission() async {
    // Wait 800ms for PageView animation to settle
    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) {
      await Permission.notification.request();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 24),
          // Title
          Text(
            'Track Across Other Apps',
            textAlign: TextAlign.center,
            style: AppTextStyles.h1.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          // Subtitle
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(
              'We use this solely to understand how you found us and to tailor your experience. No other information is collected.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 48),

          // Illustration Placeholder
          Container(
            height: 300,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.primaryLight.withOpacity(0.4), // Light blue tint
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.insert_chart_outlined,
                  size: 80,
                  color: AppColors.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  'Illustration Area',
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.primary.withOpacity(0.5),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '(Add your asset here)',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
