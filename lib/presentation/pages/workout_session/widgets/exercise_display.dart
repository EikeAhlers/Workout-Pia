import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:get_it/get_it.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../widgets/cached_lottie.dart';
import 'clean_pause_overlay.dart';

class ExerciseDisplay extends StatefulWidget {
  final Exercise exercise;
  final String phase;
  final int remainingSeconds;
  final int totalSeconds;
  final String exercisePosition;
  final double totalProgress;
  final bool isPaused;
  final String? workoutName;
  final Exercise? nextExercise;

  const ExerciseDisplay({
    Key? key,
    required this.exercise,
    required this.phase,
    required this.remainingSeconds,
    required this.totalSeconds,
    required this.exercisePosition,
    required this.totalProgress,
    this.isPaused = false,
    this.workoutName,
    this.nextExercise,
  }) : super(key: key);

  @override
  State<ExerciseDisplay> createState() => _ExerciseDisplayState();
}

class _ExerciseDisplayState extends State<ExerciseDisplay>
    with TickerProviderStateMixin {
  late AnimationController _progressController;
  late AnimationController _pulseController;
  late Animation<double> _progressAnimation;
  late Animation<double> _pulseAnimation;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    _progressController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: widget.totalSeconds > 0
          ? (widget.totalSeconds - widget.remainingSeconds) /
              widget.totalSeconds
          : 0.0,
    ).animate(CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeOutCubic,
    ));

    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _progressController.forward();
    _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(ExerciseDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.remainingSeconds != widget.remainingSeconds ||
        oldWidget.totalSeconds != widget.totalSeconds) {
      final newProgress = widget.totalSeconds > 0
          ? (widget.totalSeconds - widget.remainingSeconds) /
              widget.totalSeconds
          : 0.0;

      _progressAnimation = Tween<double>(
        begin: _progressAnimation.value,
        end: newProgress,
      ).animate(CurvedAnimation(
        parent: _progressController,
        curve: Curves.easeOutCubic,
      ));

      _progressController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(widget.exercise.id);

    // Get next exercise mapping if in pause phase
    ExerciseMuscleMapping? nextExerciseMapping;
    if (widget.phase == 'PAUSE' && widget.nextExercise != null) {
      nextExerciseMapping =
          _muscleTrackingService.getExerciseMapping(widget.nextExercise!.id);
    }

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            const Color(0xFFF8FBFF),
            const Color(0xFFF0F6FF),
            AppColors.primary.withValues(alpha: 0.03),
          ],
        ),
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final availableHeight = constraints.maxHeight;
            final availableWidth = constraints.maxWidth;

            return Stack(
              children: [
                // Subtle background pattern
                Positioned.fill(
                  child: CustomPaint(
                    painter: ModernBackgroundPainter(
                      color: AppColors.primary.withValues(alpha: 0.02),
                    ),
                  ),
                ),

                // Top section - Exercise info (20% of screen)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: availableHeight * 0.2,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: availableWidth * 0.06,
                      vertical: 16,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Exercise position
                        Text(
                          widget.exercisePosition,
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Exercise name - show next exercise during pause
                        Text(
                          (widget.phase == 'PAUSE' &&
                                  widget.nextExercise != null)
                              ? widget.nextExercise!.name
                              : widget.exercise.name,
                          style: AppTextStyles.headline2.copyWith(
                            color: AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // Muscle Impact Visualization (New)
                        const SizedBox(height: 8),
                        if (widget.phase == 'PAUSE' &&
                            nextExerciseMapping != null) ...[
                          _buildCompactMuscleImpactBar(nextExerciseMapping),
                        ] else if (exerciseMapping != null) ...[
                          _buildCompactMuscleImpactBar(exerciseMapping),
                        ],
                      ],
                    ),
                  ),
                ),

                // Middle section - Exercise animation (50% of screen)
                Positioned(
                  top: availableHeight * 0.2,
                  left: 0,
                  right: 0,
                  height: availableHeight * 0.5,
                  child: Center(
                    child: Container(
                      width: availableWidth * 0.75,
                      height: availableWidth * 0.75,
                      child: CachedLottie(
                        // Show next exercise animation during pause, current exercise during exercise
                        asset: (widget.phase == 'PAUSE' &&
                                widget.nextExercise != null)
                            ? widget.nextExercise!.lottieAsset
                            : widget.exercise.lottieAsset,
                        fit: BoxFit.contain,
                        repeat: true,
                        isPaused: widget.isPaused,
                      ),
                    ),
                  ),
                ),

                // Bottom section - Timer and progress (35% of screen, moved higher)
                Positioned(
                  bottom: 80, // Move higher to avoid navigation
                  left: 0,
                  right: 0,
                  height: availableHeight * 0.35,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: availableWidth * 0.08,
                      vertical: 16,
                    ),
                    child: Column(
                      children: [
                        // Total progress section
                        Expanded(
                          flex: 1,
                          child: Container(
                            width: double.infinity,
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'Gesamtfortschritt',
                                      style: AppTextStyles.body2.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      '${(widget.totalProgress * 100).round()}%',
                                      style: AppTextStyles.body1.copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceVariant,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: widget.totalProgress,
                                      backgroundColor: Colors.transparent,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Timer section
                        Expanded(
                          flex: 2,
                          child: Center(
                            child: AnimatedBuilder(
                              animation: _pulseAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _pulseAnimation.value,
                                  child: Container(
                                    width: availableWidth * 0.4,
                                    height: availableWidth * 0.4,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        // Outer glow effect
                                        Container(
                                          width: double.infinity,
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: (widget.phase == 'ÜBUNG'
                                                        ? AppColors.primary
                                                        : AppColors.accent)
                                                    .withValues(alpha: 0.4),
                                                blurRadius: 40,
                                                spreadRadius: 8,
                                              ),
                                            ],
                                          ),
                                        ),

                                        // Progress ring
                                        SizedBox(
                                          width: double.infinity,
                                          height: double.infinity,
                                          child: AnimatedBuilder(
                                            animation: _progressAnimation,
                                            builder: (context, child) {
                                              return CustomPaint(
                                                painter:
                                                    ModernCircularProgressPainter(
                                                  progress:
                                                      _progressAnimation.value,
                                                  color: widget.phase == 'ÜBUNG'
                                                      ? AppColors.primary
                                                      : AppColors.accent,
                                                ),
                                              );
                                            },
                                          ),
                                        ),

                                        // Timer circle
                                        Container(
                                          width: availableWidth * 0.32,
                                          height: availableWidth * 0.32,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black
                                                    .withValues(alpha: 0.1),
                                                blurRadius: 30,
                                                offset: const Offset(0, 15),
                                              ),
                                            ],
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${widget.remainingSeconds}',
                                              style: TextStyle(
                                                fontSize: availableWidth * 0.12,
                                                fontWeight: FontWeight.w900,
                                                color: widget.phase == 'ÜBUNG'
                                                    ? AppColors.primary
                                                    : AppColors.accent,
                                                fontFamily: 'NotoSansKR',
                                              ),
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
                      ],
                    ),
                  ),
                ),

                // Clean pause overlay for rest periods and manual pauses
                if (widget.phase == 'PAUSE' || widget.isPaused)
                  CleanPauseOverlay(
                    remainingSeconds: widget.remainingSeconds,
                    nextExercise: widget.nextExercise ?? widget.exercise,
                    isManualPause: widget.isPaused && widget.phase == 'ÜBUNG',
                    workoutName: widget.workoutName,
                    isVisible: widget.phase == 'PAUSE' || widget.isPaused,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // New method to build compact muscle impact visualization bar
  Widget _buildCompactMuscleImpactBar(ExerciseMuscleMapping mapping) {
    // Get primary muscles (highest impact)
    final sortedMuscles = mapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final primaryMuscles = sortedMuscles.take(3).toList();

    if (primaryMuscles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Row(
            children: primaryMuscles.asMap().entries.map((entry) {
              final index = entry.key;
              final muscleEntry = entry.value;
              final impactValue = muscleEntry.value;

              // Convert 0.0-1.0 scale to 1-10 point system
              final impactPoints = (impactValue * 10).round().clamp(1, 10);

              // Calculate width based on impact (minimum 20% for visibility)
              final widthPercentage =
                  (0.2 + (impactValue * 0.8)).clamp(0.2, 1.0);

              // Determine color based on impact level
              Color impactColor;
              if (impactPoints >= 7) {
                impactColor = AppColors.primary; // High impact
              } else if (impactPoints >= 4) {
                impactColor = AppColors.accent; // Medium impact
              } else {
                impactColor = AppColors.success; // Low impact
              }

              return Expanded(
                flex: (widthPercentage * 100).round(),
                child: Container(
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : 1,
                    right: index == primaryMuscles.length - 1 ? 0 : 1,
                  ),
                  decoration: BoxDecoration(
                    color: impactColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$impactPoints',
                        style: AppTextStyles.caption.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 8,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}

class ModernCircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;

  ModernCircularProgressPainter({
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Background circle
    final backgroundPaint = Paint()
      ..color = AppColors.surfaceVariant.withValues(alpha: 0.3)
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progress arc with gradient
    final progressPaint = Paint()
      ..shader = LinearGradient(
        colors: [
          color,
          color.withValues(alpha: 0.7),
          color,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..strokeWidth = 12
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(ModernCircularProgressPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class ModernBackgroundPainter extends CustomPainter {
  final Color color;

  ModernBackgroundPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    // Draw subtle geometric pattern
    const spacing = 60.0;

    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(
          Offset(x, y),
          2,
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(ModernBackgroundPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
