import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../config/app_colors.dart';

enum IllustrationType {
  error,
  noInternet,
  empty,
  success,
  nothingFound
}

class ErrorIllustration extends StatelessWidget {
  final IllustrationType type;
  final String? title;
  final String? message;
  final VoidCallback? onRetry;
  final String? buttonText;

  const ErrorIllustration({
    super.key,
    required this.type,
    this.title,
    this.message,
    this.onRetry,
    this.buttonText,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 40.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildIllustration(),
            SizedBox(height: 32.h),
            Text(
              title ?? _getDefaultTitle(),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.darkTextPrimary 
                    : AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              message ?? _getDefaultMessage(),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Theme.of(context).brightness == Brightness.dark 
                    ? AppColors.darkTextSecondary 
                    : AppColors.textSecondary,
                height: 1.5,
              ),
            ),
            if (onRetry != null) ...[
              SizedBox(height: 32.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onRetry,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                  ),
                  child: Text(
                    buttonText ?? 'Try Again',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIllustration() {
    // Note: These should ideally be Lottie or SVG files. 
    // Since we don't have local assets yet, we'll use themed Icons in a beautiful container as a placeholder 
    // that can be easily expanded later.
    IconData icon;
    Color color;

    switch (type) {
      case IllustrationType.error:
        icon = Icons.error_outline_rounded;
        color = AppColors.accentRed;
        break;
      case IllustrationType.noInternet:
        icon = Icons.wifi_off_rounded;
        color = Colors.blueGrey;
        break;
      case IllustrationType.empty:
        icon = Icons.inbox_rounded;
        color = Colors.grey;
        break;
      case IllustrationType.success:
        icon = Icons.check_circle_outline_rounded;
        color = AppColors.accentGreen;
        break;
      case IllustrationType.nothingFound:
        icon = Icons.search_off_rounded;
        color = Colors.orange;
        break;
    }

    return Container(
      width: 120.w,
      height: 120.w,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        size: 60.w,
        color: color,
      ),
    );
  }

  String _getDefaultTitle() {
    switch (type) {
      case IllustrationType.error: return 'Oops! Something went wrong';
      case IllustrationType.noInternet: return 'No Connection';
      case IllustrationType.empty: return 'Nothing Here Yet';
      case IllustrationType.success: return 'Success!';
      case IllustrationType.nothingFound: return 'No Results Found';
    }
  }

  String _getDefaultMessage() {
    switch (type) {
      case IllustrationType.error: return 'An unexpected error occurred. Please try again later.';
      case IllustrationType.noInternet: return 'It looks like you\'re offline. Please check your internet connection.';
      case IllustrationType.empty: return 'This space is currently empty. Start exploring to fill it up!';
      case IllustrationType.success: return 'The operation was completed successfully.';
      case IllustrationType.nothingFound: return 'We couldn\'t find what you were looking for. Try a different term.';
    }
  }
}

