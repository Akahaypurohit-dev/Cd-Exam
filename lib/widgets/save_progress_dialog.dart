import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cd_exam/config/app_colors.dart';
import 'package:cd_exam/services/auth_service.dart';

class SaveProgressDialog {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _SaveProgressSheet(),
    );
  }
}

class _SaveProgressSheet extends StatefulWidget {
  const _SaveProgressSheet();

  @override
  State<_SaveProgressSheet> createState() => _SaveProgressSheetState();
}

class _SaveProgressSheetState extends State<_SaveProgressSheet> {
  bool _isLoading = false;

  Future<void> _handleLinkGoogle() async {
    setState(() => _isLoading = true);
    try {
      final result = await AuthService.linkWithGoogle();
      if (mounted) {
        if (result != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account linked successfully!', style: GoogleFonts.poppins()),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to link account: ${e.toString().replaceAll('Exception: ', '')}', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _handleLinkApple() async {
    setState(() => _isLoading = true);
    try {
      final result = await AuthService.linkWithApple();
      if (mounted) {
        if (result != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Account linked successfully!', style: GoogleFonts.poppins()),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context, true);
        } else {
          setState(() => _isLoading = false);
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to link account: ${e.toString().replaceAll('Exception: ', '')}', style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 32.h + MediaQuery.of(context).padding.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 24.h),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          
          // Icon
          Container(
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.cloud_upload_outlined, size: 32.w, color: AppColors.primary),
          ),
          SizedBox(height: 20.h),
          
          Text(
            'Save Your Progress!',
            style: GoogleFonts.poppins(
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.darkTextPrimary : AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            'You are currently using a temporary account. Link your account with Google or Apple to permanently back up your quizzes, bookmarks, and statistics.',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          SizedBox(height: 32.h),

          if (_isLoading)
            const CircularProgressIndicator()
          else ...[
            _buildSocialButton(
              context: context,
              imagePath: 'assets/images/google.png',
              text: 'Continue with Google',
              color: Colors.white,
              textColor: Colors.black87,
              hasBorder: true,
              onTap: _handleLinkGoogle,
            ),
            SizedBox(height: 16.h),
            _buildSocialButton(
              context: context,
              icon: Icons.apple,
              text: 'Continue with Apple',
              color: isDark ? Colors.white : Colors.black,
              textColor: isDark ? Colors.black : Colors.white,
              onTap: _handleLinkApple,
            ),
            SizedBox(height: 16.h),
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                'Maybe Later',
                style: GoogleFonts.poppins(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required BuildContext context,
    IconData? icon,
    String? imagePath,
    required String text,
    required Color color,
    Color textColor = Colors.white,
    bool hasBorder = false,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16.r),
          border: hasBorder ? Border.all(color: Colors.grey.withOpacity(0.3)) : null,
          boxShadow: [
            BoxShadow(
              color: hasBorder ? Colors.transparent : color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (imagePath != null)
              Image.asset(imagePath, height: 26.sp, width: 26.sp)
            else if (icon != null)
              Icon(icon, color: textColor, size: 28.sp),
            SizedBox(width: 12.w),
            Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

