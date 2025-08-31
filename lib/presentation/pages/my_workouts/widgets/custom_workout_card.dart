import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/workout_category.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../widgets/app_card.dart';
import 'muscle_impact_indicator.dart';

class CustomWorkoutCard extends StatelessWidget {
  final Workout workout;
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onDuplicate;

  const CustomWorkoutCard({
    Key? key,
    required this.workout,
    required this.muscleGroups,
    required this.exerciseMappings,
    required this.onStart,
    required this.onEdit,
    required this.onDelete,
    required this.onDuplicate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final muscleImpact = _calculateMuscleImpact();

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and actions
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: AppTextStyles.headline3,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(workout.category)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _getCategoryName(workout.category),
                            style: AppTextStyles.caption.copyWith(
                              color: _getCategoryColor(workout.category),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.timer,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${workout.totalDurationMinutes} Min',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.fitness_center,
                          size: 16,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${workout.exercises.length} Übungen',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: Icon(
                  Icons.more_vert,
                  color: AppColors.textSecondary,
                ),
                onSelected: (value) {
                  switch (value) {
                    case 'edit':
                      onEdit();
                      break;
                    case 'duplicate':
                      onDuplicate();
                      break;
                    case 'delete':
                      onDelete();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit),
                        SizedBox(width: 8),
                        Text('Bearbeiten'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'duplicate',
                    child: Row(
                      children: [
                        Icon(Icons.copy),
                        SizedBox(width: 8),
                        Text('Duplizieren'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete, color: Colors.red),
                        SizedBox(width: 8),
                        Text('Löschen', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Description
          if (workout.description.isNotEmpty) ...[
            Text(
              workout.description,
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 12),
          ],

          // Muscle Impact Visualization
          if (muscleImpact.isNotEmpty) ...[
            Text(
              'Trainierte Muskelgruppen:',
              style: AppTextStyles.body2.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            MuscleImpactIndicator(
              muscleImpact: muscleImpact,
              muscleGroups: muscleGroups,
            ),
            const SizedBox(height: 12),
          ],

          // Exercise List Preview
          Text(
            'Übungen:',
            style: AppTextStyles.body2.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: workout.exercises.take(5).map((exercise) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  exercise.name,
                  style: AppTextStyles.caption,
                ),
              );
            }).toList()
              ..addAll(workout.exercises.length > 5
                  ? [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${workout.exercises.length - 5} weitere',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ]
                  : []),
          ),

          const SizedBox(height: 16),

          // Action Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onStart,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow),
                  const SizedBox(width: 8),
                  Text(
                    'Workout starten',
                    style: AppTextStyles.button,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, double> _calculateMuscleImpact() {
    final Map<String, double> muscleImpact = {};

    for (final exercise in workout.exercises) {
      final mapping = exerciseMappings[exercise.id];
      if (mapping != null) {
        for (final entry in mapping.muscleWeights.entries) {
          muscleImpact[entry.key] =
              (muscleImpact[entry.key] ?? 0) + entry.value;
        }
      }
    }

    // Normalize values
    if (muscleImpact.isNotEmpty) {
      final maxValue = muscleImpact.values.reduce((a, b) => a > b ? a : b);
      if (maxValue > 0) {
        muscleImpact.updateAll((key, value) => value / maxValue);
      }
    }

    return muscleImpact;
  }

  String _getCategoryName(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return 'Ganzkörper';
      case WorkoutCategory.abs:
        return 'Bauch';
      case WorkoutCategory.legs:
        return 'Beine';
      case WorkoutCategory.random:
        return 'Zufällig';
    }
  }

  Color _getCategoryColor(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return AppColors.primary;
      case WorkoutCategory.abs:
        return Colors.orange;
      case WorkoutCategory.legs:
        return Colors.green;
      case WorkoutCategory.random:
        return Colors.purple;
    }
  }
}
