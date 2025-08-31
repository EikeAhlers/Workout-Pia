import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:math' as math;

/// Professional gradient and lighting effects for muscle visualization
/// Provides sophisticated depth, shadows, and illumination effects
class EnhancedGradientEffects {
  /// Creates a professional gradient with depth and lighting effects
  static LinearGradient createProfessionalGradient({
    required Color baseColor,
    required int readiness,
    bool isHovered = false,
    double pulseIntensity = 0.0,
  }) {
    final adjustedIntensity = math.max(0.0, math.min(1.0, pulseIntensity));
    final hoverEffect = isHovered ? 0.15 : 0.0;

    // Calculate lighting based on readiness level
    final lightingFactor = _calculateLightingFactor(readiness);
    final shadowFactor = _calculateShadowFactor(readiness);

    // Create sophisticated color variations
    final highlight =
        _createHighlightColor(baseColor, lightingFactor + hoverEffect);
    final midtone = _createMidtoneColor(baseColor, adjustedIntensity);
    final shadow = _createShadowColor(baseColor, shadowFactor);
    final deepShadow = _createDeepShadowColor(baseColor, shadowFactor);

    return LinearGradient(
      colors: [
        highlight,
        midtone,
        baseColor,
        shadow,
        deepShadow,
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  /// Creates a radial gradient for glow effects
  static RadialGradient createGlowGradient({
    required Color glowColor,
    required double intensity,
    required double radius,
  }) {
    return RadialGradient(
      colors: [
        glowColor.withValues(alpha: intensity * 0.8),
        glowColor.withValues(alpha: intensity * 0.4),
        glowColor.withValues(alpha: intensity * 0.1),
        Colors.transparent,
      ],
      stops: const [0.0, 0.3, 0.7, 1.0],
      radius: radius,
    );
  }

  /// Creates ambient lighting gradient for background
  static RadialGradient createAmbientLighting({
    required BuildContext context,
    Color? accentColor,
  }) {
    final accent = accentColor ?? Colors.blue.withValues(alpha: 0.1);

    return RadialGradient(
      center: Alignment.center,
      radius: 1.5,
      colors: [
        accent.withValues(alpha: 0.15),
        accent.withValues(alpha: 0.08),
        accent.withValues(alpha: 0.03),
        Colors.transparent,
      ],
      stops: const [0.0, 0.4, 0.7, 1.0],
    );
  }

  /// Creates dynamic muscle state gradient
  static LinearGradient createMuscleStateGradient({
    required int readiness,
    required bool isFresh,
    required bool isRecovering,
    required bool isFatigued,
  }) {
    if (isFresh && readiness >= 90) {
      // Ultra-fresh: Vibrant teal with energy
      return const LinearGradient(
        colors: [
          Color(0xFF00F5FF), // Cyan
          Color(0xFF00E676), // Bright green
          Color(0xFF1DE9B6), // Turquoise
          Color(0xFF26A69A), // Teal
        ],
        stops: [0.0, 0.3, 0.7, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (isFresh) {
      // Fresh: Professional green gradient
      return const LinearGradient(
        colors: [
          Color(0xFF4CAF50), // Material green
          Color(0xFF66BB6A), // Light green
          Color(0xFF81C784), // Soft green
          Color(0xFF26C6DA), // Cyan accent
        ],
        stops: [0.0, 0.4, 0.7, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (isRecovering) {
      // Recovering: Warm recovery gradient
      return const LinearGradient(
        colors: [
          Color(0xFFFFC107), // Amber
          Color(0xFFFFCA28), // Light amber
          Color(0xFFFFD54F), // Pale amber
          Color(0xFFFF8F00), // Deep orange
        ],
        stops: [0.0, 0.3, 0.6, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else if (isFatigued) {
      // Fatigued: Intense recovery gradient
      return const LinearGradient(
        colors: [
          Color(0xFFF44336), // Red
          Color(0xFFE57373), // Light red
          Color(0xFFFF5722), // Deep orange
          Color(0xFFD32F2F), // Dark red
        ],
        stops: [0.0, 0.3, 0.6, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    } else {
      // Moderate: Balanced yellow-orange gradient
      return const LinearGradient(
        colors: [
          Color(0xFF8BC34A), // Light green
          Color(0xFFCDDC39), // Lime
          Color(0xFFFFEB3B), // Yellow
          Color(0xFFFF9800), // Orange
        ],
        stops: [0.0, 0.3, 0.6, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
  }

  /// Calculates lighting factor based on readiness
  static double _calculateLightingFactor(int readiness) {
    if (readiness >= 90) return 0.3; // High lighting for fresh muscles
    if (readiness >= 75) return 0.2; // Good lighting for ready muscles
    if (readiness >= 45) return 0.1; // Moderate lighting for recovering
    return 0.05; // Low lighting for fatigued
  }

  /// Calculates shadow factor based on readiness
  static double _calculateShadowFactor(int readiness) {
    if (readiness >= 90) return 0.1; // Light shadows for fresh muscles
    if (readiness >= 75) return 0.15; // Moderate shadows for ready muscles
    if (readiness >= 45) return 0.25; // Deeper shadows for recovering
    return 0.35; // Deep shadows for fatigued
  }

  /// Creates highlight color with enhanced brightness
  static Color _createHighlightColor(Color baseColor, double lightingFactor) {
    final hsl = HSLColor.fromColor(baseColor);
    return hsl
        .withLightness(math.min(1.0, hsl.lightness + lightingFactor))
        .withSaturation(math.min(1.0, hsl.saturation + lightingFactor * 0.5))
        .toColor();
  }

  /// Creates midtone color with pulse effects
  static Color _createMidtoneColor(Color baseColor, double pulseIntensity) {
    final hsl = HSLColor.fromColor(baseColor);
    final brightness = pulseIntensity * 0.1;
    return hsl
        .withLightness(math.min(1.0, hsl.lightness + brightness))
        .toColor();
  }

  /// Creates shadow color with depth
  static Color _createShadowColor(Color baseColor, double shadowFactor) {
    final hsl = HSLColor.fromColor(baseColor);
    return hsl
        .withLightness(math.max(0.0, hsl.lightness - shadowFactor))
        .withSaturation(math.max(0.0, hsl.saturation - shadowFactor * 0.3))
        .toColor();
  }

  /// Creates deep shadow color for maximum depth
  static Color _createDeepShadowColor(Color baseColor, double shadowFactor) {
    final hsl = HSLColor.fromColor(baseColor);
    return hsl
        .withLightness(math.max(0.0, hsl.lightness - shadowFactor * 1.5))
        .withSaturation(math.max(0.0, hsl.saturation - shadowFactor * 0.5))
        .toColor()
        .withValues(alpha: 0.8);
  }
}

/// Professional lighting effects painter for advanced visual enhancements
class ProfessionalLightingPainter extends CustomPainter {
  final double lightingIntensity;
  final Offset lightSource;
  final Color ambientColor;
  final List<MuscleLight> muscleLights;

  const ProfessionalLightingPainter({
    required this.lightingIntensity,
    required this.lightSource,
    required this.ambientColor,
    required this.muscleLights,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw ambient lighting
    _drawAmbientLighting(canvas, size);

    // Draw directional lighting from main light source
    _drawDirectionalLighting(canvas, size);

    // Draw individual muscle lighting effects
    _drawMuscleLighting(canvas, size);

    // Draw atmospheric depth effects
    _drawAtmosphericEffects(canvas, size);
  }

  void _drawAmbientLighting(Canvas canvas, Size size) {
    final ambientGradient = RadialGradient(
      center: Alignment.center,
      radius: 1.2,
      colors: [
        ambientColor.withValues(alpha: lightingIntensity * 0.3),
        ambientColor.withValues(alpha: lightingIntensity * 0.1),
        Colors.transparent,
      ],
    );

    final paint = Paint()
      ..shader = ambientGradient.createShader(
        Rect.fromLTWH(0, 0, size.width, size.height),
      );

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      paint,
    );
  }

  void _drawDirectionalLighting(Canvas canvas, Size size) {
    final lightPaint = Paint()
      ..shader = ui.Gradient.radial(
        lightSource,
        size.width * 0.8,
        [
          Colors.white.withValues(alpha: lightingIntensity * 0.4),
          Colors.white.withValues(alpha: lightingIntensity * 0.2),
          Colors.white.withValues(alpha: lightingIntensity * 0.05),
          Colors.transparent,
        ],
        [0.0, 0.3, 0.7, 1.0],
      );

    canvas.drawCircle(
      lightSource,
      size.width * 0.8,
      lightPaint,
    );
  }

  void _drawMuscleLighting(Canvas canvas, Size size) {
    for (final light in muscleLights) {
      final musclePaint = Paint()
        ..shader = ui.Gradient.radial(
          light.position,
          light.radius,
          [
            light.color.withValues(alpha: light.intensity * 0.6),
            light.color.withValues(alpha: light.intensity * 0.3),
            light.color.withValues(alpha: light.intensity * 0.1),
            Colors.transparent,
          ],
          [0.0, 0.4, 0.8, 1.0],
        );

      canvas.drawCircle(
        light.position,
        light.radius,
        musclePaint,
      );
    }
  }

  void _drawAtmosphericEffects(Canvas canvas, Size size) {
    // Subtle depth effect with multiple layers
    for (int i = 0; i < 3; i++) {
      final layerOpacity = lightingIntensity * (0.1 - i * 0.03);
      final layerSize = size.width * (0.9 - i * 0.1);

      final atmospherePaint = Paint()
        ..shader = ui.Gradient.radial(
          size.center(Offset.zero),
          layerSize,
          [
            Colors.blue.withValues(alpha: layerOpacity),
            Colors.purple.withValues(alpha: layerOpacity * 0.5),
            Colors.transparent,
          ],
          [0.7, 0.9, 1.0],
        );

      canvas.drawCircle(
        size.center(Offset.zero),
        layerSize,
        atmospherePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// Represents a light source for muscle illumination
class MuscleLight {
  final Offset position;
  final double radius;
  final Color color;
  final double intensity;

  const MuscleLight({
    required this.position,
    required this.radius,
    required this.color,
    required this.intensity,
  });
}

/// Enhanced shadows and depth effects
class EnhancedShadowEffects {
  /// Creates multiple layered shadows for depth
  static List<BoxShadow> createLayeredShadows({
    required Color shadowColor,
    required double intensity,
    required double spread,
  }) {
    return [
      // Primary shadow
      BoxShadow(
        color: shadowColor.withValues(alpha: intensity * 0.8),
        blurRadius: spread * 2,
        offset: Offset(spread * 0.5, spread),
        spreadRadius: spread * 0.2,
      ),
      // Secondary shadow for depth
      BoxShadow(
        color: shadowColor.withValues(alpha: intensity * 0.4),
        blurRadius: spread * 4,
        offset: Offset(spread, spread * 1.5),
        spreadRadius: spread * 0.5,
      ),
      // Ambient shadow
      BoxShadow(
        color: shadowColor.withValues(alpha: intensity * 0.2),
        blurRadius: spread * 6,
        offset: Offset(spread * 0.8, spread * 2),
        spreadRadius: spread * 0.8,
      ),
    ];
  }

  /// Creates inner shadows for depth
  static List<BoxShadow> createInnerShadows({
    required Color shadowColor,
    required double intensity,
  }) {
    return [
      BoxShadow(
        color: shadowColor.withValues(alpha: intensity * 0.6),
        blurRadius: 4,
        offset: const Offset(-2, -2),
        spreadRadius: 0,
      ),
      BoxShadow(
        color: shadowColor.withValues(alpha: intensity * 0.3),
        blurRadius: 8,
        offset: const Offset(-1, -1),
        spreadRadius: 1,
      ),
    ];
  }
}
