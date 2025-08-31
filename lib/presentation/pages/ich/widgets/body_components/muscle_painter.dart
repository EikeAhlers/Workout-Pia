import 'package:flutter/material.dart';
import 'dart:ui' as ui;

/// Custom painter for muscle groups with optimized rendering
class MusclePainter extends CustomPainter {
  final Path path;
  final LinearGradient gradient;
  final Color shadowColor;
  final double glowIntensity;
  final double strokeWidth;
  final bool isHovered;
  final double hoverIntensity;
  final bool isDarkMode;

  // Cache for expensive operations
  Paint? _fillPaint;
  Paint? _glowPaint;
  Paint? _strokePaint;
  Paint? _hoverGlowPaint;
  Paint? _highlightPaint;

  MusclePainter({
    required this.path,
    required this.gradient,
    required this.shadowColor,
    required this.glowIntensity,
    required this.strokeWidth,
    required this.isHovered,
    required this.hoverIntensity,
    this.isDarkMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Create gradient paint with caching
    _fillPaint ??= Paint()
      ..shader =
          gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    // Create glow effect with adjusted intensity for dark mode
    _glowPaint ??= Paint()
      ..color = shadowColor.withValues(
          alpha: isDarkMode ? shadowColor.a * 0.7 : shadowColor.a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = glowIntensity
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, glowIntensity / 2);

    // Create stroke paint with adjusted color for dark mode
    _strokePaint ??= Paint()
      ..color = gradient.colors.first.withValues(
          alpha: isDarkMode ? 0.6 : 0.8) // Reduced opacity in dark mode
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Create hover glow effect with adjusted intensity for dark mode
    if (isHovered && _hoverGlowPaint == null) {
      _hoverGlowPaint = Paint()
        ..color = (isDarkMode ? Colors.white : Colors.white)
            .withValues(alpha: 0.3 * hoverIntensity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * hoverIntensity
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
    }

    // Draw hover glow effect if needed
    if (isHovered && _hoverGlowPaint != null) {
      canvas.drawPath(path, _hoverGlowPaint!);
    }

    // Draw glow effect
    if (glowIntensity > 0) {
      canvas.drawPath(path, _glowPaint!);
    }

    // Draw main muscle shape
    canvas.drawPath(path, _fillPaint!);

    // Draw stroke
    canvas.drawPath(path, _strokePaint!);

    // Add inner highlight for depth with adjusted intensity for dark mode
    _highlightPaint ??= Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(size.width * 0.3, size.height * 0.3),
        [
          (isDarkMode ? Colors.white : Colors.white)
              .withValues(alpha: isDarkMode ? 0.1 : 0.2),
          Colors.transparent,
        ],
      )
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, _highlightPaint!);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is! MusclePainter ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.glowIntensity != glowIntensity ||
        oldDelegate.isHovered != isHovered ||
        oldDelegate.hoverIntensity != hoverIntensity ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
