import 'package:flutter/material.dart';


import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout_category.dart';
import '../../../../domain/entities/muscle_group.dart';

import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../domain/entities/workout.dart';
import '../../../widgets/app_card.dart';

class ModernWorkoutCard extends StatelessWidget {
  final WorkoutCategory category;
  final VoidCallback onTap;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;
  final Map<String, MuscleGroup> allMuscleGroups;
  final Workout? sampleWorkout;

  const ModernWorkoutCard({
    Key? key,
    required this.category,
    required this.onTap,
    required this.exerciseMappings,
    required this.allMuscleGroups,
    this.sampleWorkout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final config = _getWorkoutConfig(category);
    final primaryMuscleGroup = sampleWorkout?.getPrimaryMuscleGroup(
      exerciseMappings,
      allMuscleGroups,
    );

    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Large modern icon with gradient background
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: config.gradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: config.gradientColors.first.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              config.icon,
              color: AppColors.surface,
              size: 28,
            ),
          ),
          const SizedBox(height: 16),

          // Title with better typography
          Text(
            category.displayName,
            style: AppTextStyles.headline3,
            textAlign: TextAlign.center,
            maxLines: 1, // Added
            overflow: TextOverflow.ellipsis, // Added
          ),
          const SizedBox(height: 8),

          // Description with proper hierarchy
          Flexible(
            child: Text(
              category.description,
              style: AppTextStyles.caption,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          // Muscle Group Icons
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
                          color: config.gradientColors.first
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: config.gradientColors.first.withValues(alpha: 0.3),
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
                                  color: config.gradientColors.first,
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
                                  color: _getIntensityColor(primaryMuscleGroup, sampleWorkout, exerciseMappings),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    _getIntensityLabel(primaryMuscleGroup, sampleWorkout, exerciseMappings),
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

  Color _getIntensityColor(MuscleGroup muscleGroup, Workout? workout, Map<String, ExerciseMuscleMapping> exerciseMappings) {
    if (workout == null) return Colors.grey; // Default color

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

  String _getIntensityLabel(MuscleGroup muscleGroup, Workout? workout, Map<String, ExerciseMuscleMapping> exerciseMappings) {
    if (workout == null) return 'N'; // Default label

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

  WorkoutConfig _getWorkoutConfig(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return WorkoutConfig(
          icon: Icons.fitness_center_rounded,
          gradientColors: [AppColors.primary, AppColors.primaryLight],
        );
      case WorkoutCategory.abs:
        return WorkoutConfig(
          icon: Icons.accessibility_new_rounded,
          gradientColors: [const Color(0xFF6366F1), const Color(0xFF8B5CF6)],
        );
      case WorkoutCategory.legs:
        return WorkoutConfig(
          icon: Icons.directions_run_rounded,
          gradientColors: [const Color(0xFFEC4899), const Color(0xFFF97316)],
        );
      case WorkoutCategory.random:
        return WorkoutConfig(
          icon: Icons.shuffle_rounded,
          gradientColors: [AppColors.warning, const Color(0xFFEAB308)],
        );
    }
  }
}

class WorkoutConfig {
  final IconData icon;
  final List<Color> gradientColors;

  WorkoutConfig({
    required this.icon,
    required this.gradientColors,
  });
}