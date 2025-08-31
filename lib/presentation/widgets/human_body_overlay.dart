import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/muscle_group.dart';

class HumanBodyOverlay extends StatefulWidget {
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, double> muscleImpact;
  final bool showLabels;
  final VoidCallback? onMuscleGroupTap;

  const HumanBodyOverlay({
    Key? key,
    required this.muscleGroups,
    required this.muscleImpact,
    this.showLabels = true,
    this.onMuscleGroupTap,
  }) : super(key: key);

  @override
  State<HumanBodyOverlay> createState() => _HumanBodyOverlayState();
}

class _HumanBodyOverlayState extends State<HumanBodyOverlay> {
  String? _hoveredMuscle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 500,
      child: Stack(
        children: [
          // Body outline
          CustomPaint(
            size: const Size(300, 500),
            painter: HumanBodyPainter(
              muscleGroups: widget.muscleGroups,
              muscleImpact: widget.muscleImpact,
              hoveredMuscle: _hoveredMuscle,
            ),
          ),

          // Interactive muscle regions
          ..._buildMuscleRegions(),

          // Labels
          if (widget.showLabels) ..._buildMuscleLabels(),
        ],
      ),
    );
  }

  List<Widget> _buildMuscleRegions() {
    final regions = <Widget>[];

    // Define muscle regions with their positions and sizes
    final muscleRegions = _getMuscleRegions();

    for (final region in muscleRegions.entries) {
      final muscleId = region.key;
      final regionData = region.value;
      final impact = widget.muscleImpact[muscleId] ?? 0.0;

      regions.add(
        Positioned(
          left: regionData['x'],
          top: regionData['y'],
          width: regionData['width'],
          height: regionData['height'],
          child: GestureDetector(
            onTap: widget.onMuscleGroupTap,
            child: MouseRegion(
              onEnter: (_) => setState(() => _hoveredMuscle = muscleId),
              onExit: (_) => setState(() => _hoveredMuscle = null),
              child: Container(
                decoration: BoxDecoration(
                  color: _getMuscleColor(impact).withValues(alpha: 0.3),
                  border: Border.all(
                    color: _hoveredMuscle == muscleId
                        ? AppColors.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: impact > 0
                    ? Center(
                        child: Text(
                          '${(impact * 100).round()}%',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: 0.7),
                                offset: const Offset(1, 1),
                                blurRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ),
      );
    }

    return regions;
  }

  List<Widget> _buildMuscleLabels() {
    final labels = <Widget>[];

    // Add labels for muscles with impact
    for (final entry in widget.muscleImpact.entries) {
      if (entry.value > 0) {
        final muscleGroup = widget.muscleGroups[entry.key];
        if (muscleGroup != null) {
          final labelPosition = _getLabelPosition(entry.key);
          if (labelPosition != null) {
            labels.add(
              Positioned(
                left: labelPosition['x'],
                top: labelPosition['y'],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    muscleGroup.name,
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
            );
          }
        }
      }
    }

    return labels;
  }

  Map<String, Map<String, double>> _getMuscleRegions() {
    // Define approximate positions and sizes for muscle groups on a 300x500 canvas
    // Aligned with the new realistic body drawing
    return {
      // Upper body
      'chest': {'x': 120.0, 'y': 110.0, 'width': 60.0, 'height': 40.0},
      'chest_upper': {'x': 125.0, 'y': 105.0, 'width': 50.0, 'height': 20.0},
      'chest_lower': {'x': 125.0, 'y': 125.0, 'width': 50.0, 'height': 20.0},

      // Shoulders
      'shoulders': {'x': 105.0, 'y': 95.0, 'width': 90.0, 'height': 30.0},
      'delts_anterior': {'x': 110.0, 'y': 100.0, 'width': 25.0, 'height': 20.0},
      'delts_lateral': {'x': 90.0, 'y': 105.0, 'width': 20.0, 'height': 25.0},
      'delts_posterior': {
        'x': 190.0,
        'y': 105.0,
        'width': 20.0,
        'height': 25.0
      },

      // Arms
      'biceps': {'x': 65.0, 'y': 125.0, 'width': 20.0, 'height': 35.0},
      'triceps': {'x': 215.0, 'y': 125.0, 'width': 20.0, 'height': 35.0},
      'triceps_long': {'x': 215.0, 'y': 130.0, 'width': 18.0, 'height': 30.0},
      'triceps_lateral': {
        'x': 217.0,
        'y': 135.0,
        'width': 15.0,
        'height': 25.0
      },
      'forearms': {'x': 60.0, 'y': 165.0, 'width': 30.0, 'height': 50.0},

      // Back
      'back': {'x': 110.0, 'y': 120.0, 'width': 80.0, 'height': 80.0},
      'lats': {'x': 115.0, 'y': 130.0, 'width': 70.0, 'height': 60.0},
      'traps_upper': {'x': 125.0, 'y': 85.0, 'width': 50.0, 'height': 25.0},
      'traps_middle': {'x': 120.0, 'y': 110.0, 'width': 60.0, 'height': 20.0},
      'rhomboids': {'x': 130.0, 'y': 115.0, 'width': 40.0, 'height': 20.0},
      'rear_delts': {'x': 110.0, 'y': 105.0, 'width': 80.0, 'height': 15.0},

      // Core
      'abs': {'x': 130.0, 'y': 160.0, 'width': 40.0, 'height': 60.0},
      'abs_upper': {'x': 130.0, 'y': 150.0, 'width': 40.0, 'height': 30.0},
      'abs_lower': {'x': 130.0, 'y': 180.0, 'width': 40.0, 'height': 30.0},
      'obliques': {'x': 100.0, 'y': 160.0, 'width': 20.0, 'height': 40.0},
      'lower_back': {'x': 125.0, 'y': 200.0, 'width': 50.0, 'height': 30.0},
      'deep_core': {'x': 135.0, 'y': 175.0, 'width': 30.0, 'height': 20.0},

      // Lower body
      'glutes': {'x': 125.0, 'y': 235.0, 'width': 50.0, 'height': 30.0},
      'quadriceps': {'x': 115.0, 'y': 280.0, 'width': 70.0, 'height': 60.0},
      'quads': {'x': 115.0, 'y': 280.0, 'width': 70.0, 'height': 60.0},
      'hamstrings': {'x': 120.0, 'y': 300.0, 'width': 60.0, 'height': 50.0},
      'calves': {'x': 125.0, 'y': 370.0, 'width': 50.0, 'height': 45.0},
      'hip_flexors': {'x': 135.0, 'y': 250.0, 'width': 30.0, 'height': 20.0},
    };
  }

  Map<String, double>? _getLabelPosition(String muscleId) {
    // Define label positions relative to muscle regions
    // Updated to match the new realistic body drawing
    final labelPositions = {
      'chest': {'x': 140.0, 'y': 100.0},
      'shoulders': {'x': 140.0, 'y': 85.0},
      'biceps': {'x': 45.0, 'y': 140.0},
      'triceps': {'x': 235.0, 'y': 140.0},
      'triceps_long': {'x': 235.0, 'y': 145.0},
      'abs': {'x': 140.0, 'y': 145.0},
      'abs_upper': {'x': 140.0, 'y': 140.0},
      'abs_lower': {'x': 140.0, 'y': 195.0},
      'obliques': {'x': 85.0, 'y': 175.0},
      'back': {'x': 140.0, 'y': 110.0},
      'lower_back': {'x': 140.0, 'y': 190.0},
      'glutes': {'x': 140.0, 'y': 225.0},
      'quadriceps': {'x': 140.0, 'y': 270.0},
      'quads': {'x': 140.0, 'y': 270.0},
      'hamstrings': {'x': 140.0, 'y': 295.0},
      'calves': {'x': 140.0, 'y': 360.0},
    };

    return labelPositions[muscleId];
  }

  Color _getMuscleColor(double impact) {
    if (impact >= 0.8) {
      return Colors.red;
    } else if (impact >= 0.6) {
      return Colors.orange;
    } else if (impact >= 0.4) {
      return Colors.yellow;
    } else if (impact >= 0.2) {
      return Colors.lightGreen;
    } else if (impact > 0) {
      return Colors.green;
    } else {
      return Colors.grey;
    }
  }
}

class HumanBodyPainter extends CustomPainter {
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, double> muscleImpact;
  final String? hoveredMuscle;

  HumanBodyPainter({
    required this.muscleGroups,
    required this.muscleImpact,
    this.hoveredMuscle,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final outlinePaint = Paint()
      ..color = AppColors.textSecondary.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = AppColors.surface.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    // Draw realistic human body outline
    _drawRealisticBodyOutline(canvas, size, outlinePaint, fillPaint);
  }

  void _drawRealisticBodyOutline(
      Canvas canvas, Size size, Paint outlinePaint, Paint fillPaint) {
    final centerX = size.width / 2;

    // Head - more realistic oval shape
    final headPath = Path();
    headPath.addOval(Rect.fromCenter(
      center: Offset(centerX, 45),
      width: 50,
      height: 65,
    ));
    canvas.drawPath(headPath, fillPaint);
    canvas.drawPath(headPath, outlinePaint);

    // Neck
    final neckPath = Path();
    neckPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX, 75),
        width: 20,
        height: 25,
      ),
      const Radius.circular(10),
    ));
    canvas.drawPath(neckPath, fillPaint);
    canvas.drawPath(neckPath, outlinePaint);

    // Torso - more anatomical shape
    final torsoPath = Path();
    torsoPath.moveTo(centerX - 45, 90); // Left shoulder
    torsoPath.quadraticBezierTo(
        centerX - 55, 120, centerX - 50, 150); // Left side
    torsoPath.quadraticBezierTo(centerX - 45, 180, centerX - 40, 210); // Waist
    torsoPath.lineTo(centerX - 35, 240); // Hip
    torsoPath.lineTo(centerX + 35, 240); // Right hip
    torsoPath.lineTo(centerX + 40, 210); // Right waist
    torsoPath.quadraticBezierTo(
        centerX + 45, 180, centerX + 50, 150); // Right side
    torsoPath.quadraticBezierTo(
        centerX + 55, 120, centerX + 45, 90); // Right shoulder
    torsoPath.close();
    canvas.drawPath(torsoPath, fillPaint);
    canvas.drawPath(torsoPath, outlinePaint);

    // Left arm
    final leftArmPath = Path();
    leftArmPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX - 75, 130),
        width: 25,
        height: 60,
      ),
      const Radius.circular(12),
    ));
    canvas.drawPath(leftArmPath, fillPaint);
    canvas.drawPath(leftArmPath, outlinePaint);

    // Left forearm
    final leftForearmPath = Path();
    leftForearmPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX - 75, 190),
        width: 20,
        height: 50,
      ),
      const Radius.circular(10),
    ));
    canvas.drawPath(leftForearmPath, fillPaint);
    canvas.drawPath(leftForearmPath, outlinePaint);

    // Right arm
    final rightArmPath = Path();
    rightArmPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX + 75, 130),
        width: 25,
        height: 60,
      ),
      const Radius.circular(12),
    ));
    canvas.drawPath(rightArmPath, fillPaint);
    canvas.drawPath(rightArmPath, outlinePaint);

    // Right forearm
    final rightForearmPath = Path();
    rightForearmPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX + 75, 190),
        width: 20,
        height: 50,
      ),
      const Radius.circular(10),
    ));
    canvas.drawPath(rightForearmPath, fillPaint);
    canvas.drawPath(rightForearmPath, outlinePaint);

    // Left thigh
    final leftThighPath = Path();
    leftThighPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX - 20, 310),
        width: 35,
        height: 80,
      ),
      const Radius.circular(17),
    ));
    canvas.drawPath(leftThighPath, fillPaint);
    canvas.drawPath(leftThighPath, outlinePaint);

    // Right thigh
    final rightThighPath = Path();
    rightThighPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX + 20, 310),
        width: 35,
        height: 80,
      ),
      const Radius.circular(17),
    ));
    canvas.drawPath(rightThighPath, fillPaint);
    canvas.drawPath(rightThighPath, outlinePaint);

    // Left calf
    final leftCalfPath = Path();
    leftCalfPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX - 20, 390),
        width: 28,
        height: 60,
      ),
      const Radius.circular(14),
    ));
    canvas.drawPath(leftCalfPath, fillPaint);
    canvas.drawPath(leftCalfPath, outlinePaint);

    // Right calf
    final rightCalfPath = Path();
    rightCalfPath.addRRect(RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(centerX + 20, 390),
        width: 28,
        height: 60,
      ),
      const Radius.circular(14),
    ));
    canvas.drawPath(rightCalfPath, fillPaint);
    canvas.drawPath(rightCalfPath, outlinePaint);

    // Draw muscle highlights if there's impact
    _drawMuscleHighlights(canvas, size);
  }

  void _drawMuscleHighlights(Canvas canvas, Size size) {
    final centerX = size.width / 2;

    for (final entry in muscleImpact.entries) {
      if (entry.value > 0) {
        final muscleId = entry.key;
        final intensity = entry.value;
        final color = _getMuscleColor(intensity);

        final highlightPaint = Paint()
          ..color = color.withValues(alpha: 0.6)
          ..style = PaintingStyle.fill;

        // Draw muscle-specific highlights
        switch (muscleId) {
          case 'chest':
            final chestPath = Path();
            chestPath.addOval(Rect.fromCenter(
              center: Offset(centerX, 130),
              width: 60,
              height: 40,
            ));
            canvas.drawPath(chestPath, highlightPaint);
            break;
          case 'shoulders':
            // Left shoulder
            final leftShoulderPath = Path();
            leftShoulderPath.addOval(Rect.fromCenter(
              center: Offset(centerX - 45, 110),
              width: 30,
              height: 25,
            ));
            canvas.drawPath(leftShoulderPath, highlightPaint);
            // Right shoulder
            final rightShoulderPath = Path();
            rightShoulderPath.addOval(Rect.fromCenter(
              center: Offset(centerX + 45, 110),
              width: 30,
              height: 25,
            ));
            canvas.drawPath(rightShoulderPath, highlightPaint);
            break;
          case 'biceps':
            // Left bicep
            final leftBicepPath = Path();
            leftBicepPath.addOval(Rect.fromCenter(
              center: Offset(centerX - 75, 140),
              width: 20,
              height: 35,
            ));
            canvas.drawPath(leftBicepPath, highlightPaint);
            // Right bicep
            final rightBicepPath = Path();
            rightBicepPath.addOval(Rect.fromCenter(
              center: Offset(centerX + 75, 140),
              width: 20,
              height: 35,
            ));
            canvas.drawPath(rightBicepPath, highlightPaint);
            break;
          case 'triceps':
            // Left tricep
            final leftTricepPath = Path();
            leftTricepPath.addOval(Rect.fromCenter(
              center: Offset(centerX - 75, 150),
              width: 18,
              height: 30,
            ));
            canvas.drawPath(leftTricepPath, highlightPaint);
            // Right tricep
            final rightTricepPath = Path();
            rightTricepPath.addOval(Rect.fromCenter(
              center: Offset(centerX + 75, 150),
              width: 18,
              height: 30,
            ));
            canvas.drawPath(rightTricepPath, highlightPaint);
            break;
          case 'abs':
            final absPath = Path();
            absPath.addRRect(RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(centerX, 180),
                width: 40,
                height: 60,
              ),
              const Radius.circular(8),
            ));
            canvas.drawPath(absPath, highlightPaint);
            break;
          case 'obliques':
            // Left oblique
            final leftObliquePath = Path();
            leftObliquePath.addOval(Rect.fromCenter(
              center: Offset(centerX - 30, 180),
              width: 20,
              height: 40,
            ));
            canvas.drawPath(leftObliquePath, highlightPaint);
            // Right oblique
            final rightObliquePath = Path();
            rightObliquePath.addOval(Rect.fromCenter(
              center: Offset(centerX + 30, 180),
              width: 20,
              height: 40,
            ));
            canvas.drawPath(rightObliquePath, highlightPaint);
            break;
          case 'quadriceps':
            // Left quad
            final leftQuadPath = Path();
            leftQuadPath.addOval(Rect.fromCenter(
              center: Offset(centerX - 20, 300),
              width: 30,
              height: 60,
            ));
            canvas.drawPath(leftQuadPath, highlightPaint);
            // Right quad
            final rightQuadPath = Path();
            rightQuadPath.addOval(Rect.fromCenter(
              center: Offset(centerX + 20, 300),
              width: 30,
              height: 60,
            ));
            canvas.drawPath(rightQuadPath, highlightPaint);
            break;
          case 'hamstrings':
            // Left hamstring
            final leftHamPath = Path();
            leftHamPath.addOval(Rect.fromCenter(
              center: Offset(centerX - 20, 320),
              width: 25,
              height: 50,
            ));
            canvas.drawPath(leftHamPath, highlightPaint);
            // Right hamstring
            final rightHamPath = Path();
            rightHamPath.addOval(Rect.fromCenter(
              center: Offset(centerX + 20, 320),
              width: 25,
              height: 50,
            ));
            canvas.drawPath(rightHamPath, highlightPaint);
            break;
          case 'glutes':
            final glutesPath = Path();
            glutesPath.addOval(Rect.fromCenter(
              center: Offset(centerX, 250),
              width: 50,
              height: 30,
            ));
            canvas.drawPath(glutesPath, highlightPaint);
            break;
          case 'calves':
            // Left calf
            final leftCalfHighlightPath = Path();
            leftCalfHighlightPath.addOval(Rect.fromCenter(
              center: Offset(centerX - 20, 390),
              width: 22,
              height: 45,
            ));
            canvas.drawPath(leftCalfHighlightPath, highlightPaint);
            // Right calf
            final rightCalfHighlightPath = Path();
            rightCalfHighlightPath.addOval(Rect.fromCenter(
              center: Offset(centerX + 20, 390),
              width: 22,
              height: 45,
            ));
            canvas.drawPath(rightCalfHighlightPath, highlightPaint);
            break;
          case 'back':
            // This would be shown on back view, but we can indicate it with a subtle highlight
            final backIndicatorPath = Path();
            backIndicatorPath.addRRect(RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: Offset(centerX, 160),
                width: 80,
                height: 80,
              ),
              const Radius.circular(15),
            ));
            final backPaint = Paint()
              ..color = color.withValues(alpha: 0.2)
              ..style = PaintingStyle.fill;
            canvas.drawPath(backIndicatorPath, backPaint);
            break;
        }
      }
    }
  }

  Color _getMuscleColor(double impact) {
    if (impact >= 0.8) {
      return Colors.red;
    } else if (impact >= 0.6) {
      return Colors.orange;
    } else if (impact >= 0.4) {
      return Colors.yellow;
    } else if (impact >= 0.2) {
      return Colors.lightGreen;
    } else if (impact > 0) {
      return Colors.green;
    } else {
      return Colors.grey;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
