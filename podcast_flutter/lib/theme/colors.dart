import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primaryBlue = Color(0xFF3B82F6);
  static const Color primary = primaryBlue;

  // Slate Color Palette
  static const Color slate900 = Color(0xFF0F172A); // Background dark
  static const Color slate800 = Color(0xFF1E293B); // Surface/cards
  static const Color slate700 = Color(0xFF334155); // Borders
  static const Color slate400 = Color(0xFF94A3B8); // Secondary text
  static const Color slate100 = Color(0xFFF1F5F9); // Light text

  // Semantic Colors
  static const Color background = slate900;
  static const Color surface = slate800;
  static const Color border = slate700;
  static const Color textPrimary = slate100;
  static const Color textSecondary = slate400;
  static const Color textTertiary = Color(0xFF64748B);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color info = primaryBlue;
}
