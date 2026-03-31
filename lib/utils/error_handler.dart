import 'package:flutter/material.dart';
import '../widgets/error_illustration.dart';
import '../utils/haptic_helper.dart';

class ErrorHandler {
  static void show(BuildContext context, dynamic error, {String title = 'Oops!', VoidCallback? onRetry}) {
    HapticHelper.mediumImpact();
    final errorMessage = error.toString().replaceAll('Exception: ', '');
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorIllustration(
                type: IllustrationType.error,
                title: title,
                message: errorMessage,
                onRetry: onRetry ?? () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  static void showOffline(BuildContext context) {
    HapticHelper.mediumImpact();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorIllustration(
                type: IllustrationType.noInternet,
                title: 'No Connection',
                message: 'It looks like you are offline. Please check your internet connection and try again.',
                onRetry: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  static void showEmpty(BuildContext context, {String title = 'Nothing Here', String message = 'There are no items to display yet.', VoidCallback? onRetry}) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ErrorIllustration(
                type: IllustrationType.empty,
                title: title,
                message: message,
                onRetry: onRetry ?? () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

