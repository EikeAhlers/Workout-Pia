import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';

class MuscleImpactIndicator extends StatelessWidget {
  final Map<String, double> muscleImpact;
  final Map<String, MuscleGroup> muscleGroups;

  const MuscleImpactIndicator({
    Key? key,
    required this.muscleImpact,
    required this.muscleGroups,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Sort muscle groups by impact (highest first)
    final sortedMuscles = muscleImpact.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Take top 6 muscle groups to avoid overcrowding
    final topMuscles = sortedMuscles.take(6).toList();

    return Column(
      children: [
        // Muscle bars
        ...topMuscles.map((entry) {
          final muscleGroup = muscleGroups[entry.key];
          if (muscleGroup == null) return const SizedBox.shrink();

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  child: Text(
                    muscleGroup.name,
                    style: AppTextStyles.caption,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      FractionallySizedBox(
                        widthFactor: entry.value,
                        child: Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: _getIntensityColor(entry.value),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 30,
                  child: Text(
                    '${(entry.value * 100).round()}%',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
          );
        }).toList(),

        // Show more indicator if there are more muscles
        if (sortedMuscles.length > 6) ...[
          const SizedBox(height: 4),
          Text(
            '+${sortedMuscles.length - 6} weitere Muskelgruppen',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }

  Color _getIntensityColor(double intensity) {
    if (intensity >= 0.8) {
      return Colors.red;
    } else if (intensity >= 0.6) {
      return Colors.orange;
    } else if (intensity >= 0.4) {
      return Colors.yellow;
    } else if (intensity >= 0.2) {
      return Colors.lightGreen;
    } else {
      return Colors.green;
    }
  }
}
