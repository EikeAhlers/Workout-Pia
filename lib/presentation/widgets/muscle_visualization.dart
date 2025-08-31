import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/services/muscle_tracking_service.dart';
import 'package:get_it/get_it.dart';

/// Widget that displays a human body with highlighted muscle groups
/// based on the exercise's muscle engagement
class MuscleVisualization extends StatelessWidget {
  final String exerciseId;
  final bool showLabels;
  final double height;
  final bool isCompact;

  const MuscleVisualization({
    Key? key,
    required this.exerciseId,
    this.showLabels = true,
    this.height = 300,
    this.isCompact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    final exerciseMapping =
        muscleTrackingService.getExerciseMapping(exerciseId);

    if (exerciseMapping == null) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Keine Muskelinformationen verfügbar',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Base human figure
          _buildHumanFigure(),

          // Labels if enabled (positioned around the figure)
          if (showLabels && !isCompact)
            ...exerciseMapping.muscleWeights.entries
                .where((entry) =>
                    entry.value >=
                    0.4) // Only show labels for significant muscles
                .map((entry) {
              return _buildMuscleLabel(
                muscleId: entry.key,
                intensity: entry.value,
              );
            }).toList(),

          // Legend
          if (!isCompact)
            Positioned(
              bottom: 10,
              right: 10,
              child: _buildIntensityLegend(),
            ),
        ],
      ),
    );
  }

  Widget _buildHumanFigure() {
    return Container(
      width: isCompact ? 150 : 300,
      height: height * 0.9,
      child: CustomPaint(
        size: Size(isCompact ? 150 : 300, height * 0.9),
        painter: _HumanFigurePainter(
          exerciseId: exerciseId,
          isCompact: isCompact,
        ),
      ),
    );
  }

  Widget _buildMuscleLabel({
    required String muscleId,
    required double intensity,
  }) {
    // Get display name for muscle
    String displayName = _getMuscleDisplayName(muscleId);

    return Positioned(
      top: _getLabelPosition(muscleId)['top'],
      left: _getLabelPosition(muscleId)['left'],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: _getMuscleColor(intensity).withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          displayName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  String _getMuscleDisplayName(String muscleId) {
    switch (muscleId.toLowerCase()) {
      case 'chest':
      case 'pectorals':
        return 'Brust';
      case 'shoulders':
      case 'deltoids':
        return 'Schultern';
      case 'arms':
      case 'biceps':
        return 'Bizeps';
      case 'triceps':
        return 'Trizeps';
      case 'abs':
      case 'core':
      case 'abdominals':
        return 'Bauch';
      case 'legs':
      case 'quadriceps':
        return 'Oberschenkel';
      case 'hamstrings':
        return 'Beinbeuger';
      case 'back':
      case 'latissimus':
        return 'Rücken';
      case 'glutes':
      case 'buttocks':
        return 'Gesäß';
      case 'calves':
        return 'Waden';
      default:
        return muscleId.toUpperCase();
    }
  }

  Map<String, double> _getLabelPosition(String muscleId) {
    // Return positions for muscle labels based on muscle ID
    switch (muscleId.toLowerCase()) {
      case 'chest':
      case 'pectorals':
        return {'top': height * 0.25, 'left': isCompact ? 60.0 : 120.0};
      case 'shoulders':
      case 'deltoids':
        return {'top': height * 0.15, 'left': isCompact ? 20.0 : 40.0};
      case 'arms':
      case 'biceps':
      case 'triceps':
        return {'top': height * 0.3, 'left': isCompact ? 10.0 : 20.0};
      case 'abs':
      case 'core':
      case 'abdominals':
        return {'top': height * 0.4, 'left': isCompact ? 60.0 : 120.0};
      case 'legs':
      case 'quadriceps':
      case 'hamstrings':
        return {'top': height * 0.6, 'left': isCompact ? 60.0 : 120.0};
      case 'back':
      case 'latissimus':
        return {'top': height * 0.35, 'left': isCompact ? 110.0 : 220.0};
      case 'glutes':
      case 'buttocks':
        return {'top': height * 0.5, 'left': isCompact ? 60.0 : 120.0};
      default:
        return {'top': height * 0.2, 'left': isCompact ? 60.0 : 120.0};
    }
  }

  Widget _buildIntensityLegend() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Intensität',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          _buildLegendItem(Colors.red, 'Hoch'),
          _buildLegendItem(Colors.orange, 'Mittel'),
          _buildLegendItem(Colors.yellow, 'Niedrig'),
          _buildLegendItem(Colors.green, 'Minimal'),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 8,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Color _getMuscleColor(double intensity) {
    if (intensity >= 0.8) {
      return Colors.red;
    } else if (intensity >= 0.6) {
      return Colors.orange;
    } else if (intensity >= 0.4) {
      return Colors.yellow;
    } else {
      return Colors.green;
    }
  }
}

/// Custom painter for drawing a human figure with muscle highlights
class _HumanFigurePainter extends CustomPainter {
  final String exerciseId;
  final bool isCompact;

  _HumanFigurePainter({
    required this.exerciseId,
    required this.isCompact,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    final exerciseMapping =
        muscleTrackingService.getExerciseMapping(exerciseId);

    // Base human figure outline
    final outlinePaint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final fillPaint = Paint()
      ..color = AppColors.surface.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Draw basic human figure outline
    _drawHumanOutline(canvas, size, outlinePaint, fillPaint);

    // Draw muscle highlights if exercise mapping exists
    if (exerciseMapping != null) {
      _drawMuscleHighlights(canvas, size, exerciseMapping);
    }
  }

  void _drawHumanOutline(
      Canvas canvas, Size size, Paint outlinePaint, Paint fillPaint) {
    final centerX = size.width / 2;
    final headRadius = size.width * 0.08;
    final bodyWidth = size.width * 0.25;
    final bodyHeight = size.height * 0.4;

    // Head
    canvas.drawCircle(
      Offset(centerX, headRadius + 10),
      headRadius,
      fillPaint,
    );
    canvas.drawCircle(
      Offset(centerX, headRadius + 10),
      headRadius,
      outlinePaint,
    );

    // Torso
    final torsoRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, size.height * 0.35),
        width: bodyWidth,
        height: bodyHeight,
      ),
      const Radius.circular(20),
    );
    canvas.drawRRect(torsoRect, fillPaint);
    canvas.drawRRect(torsoRect, outlinePaint);

    // Arms
    final armWidth = size.width * 0.08;
    final armHeight = size.height * 0.25;

    // Left arm
    final leftArmRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        centerX - bodyWidth / 2 - armWidth,
        size.height * 0.22,
        armWidth,
        armHeight,
      ),
      const Radius.circular(15),
    );
    canvas.drawRRect(leftArmRect, fillPaint);
    canvas.drawRRect(leftArmRect, outlinePaint);

    // Right arm
    final rightArmRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        centerX + bodyWidth / 2,
        size.height * 0.22,
        armWidth,
        armHeight,
      ),
      const Radius.circular(15),
    );
    canvas.drawRRect(rightArmRect, fillPaint);
    canvas.drawRRect(rightArmRect, outlinePaint);

    // Legs
    final legWidth = size.width * 0.1;
    final legHeight = size.height * 0.35;

    // Left leg
    final leftLegRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        centerX - legWidth - 5,
        size.height * 0.55,
        legWidth,
        legHeight,
      ),
      const Radius.circular(15),
    );
    canvas.drawRRect(leftLegRect, fillPaint);
    canvas.drawRRect(leftLegRect, outlinePaint);

    // Right leg
    final rightLegRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        centerX + 5,
        size.height * 0.55,
        legWidth,
        legHeight,
      ),
      const Radius.circular(15),
    );
    canvas.drawRRect(rightLegRect, fillPaint);
    canvas.drawRRect(rightLegRect, outlinePaint);
  }

  void _drawMuscleHighlights(Canvas canvas, Size size, exerciseMapping) {
    final centerX = size.width / 2;
    final bodyWidth = size.width * 0.25;

    exerciseMapping.muscleWeights.forEach((muscleId, intensity) {
      if (intensity < 0.2) return; // Skip very low intensity muscles

      final color = _getMuscleColor(intensity);
      final highlightPaint = Paint()
        ..color = color.withValues(alpha: 0.6)
        ..style = PaintingStyle.fill;

      // Draw muscle-specific highlights based on muscle ID
      _drawMuscleRegion(
          canvas, size, muscleId, highlightPaint, centerX, bodyWidth);
    });
  }

  void _drawMuscleRegion(Canvas canvas, Size size, String muscleId, Paint paint,
      double centerX, double bodyWidth) {
    switch (muscleId.toLowerCase()) {
      case 'chest':
      case 'pectorals':
        // Chest area
        final chestRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX, size.height * 0.3),
            width: bodyWidth * 0.8,
            height: size.height * 0.15,
          ),
          const Radius.circular(15),
        );
        canvas.drawRRect(chestRect, paint);
        break;

      case 'shoulders':
      case 'deltoids':
        // Shoulder areas
        canvas.drawCircle(Offset(centerX - bodyWidth / 2, size.height * 0.22),
            size.width * 0.06, paint);
        canvas.drawCircle(Offset(centerX + bodyWidth / 2, size.height * 0.22),
            size.width * 0.06, paint);
        break;

      case 'arms':
      case 'biceps':
      case 'triceps':
        // Arm areas
        final leftArmRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX - bodyWidth / 2 - size.width * 0.08,
              size.height * 0.22, size.width * 0.08, size.height * 0.25),
          const Radius.circular(15),
        );
        final rightArmRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX + bodyWidth / 2, size.height * 0.22,
              size.width * 0.08, size.height * 0.25),
          const Radius.circular(15),
        );
        canvas.drawRRect(leftArmRect, paint);
        canvas.drawRRect(rightArmRect, paint);
        break;

      case 'abs':
      case 'core':
      case 'abdominals':
        // Abdominal area
        final absRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX, size.height * 0.42),
            width: bodyWidth * 0.6,
            height: size.height * 0.2,
          ),
          const Radius.circular(10),
        );
        canvas.drawRRect(absRect, paint);
        break;

      case 'legs':
      case 'quadriceps':
      case 'hamstrings':
        // Leg areas
        final leftLegRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX - size.width * 0.1 - 5, size.height * 0.55,
              size.width * 0.1, size.height * 0.35),
          const Radius.circular(15),
        );
        final rightLegRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX + 5, size.height * 0.55, size.width * 0.1,
              size.height * 0.35),
          const Radius.circular(15),
        );
        canvas.drawRRect(leftLegRect, paint);
        canvas.drawRRect(rightLegRect, paint);
        break;

      case 'back':
      case 'latissimus':
        // Back area (shown as sides of torso)
        final backLeftRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX - bodyWidth / 2, size.height * 0.25,
              bodyWidth * 0.2, size.height * 0.25),
          const Radius.circular(10),
        );
        final backRightRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(centerX + bodyWidth / 2 - bodyWidth * 0.2,
              size.height * 0.25, bodyWidth * 0.2, size.height * 0.25),
          const Radius.circular(10),
        );
        canvas.drawRRect(backLeftRect, paint);
        canvas.drawRRect(backRightRect, paint);
        break;

      case 'glutes':
      case 'buttocks':
        // Glute area
        final gluteRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(centerX, size.height * 0.52),
            width: bodyWidth * 0.8,
            height: size.height * 0.1,
          ),
          const Radius.circular(15),
        );
        canvas.drawRRect(gluteRect, paint);
        break;
    }
  }

  Color _getMuscleColor(double intensity) {
    if (intensity >= 0.8) {
      return Colors.red;
    } else if (intensity >= 0.6) {
      return Colors.orange;
    } else if (intensity >= 0.4) {
      return Colors.yellow;
    } else {
      return Colors.green;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Compact version of the muscle visualization for use in cards
class CompactMuscleVisualization extends StatelessWidget {
  final String exerciseId;
  final double height;

  const CompactMuscleVisualization({
    Key? key,
    required this.exerciseId,
    this.height = 120,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MuscleVisualization(
      exerciseId: exerciseId,
      showLabels: false,
      height: height,
      isCompact: true,
    );
  }
}
