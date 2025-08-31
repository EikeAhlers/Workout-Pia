import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppTextStyles {
  // Large display text - for greetings and main headings
  static const displayLarge = TextStyle(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    fontFamily: 'NotoSansKR',
    height: 1.2,
    letterSpacing: -0.5,
  );

  // Big numbers - for key metrics like streak
  static const displayMedium = TextStyle(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: AppColors.primary,
    fontFamily: 'NotoSansKR',
    height: 1.0,
  );

  // Section headings
  static const headline1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: AppColors.textPrimary,
    fontFamily: 'NotoSansKR',
    height: 1.3,
  );

  static const headline2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: 'NotoSansKR',
    height: 1.3,
  );

  static const headline3 = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: 'NotoSansKR',
    height: 1.4,
  );

  static const headline4 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    fontFamily: 'NotoSansKR',
    height: 1.4,
  );

  // Body text
  static const body1 = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: AppColors.textPrimary,
    fontFamily: 'NotoSansKR',
    height: 1.5,
  );

  static const body2 = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: AppColors.textSecondary,
    fontFamily: 'NotoSansKR',
    height: 1.5,
  );

  // Small text
  static const caption = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textTertiary,
    fontFamily: 'NotoSansKR',
    height: 1.4,
    letterSpacing: 0.3,
  );

  // Button text
  static const button = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
    fontFamily: 'NotoSansKR',
    letterSpacing: 0.2,
  );

  // Large button text
  static const buttonLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
    fontFamily: 'NotoSansKR',
    letterSpacing: 0.2,
  );
}
