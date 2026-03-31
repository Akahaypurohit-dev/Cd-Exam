import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_colors.dart';
import '../config/app_text_styles.dart';

class Screen11TrackAcrossApps extends StatefulWidget {
  const Screen11TrackAcrossApps({super.key});

  @override
  State<Screen11TrackAcrossApps> createState() =>
      _Screen11TrackAcrossAppsState();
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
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
          Text(
            'We use this solely to understand how you found us and to tailor your experience. No other information is collected.',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          // perfectly centered, responsive Image with ShaderMask
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 24.0),
                child: ShaderMask(
                  shaderCallback: (Rect bounds) {
                    return const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.white,
                        Colors.white,
                        Colors.transparent
                      ],
                      stops: [0.0, 0.1, 0.9, 1.0],
                    ).createShader(bounds);
                  },
                  blendMode: BlendMode.dstIn,
                  child: ShaderMask(
                    shaderCallback: (Rect bounds) {
                      return const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.white,
                          Colors.white,
                          Colors.transparent
                        ],
                        stops: [0.0, 0.1, 0.9, 1.0],
                      ).createShader(bounds);
                    },
                    blendMode: BlendMode.dstIn,
                    child: Image.asset(
                      'assets/images/m2.png',
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
