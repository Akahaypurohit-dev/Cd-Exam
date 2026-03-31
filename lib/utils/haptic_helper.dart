import 'package:flutter/services.dart';

/// Helper class for triggering haptic feedback consistently throughout the app.
class HapticHelper {
  /// Trigger a light impact feedback - ideal for button presses and icon taps.
  static Future<void> lightImpact() async {
    await HapticFeedback.lightImpact();
  }

  /// Trigger a medium impact feedback - ideal for significant actions or success.
  static Future<void> mediumImpact() async {
    await HapticFeedback.mediumImpact();
  }

  /// Trigger a heavy impact feedback - ideal for errors or critical warnings.
  static Future<void> heavyImpact() async {
    await HapticFeedback.heavyImpact();
  }

  /// Trigger a selection change feedback - ideal for radio buttons or toggle changes.
  static Future<void> selectionClick() async {
    await HapticFeedback.selectionClick();
  }

  /// Trigger a success notification feedback.
  static Future<void> success() async {
    // Note: This often requires platform-specific haptic implementations for more complex patterns, 
    // but on Flutter, we typically use heavy or multiple impacts.
    await HapticFeedback.vibrate();
  }
}

