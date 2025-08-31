import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/workout_session.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../widgets/app_button.dart';

class WorkoutCompletionDialog extends StatefulWidget {
  final Workout workout;
  final WorkoutSession session;
  final int streakCount;
  final Duration duration;
  final VoidCallback onContinue;

  const WorkoutCompletionDialog({
    Key? key,
    required this.workout,
    required this.session,
    required this.streakCount,
    required this.duration,
    required this.onContinue,
  }) : super(key: key);

  @override
  State<WorkoutCompletionDialog> createState() =>
      _WorkoutCompletionDialogState();
}

class _WorkoutCompletionDialogState extends State<WorkoutCompletionDialog>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _fadeController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));

    // Start animations
    _fadeController.forward();
    Future.delayed(const Duration(milliseconds: 200), () {
      _scaleController.forward();
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        color: Colors.black.withValues(alpha: 0.8),
        child: Center(
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              margin: const EdgeInsets.all(32),
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 30,
                    offset: const Offset(0, 15),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Celebration Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.celebration,
                      size: 40,
                      color: AppColors.success,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Congratulations Text
                  Text(
                    'Glückwunsch!',
                    style: AppTextStyles.displayLarge.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Training abgeschlossen',
                    style: AppTextStyles.headline3,
                  ),

                  const SizedBox(height: 24),

                  // Workout Stats
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          widget.workout.name,
                          style: AppTextStyles.headline3.copyWith(
                            color: AppColors.primary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildStatItem(
                              'Dauer',
                              '${widget.duration.inMinutes}:${(widget.duration.inSeconds % 60).toString().padLeft(2, '0')}',
                              Icons.timer,
                            ),
                            _buildStatItem(
                              'Streak',
                              '${widget.streakCount}',
                              Icons.trending_up,
                            ),
                            _buildStatItem(
                              'Übungen',
                              '${widget.workout.exercises.length}',
                              Icons.fitness_center,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Muscle Groups Trained
                        _buildMuscleGroupsTrained(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Continue Button
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      text: 'Weiter',
                      onPressed: widget.onContinue,
                      type: AppButtonType.primary,
                      height: 56,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.headline3.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }

  /// Builds a display of the top muscle groups trained in this workout
  Widget _buildMuscleGroupsTrained() {
    // Get top 3 muscle groups from the workout
    final muscleGroups = _getTopMuscleGroups();

    if (muscleGroups.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 16),
        Text(
          'Trainierte Muskelgruppen:',
          style: AppTextStyles.body1.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...muscleGroups.entries.map((entry) {
          final muscleGroup = _muscleTrackingService.getMuscleGroup(entry.key);
          final percentage = entry.value;

          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                // Muscle group name
                Expanded(
                  child: Text(
                    muscleGroup?.name ?? entry.key,
                    style: AppTextStyles.body2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                // Progress bar
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: percentage,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Percentage
                Text(
                  '${(percentage * 100).round()}%',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
    );
  }

  /// Gets the top 3 muscle groups trained in the workout
  Map<String, double> _getTopMuscleGroups() {
    final muscleLoadMap = <String, double>{};

    // Calculate total load for each muscle group
    for (final exercise in widget.workout.exercises) {
      final mapping = _muscleTrackingService.getExerciseMapping(exercise.id);
      if (mapping != null) {
        for (final entry in mapping.muscleWeights.entries) {
          final muscleId = entry.key;
          final weight = entry.value;

          if (muscleLoadMap.containsKey(muscleId)) {
            muscleLoadMap[muscleId] = muscleLoadMap[muscleId]! + weight;
          } else {
            muscleLoadMap[muscleId] = weight;
          }
        }
      }
    }

    // Convert to percentages
    final totalLoad = muscleLoadMap.values.fold(0.0, (a, b) => a + b);
    if (totalLoad == 0) return {};

    final musclePercentageMap = <String, double>{};
    muscleLoadMap.forEach((key, value) {
      musclePercentageMap[key] = value / totalLoad;
    });

    // Sort by percentage and take top 3
    final sortedEntries = musclePercentageMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sortedEntries.take(3));
  }
}
