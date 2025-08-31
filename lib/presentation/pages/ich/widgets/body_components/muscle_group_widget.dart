import 'package:flutter/material.dart';

import '../../../../../domain/entities/muscle_state.dart';
import '../../../../../domain/entities/muscle_group.dart';
import 'muscle_painter.dart';

/// Widget for rendering individual muscle groups with all their interactive elements
class MuscleGroupWidget extends StatefulWidget {
  final String muscleId;
  final Path musclePath;
  final double centerX;
  final double centerY;
  final bool isLeft;
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;
  final Function(String muscleId) onTap;
  final Function(String muscleId)? onHoverEnter;
  final Function(String muscleId)? onHoverExit;
  final String? hoveredMuscle;
  final String? tappedMuscle;
  final Animation<double> pulseAnimation;
  final AnimationController hoverController;

  const MuscleGroupWidget({
    Key? key,
    required this.muscleId,
    required this.musclePath,
    required this.centerX,
    required this.centerY,
    required this.isLeft,
    required this.muscleStates,
    required this.muscleGroups,
    required this.onTap,
    this.onHoverEnter,
    this.onHoverExit,
    this.hoveredMuscle,
    this.tappedMuscle,
    required this.pulseAnimation,
    required this.hoverController,
  }) : super(key: key);

  @override
  State<MuscleGroupWidget> createState() => _MuscleGroupWidgetState();
}

class _MuscleGroupWidgetState extends State<MuscleGroupWidget> {
  @override
  Widget build(BuildContext context) {
    final muscleState = widget.muscleStates[widget.muscleId];
    final muscleGroup = widget.muscleGroups[widget.muscleId];
    final readiness = muscleState?.readiness ?? 85;
    final muscleName = muscleGroup?.name ?? widget.muscleId;

    final gradient = _getReadinessGradient(readiness);
    final isReady = readiness >= 75;
    final isHighlyReady = readiness >= 90;
    final isFatigued = readiness < 30;
    final isHovered = widget.hoveredMuscle == widget.muscleId;
    final isTapped = widget.tappedMuscle == widget.muscleId;

    // Enhanced pulse intensity based on recovery state
    double pulseIntensity = 0.0;
    if (isHighlyReady) {
      pulseIntensity = 0.2; // Strong pulse for fresh muscles
    } else if (isReady) {
      pulseIntensity = 0.1; // Moderate pulse for ready muscles
    } else if (isFatigued) {
      pulseIntensity = 0.05; // Subtle pulse for fatigued muscles
    }

    return Positioned(
      left: widget.centerX - 25, // Center the muscle shape
      top: widget.centerY - 25,
      child: MouseRegion(
        onEnter: (_) {
          widget.onHoverEnter?.call(widget.muscleId);
        },
        onExit: (_) {
          widget.onHoverExit?.call(widget.muscleId);
        },
        child: GestureDetector(
          onTap: () {
            widget.onTap(widget.muscleId);
          },
          child: AnimatedBuilder(
            animation: Listenable.merge([
              widget.pulseAnimation,
              widget.hoverController,
            ]),
            builder: (context, child) {
              final pulseScale =
                  1.0 + (widget.pulseAnimation.value - 0.7) * pulseIntensity;
              final hoverScale =
                  isHovered ? (1.0 + widget.hoverController.value * 0.1) : 1.0;
              final tapScale = isTapped ? 0.95 : 1.0;
              final finalScale = pulseScale * hoverScale * tapScale;

              final currentColor = gradient.colors.first;

              return Transform.scale(
                scale: finalScale,
                child: SizedBox(
                  width: 50,
                  height: 50,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Main muscle shape with SVG path
                      CustomPaint(
                        size: const Size(50, 50),
                        painter: MusclePainter(
                          path: widget.musclePath,
                          gradient: LinearGradient(
                            colors: [
                              currentColor,
                              currentColor.withValues(alpha: 0.7),
                              currentColor.withValues(alpha: 0.4),
                            ],
                            stops: const [0.0, 0.6, 1.0],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shadowColor: currentColor.withValues(
                            alpha: isHighlyReady
                                ? widget.pulseAnimation.value * 0.8
                                : isReady
                                    ? widget.pulseAnimation.value * 0.5
                                    : isFatigued
                                        ? 0.3
                                        : 0.4,
                          ),
                          glowIntensity: isHighlyReady
                              ? widget.pulseAnimation.value * 15
                              : isReady
                                  ? widget.pulseAnimation.value * 10
                                  : isFatigued
                                      ? 5
                                      : 7,
                          strokeWidth: isReady ? 2.0 : (isFatigued ? 1.0 : 1.5),
                          isHovered: isHovered,
                          hoverIntensity: widget.hoverController.value,
                        ),
                      ),
                      // Readiness percentage display
                      if (!isFatigued)
                        Positioned(
                          top: 15,
                          left: 15,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$readiness%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.8),
                                    blurRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      // State indicator
                      Positioned(
                        top: 5,
                        right: 5,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              colors: [
                                Colors.white,
                                isHighlyReady
                                    ? Colors.green
                                    : isReady
                                        ? Colors.blue
                                        : Colors.orange,
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.5),
                                blurRadius: 2,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Recovery state icon for easy recognition
                      Positioned(
                        bottom: 5,
                        left: 15,
                        child: Icon(
                          isHighlyReady
                              ? Icons.flash_on
                              : isReady
                                  ? Icons.fitness_center
                                  : isFatigued
                                      ? Icons.schedule
                                      : Icons.refresh,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: 12,
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.8),
                              blurRadius: 2,
                            ),
                          ],
                        ),
                      ),
                      // Enhanced muscle tooltip on hover
                      if (isHovered)
                        Positioned(
                          top: -60,
                          left: -50,
                          child: Container(
                            width: 150,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.black.withValues(alpha: 0.95),
                                  Colors.black.withValues(alpha: 0.85),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: currentColor.withValues(alpha: 0.6),
                                width: 2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                                BoxShadow(
                                  color: currentColor.withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  muscleName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: BoxDecoration(
                                        color: currentColor,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '$readiness% Bereitschaft',
                                        style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Gets gradient based on muscle readiness level
  LinearGradient _getReadinessGradient(int readiness) {
    if (readiness >= 90) {
      // Fresh muscles - vibrant green gradient
      return const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF81C784), Color(0xFF388E3C)],
        stops: [0.0, 0.5, 1.0],
      );
    } else if (readiness >= 75) {
      // Ready muscles - balanced blue-green gradient
      return const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF64B5F6), Color(0xFF1976D2)],
        stops: [0.0, 0.5, 1.0],
      );
    } else if (readiness >= 45) {
      // Moderate readiness - orange gradient
      return const LinearGradient(
        colors: [Color(0xFFFF9800), Color(0xFFFFB74D), Color(0xFFF57C00)],
        stops: [0.0, 0.5, 1.0],
      );
    } else if (readiness >= 30) {
      // Fatigued muscles - red-orange gradient
      return const LinearGradient(
        colors: [Color(0xFFFF5722), Color(0xFFFF7043), Color(0xFFFF6F00)],
        stops: [0.0, 0.5, 1.0],
      );
    } else {
      // Immediate post-workout - Deep red gradient
      return const LinearGradient(
        colors: [Color(0xFFF44336), Color(0xFFE57373), Color(0xFFD32F2F)],
        stops: [0.0, 0.5, 1.0],
      );
    }
  }
}
