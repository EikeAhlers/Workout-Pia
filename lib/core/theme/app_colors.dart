import 'package:flutter/material.dart';

class AppColors {
  // Modern color scheme - clean and professional
  static const primary = Color(0xFF00D4AA); // Vibrant mint green (main accent)
  static const primaryLight = Color(0xFF4DFFCD); // Light mint
  static const primaryDark = Color(0xFF00A085); // Dark mint

  // Neutral colors - clean and modern
  static const background = Color(0xFFFFFFFF); // Pure white background
  static const surface = Color(0xFFFFFFFF); // Pure white cards
  static const surfaceElevated =
      Color(0xFFFAFAFA); // Slightly off-white for elevation
  static const surfaceVariant = Color(0xFFF8F9FA); // Very light gray

  // Text colors - strong hierarchy
  static const textPrimary = Color(0xFF1A1D29); // Almost black for headings
  static const textSecondary = Color(0xFF6B7280); // Medium gray for body
  static const textTertiary = Color(0xFF9CA3AF); // Light gray for captions

  // Status colors
  static const success = Color(0xFF10B981); // Modern green
  static const warning = Color(0xFFF59E0B); // Modern amber
  static const error = Color(0xFFEF4444); // Modern red

  // Shadow colors
  static const shadowLight = Color(0x0A000000); // 4% black for subtle shadows
  static const shadowMedium = Color(0x14000000); // 8% black for card shadows
  static const shadowStrong =
      Color(0x1F000000); // 12% black for prominent shadows

  // Legacy colors for compatibility (will be phased out)
  static const secondary = Color(0xFF00D4AA); // Same as primary
  static const accent = Color(0xFF00D4AA); // Same as primary

  // Dark mode colors
  static const darkBackground = Color(0xFF121212); // Dark background
  static const darkSurface = Color(0xFF1E1E1E); // Dark surface
  static const darkSurfaceElevated = Color(0xFF2A2A2A); // Elevated dark surface
  static const darkSurfaceVariant = Color(0xFF2D2D2D); // Dark variant surface

  // Dark text colors
  static const darkTextPrimary = Color(0xFFE0E0E0); // Light gray for headings
  static const darkTextSecondary =
      Color(0xFFB0B0B0); // Medium light gray for body
  static const darkTextTertiary = Color(0xFF808080); // Light gray for captions
}
