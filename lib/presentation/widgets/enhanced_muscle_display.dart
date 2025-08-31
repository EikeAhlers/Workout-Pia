import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/services/muscle_tracking_service.dart';
import 'package:get_it/get_it.dart';

/// Enhanced widget that clearly shows which muscles are trained by an exercise
class EnhancedMuscleDisplay extends StatelessWidget {
  final String exerciseId;
  final bool showIntensity;
  final bool isCompact;

  const EnhancedMuscleDisplay({
    Key? key,
    required this.exerciseId,
    this.showIntensity = true,
    this.isCompact = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    final exerciseMapping =
        muscleTrackingService.getExerciseMapping(exerciseId);

    if (exerciseMapping == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Keine Muskelinformationen verfügbar',
          style: AppTextStyles.body2.copyWith(color: AppColors.textSecondary),
          textAlign: TextAlign.center,
        ),
      );
    }

    // Sort muscles by intensity
    final sortedMuscles = exerciseMapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Container(
      padding: EdgeInsets.all(isCompact ? 12 : 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fitness_center,
                color: AppColors.primary,
                size: isCompact ? 16 : 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Trainierte Muskeln',
                style: isCompact
                    ? AppTextStyles.body2.copyWith(fontWeight: FontWeight.bold)
                    : AppTextStyles.headline4,
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...sortedMuscles.map((entry) {
            final muscleGroup = muscleTrackingService.getMuscleGroup(entry.key);
            if (muscleGroup == null) return const SizedBox.shrink();

            return _buildMuscleItem(
              muscleGroup.name,
              entry.value,
              _getMuscleCategory(entry.value),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildMuscleItem(
      String muscleName, double intensity, String category) {
    final color = _getIntensityColor(intensity);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          // Intensity indicator
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          // Muscle name
          Expanded(
            child: Text(
              muscleName,
              style: AppTextStyles.body2.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          // Intensity label
          if (showIntensity)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: Text(
                category,
                style: AppTextStyles.caption.copyWith(
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getMuscleCategory(double intensity) {
    if (intensity >= 0.7) {
      return 'Primär';
    } else if (intensity >= 0.4) {
      return 'Sekundär';
    } else {
      return 'Stabilisator';
    }
  }

  Color _getIntensityColor(double intensity) {
    if (intensity >= 0.7) {
      return Colors.red;
    } else if (intensity >= 0.4) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }
}

/// Compact version for use in cards or smaller spaces
class CompactMuscleDisplay extends StatelessWidget {
  final String exerciseId;

  const CompactMuscleDisplay({
    Key? key,
    required this.exerciseId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return EnhancedMuscleDisplay(
      exerciseId: exerciseId,
      showIntensity: false,
      isCompact: true,
    );
  }
}

/// Horizontal muscle tags for inline display
class MuscleTagsDisplay extends StatelessWidget {
  final String exerciseId;
  final int maxTags;

  const MuscleTagsDisplay({
    Key? key,
    required this.exerciseId,
    this.maxTags = 3,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    final exerciseMapping =
        muscleTrackingService.getExerciseMapping(exerciseId);

    if (exerciseMapping == null) {
      return const SizedBox.shrink();
    }

    // Get top muscles
    final sortedMuscles = exerciseMapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final topMuscles = sortedMuscles.take(maxTags).toList();

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: topMuscles.map((entry) {
        final muscleGroup = muscleTrackingService.getMuscleGroup(entry.key);
        if (muscleGroup == null) return const SizedBox.shrink();

        final color = _getIntensityColor(entry.value);

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.3)),
          ),
          child: Text(
            muscleGroup.name,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _getIntensityColor(double intensity) {
    if (intensity >= 0.7) {
      return Colors.red;
    } else if (intensity >= 0.4) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }
}
