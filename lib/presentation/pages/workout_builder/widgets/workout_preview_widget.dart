import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/cached_lottie.dart';

class WorkoutPreviewWidget extends StatelessWidget {
  final List<Exercise> selectedExercises;
  final Function(Exercise) onRemoveExercise;
  final Function(int, int) onReorderExercises;

  const WorkoutPreviewWidget({
    Key? key,
    required this.selectedExercises,
    required this.onRemoveExercise,
    required this.onReorderExercises,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (selectedExercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Keine Übungen ausgewählt',
              style: AppTextStyles.headline3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Wähle Übungen im ersten Tab aus',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    final totalDuration = selectedExercises.fold<int>(
      0,
      (sum, exercise) => sum + exercise.durationSeconds + exercise.restSeconds,
    );

    final totalCalories = selectedExercises.fold<double>(
      0,
      (sum, exercise) =>
          sum + (exercise.caloriesPerMinute * exercise.durationSeconds / 60),
    );

    return Column(
      children: [
        // Workout Summary
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.surface,
          child: Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Übungen',
                  '${selectedExercises.length}',
                  Icons.fitness_center,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Dauer',
                  '${(totalDuration / 60).ceil()} min',
                  Icons.timer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Kalorien',
                  '${totalCalories.round()}',
                  Icons.local_fire_department,
                ),
              ),
            ],
          ),
        ),
        // Exercise List
        Expanded(
          child: ReorderableListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: selectedExercises.length,
            onReorder: onReorderExercises,
            itemBuilder: (context, index) {
              final exercise = selectedExercises[index];
              return _buildExerciseItem(exercise, index,
                  key: ValueKey(exercise.id));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: AppTextStyles.headline3.copyWith(color: AppColors.primary),
          ),
          Text(
            title,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseItem(Exercise exercise, int index, {required Key key}) {
    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        child: Row(
          children: [
            // Order Number
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: AppTextStyles.button.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Exercise Animation
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedLottie(
                  asset: exercise.lottieAsset,
                  fit: BoxFit.cover,
                  width: 60,
                  height: 60,
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Exercise Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.name,
                    style: AppTextStyles.headline4,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.timer,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${exercise.durationSeconds}s',
                        style: AppTextStyles.caption,
                      ),
                      const SizedBox(width: 12),
                      Icon(Icons.pause,
                          size: 14, color: AppColors.textSecondary),
                      const SizedBox(width: 4),
                      Text(
                        '${exercise.restSeconds}s',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.drag_handle),
                  onPressed: null, // Handled by ReorderableListView
                  color: AppColors.textSecondary,
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => onRemoveExercise(exercise),
                  color: AppColors.error,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
