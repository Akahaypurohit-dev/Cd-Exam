import 'package:flutter/material.dart';

class AppColors {
  // Primary
  static const Color primary = Color(0xFF0F3661);
  static const Color primaryDark = Color(0xFF0F3661);
  static const Color primaryLight = Color(0xFFFDECE5);

  // Secondary / Accents
  static const Color accentYellow = Color(0xFFFACC15);
  static const Color accentOrange = Color(0xFFB14E32); // Terracotta
  static const Color accentRed = Color(0xFFEF4444);
  static const Color accentGreen = Color(0xFF10B981);

  // Text
  static const Color textPrimary = Color(0xFF0F3661);
  static const Color textSecondary = Color(0xFF4B5563); // Gray 700
  static const Color textTertiary = Color(0xFF6B7280); // Gray 500
  static const Color textLight = Colors.white;

  // Backgrounds
  static const Color background = Colors.white;
  static const Color backgroundLight = Color(0xFFF9FAFB);
  static const Color cardBackground = Colors.white;
  static const Color surface = Color(0xFF0B162B); // Lighter Navy for cards (from version 2)

  // Borders & Dividers
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFE5E7EB);

  // Status (from version 2)
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFB74D);
  static const Color info = Color(0xFF29B6F6);

  // UI Elements (from version 2)
  static const Color inactiveElement = Colors.grey;

  // --- Dark Mode Colors ---
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color darkBackgroundLight = Color(0xFF1E293B); // Slate 800
  static const Color darkCardBackground = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155); // Slate 700
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Slate 50
  static const Color darkTextSecondary = Color(0xFFCBD5E1); // Slate 300
  static const Color darkTextTertiary = Color(0xFF94A3B8); // Slate 400

  // Gradients or Special (from version 2)
  static const LinearGradient premiumGradient = LinearGradient(
    colors: [Color(0xFF1E88E5), Color(0xFF42A5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

