import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/cached_lottie.dart';

class WorkoutBuilderList extends StatelessWidget {
  final List<Exercise> exercises;
  final Function(int oldIndex, int newIndex)? onReorder;
  final Function(int index)? onRemove;
  final Function(int index, int newDuration)? onDurationChange;
  final MuscleTrackingService _muscleTrackingService;

  WorkoutBuilderList({
    Key? key,
    required this.exercises,
    this.onReorder,
    this.onRemove,
    this.onDurationChange,
  })  : _muscleTrackingService = GetIt.instance<MuscleTrackingService>(),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      onReorder: (oldIndex, newIndex) => onReorder?.call(oldIndex, newIndex),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        return _buildExerciseItem(context, exercise, index);
      },
    );
  }

  Widget _buildExerciseItem(
      BuildContext context, Exercise exercise, int index) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(exercise.id);

    return Container(
      key: ValueKey(exercise.id + index.toString()),
      margin: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
          children: [
            // Drag Handle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
              child: Icon(
                Icons.drag_handle,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ),

            // Exercise Preview
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedLottie(
                  asset: exercise.lottieAsset,
                  fit: BoxFit.contain,
                  repeat: true,
                ),
              ),
            ),

            const SizedBox(width: 12),

            // Exercise Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Exercise Name
                  Text(
                    exercise.name,
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 4),

                  // Exercise Position
                  Text(
                    'Übung ${index + 1}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Muscle Impact Visualization (New)
                  if (exerciseMapping != null) ...[
                    _buildMuscleImpactBar(exerciseMapping),
                    const SizedBox(height: 8),
                  ],

                  // Duration Selector
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      _buildDurationSelector(context, exercise, index),
                    ],
                  ),
                ],
              ),
            ),

            // Remove Button
            IconButton(
              onPressed: () => onRemove?.call(index),
              icon: Icon(
                Icons.remove_circle_outline,
                color: AppColors.error,
                size: 20,
              ),
              tooltip: 'Übung entfernen',
            ),
          ],
        ),
      ),
    );
  }

  // New method to build muscle impact visualization bar
  Widget _buildMuscleImpactBar(ExerciseMuscleMapping mapping) {
    // Get primary muscles (highest impact)
    final sortedMuscles = mapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final primaryMuscles = sortedMuscles.take(3).toList();

    return Container(
      height: 16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: primaryMuscles.asMap().entries.map((entry) {
          final index = entry.key;
          final muscleEntry = entry.value;
          final impactValue = muscleEntry.value;

          // Calculate width based on impact (minimum 20% for visibility)
          final widthPercentage = (0.2 + (impactValue * 0.8)).clamp(0.2, 1.0);

          // Determine color based on impact level
          Color impactColor;
          if (impactValue >= 0.7) {
            impactColor = AppColors.primary; // High impact
          } else if (impactValue >= 0.4) {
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
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDurationSelector(
      BuildContext context, Exercise exercise, int index) {
    return GestureDetector(
      onTap: () => _showDurationDialog(context, exercise, index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${exercise.durationSeconds}s',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.edit,
              size: 12,
              color: AppColors.primary,
            ),
          ],
        ),
      ),
    );
  }

  void _showDurationDialog(BuildContext context, Exercise exercise, int index) {
    int selectedDuration = exercise.durationSeconds;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(
            'Dauer anpassen',
            style: AppTextStyles.headline3,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                exercise.name,
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),

              // Duration Slider
              Row(
                children: [
                  Text(
                    '15s',
                    style: AppTextStyles.caption,
                  ),
                  Expanded(
                    child: Slider(
                      value: selectedDuration.toDouble(),
                      min: 15,
                      max: 60,
                      divisions: 9,
                      activeColor: AppColors.primary,
                      onChanged: (value) {
                        setState(() {
                          selectedDuration = value.round();
                        });
                      },
                    ),
                  ),
                  Text(
                    '60s',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),

              // Current Duration Display
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${selectedDuration}s',
                  style: AppTextStyles.headline3.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Abbrechen',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                onDurationChange?.call(index, selectedDuration);
                Navigator.of(context).pop();
              },
              child: Text(
                'Speichern',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
