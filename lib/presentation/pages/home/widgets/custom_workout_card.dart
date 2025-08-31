import 'package:flutter/material.dart';


import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/workout_icons.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/muscle_group.dart'; // Added import
import '../../../../domain/entities/exercise_muscle_mapping.dart'; // Added import
import '../../../widgets/app_card.dart';


class CustomWorkoutCard extends StatelessWidget {
  final Workout workout;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final Map<String, ExerciseMuscleMapping> exerciseMappings; // Added
  final Map<String, MuscleGroup> allMuscleGroups; // Added

  const CustomWorkoutCard({
    Key? key,
    required this.workout,
    required this.onTap,
    this.onEdit,
    required this.exerciseMappings, // Added
    required this.allMuscleGroups, // Added
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final workoutColor = WorkoutIcons.getColorForWorkout(workout.id);
    final workoutIcon = WorkoutIcons.getIconForWorkout(workout.id);
    final primaryMuscleGroup = workout.getPrimaryMuscleGroup(
      exerciseMappings,
      allMuscleGroups,
    );

    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Large modern icon with gradient background (same as ModernWorkoutCard)
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [workoutColor, workoutColor.withValues(alpha: 0.7)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: workoutColor.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Center(
                  child: Icon(
                    workoutIcon,
                    color: AppColors.surface,
                    size: 28,
                  ),
                ),
                // Edit button overlay
                if (onEdit != null)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.edit,
                          size: 12,
                          color: workoutColor,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Title with better typography (same as ModernWorkoutCard)
          Text(
            workout.name,
            style: AppTextStyles.headline3,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Workout stats
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.fitness_center,
                size: 12,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${workout.exercises.length}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Icon(
                Icons.timer,
                size: 12,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 4),
              Text(
                '${workout.totalDurationMinutes}m',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          // Muscle Group Icons with Ratings
          if (primaryMuscleGroup != null) ...[
            const SizedBox(height: 8),
            Flexible(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: workoutColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: workoutColor.withValues(alpha: 0.3),
                            width: 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            Center(
                              child: Text(
                                primaryMuscleGroup.name
                                    .substring(0, 1)
                                    .toUpperCase(),
                                style: AppTextStyles.caption.copyWith(
                                  color: workoutColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: _getIntensityColor(primaryMuscleGroup, workout, exerciseMappings),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    _getIntensityLabel(primaryMuscleGroup, workout, exerciseMappings),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 8,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getIntensityColor(MuscleGroup muscleGroup, Workout workout, Map<String, ExerciseMuscleMapping> exerciseMappings) {
    double totalImpact = 0.0;
    int exerciseCount = 0;

    for (final exercise in workout.exercises) {
      final mapping = exerciseMappings[exercise.id];
      if (mapping != null && mapping.muscleWeights.containsKey(muscleGroup.id)) {
        totalImpact += mapping.muscleWeights[muscleGroup.id]!;
        exerciseCount++;
      }
    }

    if (exerciseCount == 0) return Colors.grey; // No impact found

    final averageImpact = totalImpact / exerciseCount;

    if (averageImpact >= 0.7) {
      return Colors.red; // High impact
    } else if (averageImpact >= 0.4) {
      return Colors.orange; // Medium impact
    } else {
      return Colors.green; // Low impact
    }
  }

  String _getIntensityLabel(MuscleGroup muscleGroup, Workout workout, Map<String, ExerciseMuscleMapping> exerciseMappings) {
    double totalImpact = 0.0;
    int exerciseCount = 0;

    for (final exercise in workout.exercises) {
      final mapping = exerciseMappings[exercise.id];
      if (mapping != null && mapping.muscleWeights.containsKey(muscleGroup.id)) {
        totalImpact += mapping.muscleWeights[muscleGroup.id]!;
        exerciseCount++;
      }
    }

    if (exerciseCount == 0) return 'N'; // No impact found

    final averageImpact = totalImpact / exerciseCount;

    if (averageImpact >= 0.7) {
      return 'E'; // Extrem
    } else if (averageImpact >= 0.4) {
      return 'H'; // Hoch
    } else {
      return 'M'; // Mittel
    }
  }
}
