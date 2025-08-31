import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

/// Optimized body painter with simplified SVG paths for better performance
class BodyPainter extends CustomPainter {
  final bool showBack;
  final bool isMale;
  final bool isDarkMode;

  BodyPainter({
    required this.showBack,
    required this.isMale,
    this.isDarkMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..color = isDarkMode ? AppColors.darkTextTertiary : Colors.grey;

    if (showBack) {
      _drawBackOutline(canvas, size, paint);
    } else {
      _drawFrontOutline(canvas, size, paint);
    }
  }

  void _drawFrontOutline(Canvas canvas, Size size, Paint paint) {
    final path = Path();

    // Simplified front body outline
    path.moveTo(size.width * 0.3, size.height * 0.05); // Top of head
    path.lineTo(size.width * 0.3, size.height * 0.15); // Neck
    path.lineTo(size.width * 0.25, size.height * 0.2); // Left shoulder
    path.lineTo(size.width * 0.2, size.height * 0.4); // Left arm
    path.lineTo(size.width * 0.25, size.height * 0.6); // Left waist
    path.lineTo(size.width * 0.3, size.height * 0.8); // Left leg
    path.lineTo(size.width * 0.32, size.height * 0.95); // Left foot
    path.moveTo(size.width * 0.32, size.height * 0.95); // Move to right foot
    path.lineTo(size.width * 0.35, size.height * 0.8); // Right leg
    path.lineTo(size.width * 0.4, size.height * 0.6); // Right waist
    path.lineTo(size.width * 0.45, size.height * 0.4); // Right arm
    path.lineTo(size.width * 0.4, size.height * 0.2); // Right shoulder
    path.lineTo(size.width * 0.35, size.height * 0.15); // Neck
    path.lineTo(size.width * 0.35, size.height * 0.05); // Top of head

    canvas.drawPath(path, paint);
  }

  void _drawBackOutline(Canvas canvas, Size size, Paint paint) {
    final path = Path();

    // Simplified back body outline
    path.moveTo(size.width * 0.3, size.height * 0.05); // Top of head
    path.lineTo(size.width * 0.3, size.height * 0.15); // Neck
    path.lineTo(size.width * 0.25, size.height * 0.2); // Left shoulder
    path.lineTo(size.width * 0.2, size.height * 0.4); // Left arm
    path.lineTo(size.width * 0.25, size.height * 0.6); // Left waist
    path.lineTo(size.width * 0.3, size.height * 0.8); // Left leg
    path.lineTo(size.width * 0.32, size.height * 0.95); // Left foot
    path.moveTo(size.width * 0.32, size.height * 0.95); // Move to right foot
    path.lineTo(size.width * 0.35, size.height * 0.8); // Right leg
    path.lineTo(size.width * 0.4, size.height * 0.6); // Right waist
    path.lineTo(size.width * 0.45, size.height * 0.4); // Right arm
    path.lineTo(size.width * 0.4, size.height * 0.2); // Right shoulder
    path.lineTo(size.width * 0.35, size.height * 0.15); // Neck
    path.lineTo(size.width * 0.35, size.height * 0.05); // Top of head

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! BodyPainter ||
        oldDelegate.showBack != showBack ||
        oldDelegate.isMale != isMale ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
