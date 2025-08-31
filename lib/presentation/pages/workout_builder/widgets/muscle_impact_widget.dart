import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../domain/entities/muscle_group.dart';

import '../../../widgets/app_card.dart';
import '../../../widgets/human_body_overlay.dart';

class MuscleImpactWidget extends StatelessWidget {
  final List<Exercise> selectedExercises;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;
  final Map<String, MuscleGroup> muscleGroups;

  const MuscleImpactWidget({
    Key? key,
    required this.selectedExercises,
    required this.exerciseMappings,
    required this.muscleGroups,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (selectedExercises.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.accessibility,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Keine Muskelanalyse verfügbar',
              style: AppTextStyles.headline3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Wähle Übungen aus, um die Muskelbelastung zu sehen',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    final muscleImpacts = _calculateMuscleImpacts();
    final groupedImpacts = _groupImpactsByCategory(muscleImpacts);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Human Body Visualization
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Muskelbelastung Visualisierung',
                style: AppTextStyles.headline3,
              ),
              const SizedBox(height: 16),
              Center(
                child: HumanBodyOverlay(
                  muscleGroups: muscleGroups,
                  muscleImpact: _normalizeMuscleImpacts(muscleImpacts),
                  showLabels: true,
                ),
              ),
              const SizedBox(height: 16),
              _buildIntensityLegend(),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Overall Impact Summary
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Muskelbelastung Übersicht',
                style: AppTextStyles.headline3,
              ),
              const SizedBox(height: 16),
              _buildOverallImpactChart(muscleImpacts),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Detailed breakdown by category
        ...groupedImpacts.entries
            .map((entry) => _buildCategorySection(entry.key, entry.value)),
      ],
    );
  }

  Map<String, double> _calculateMuscleImpacts() {
    final impacts = <String, double>{};

    for (final exercise in selectedExercises) {
      final mapping = exerciseMappings[exercise.id];
      if (mapping != null) {
        for (final entry in mapping.muscleWeights.entries) {
          impacts[entry.key] = (impacts[entry.key] ?? 0) + entry.value;
        }
      }
    }

    return impacts;
  }

  Map<String, double> _normalizeMuscleImpacts(Map<String, double> impacts) {
    if (impacts.isEmpty) return {};

    final maxImpact = impacts.values.reduce((a, b) => a > b ? a : b);
    if (maxImpact == 0) return impacts;

    return impacts.map((key, value) => MapEntry(key, value / maxImpact));
  }

  Map<MuscleGroupCategory, Map<String, double>> _groupImpactsByCategory(
    Map<String, double> impacts,
  ) {
    final grouped = <MuscleGroupCategory, Map<String, double>>{};

    for (final entry in impacts.entries) {
      final muscleGroup = muscleGroups[entry.key];
      if (muscleGroup != null) {
        grouped.putIfAbsent(muscleGroup.category, () => {});
        grouped[muscleGroup.category]![entry.key] = entry.value;
      }
    }

    return grouped;
  }

  Widget _buildOverallImpactChart(Map<String, double> impacts) {
    if (impacts.isEmpty) return const SizedBox.shrink();

    final maxImpact = impacts.values.reduce((a, b) => a > b ? a : b);
    final sortedImpacts = impacts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      children: sortedImpacts.take(5).map((entry) {
        final muscleGroup = muscleGroups[entry.key];
        if (muscleGroup == null) return const SizedBox.shrink();

        final percentage = (entry.value / maxImpact);

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              SizedBox(
                width: 100,
                child: Text(
                  muscleGroup.name,
                  style: AppTextStyles.body2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Stack(
                  children: [
                    Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    FractionallySizedBox(
                      widthFactor: percentage,
                      child: Container(
                        height: 20,
                        decoration: BoxDecoration(
                          color: _getCategoryColor(muscleGroup.category),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(entry.value * 100 / selectedExercises.length).round()}%',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCategorySection(
    MuscleGroupCategory category,
    Map<String, double> impacts,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _getCategoryName(category),
                  style: AppTextStyles.headline4,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...impacts.entries.map((entry) {
              final muscleGroup = muscleGroups[entry.key];
              if (muscleGroup == null) return const SizedBox.shrink();

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        muscleGroup.name,
                        style: AppTextStyles.body2,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _getIntensityColor(entry.value),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _getIntensityText(entry.value),
                        style:
                            AppTextStyles.caption.copyWith(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor(MuscleGroupCategory category) {
    switch (category) {
      case MuscleGroupCategory.upperBody:
        return Colors.blue;
      case MuscleGroupCategory.lowerBody:
        return Colors.green;
      case MuscleGroupCategory.core:
        return Colors.orange;
    }
  }

  String _getCategoryName(MuscleGroupCategory category) {
    switch (category) {
      case MuscleGroupCategory.upperBody:
        return 'Oberkörper';
      case MuscleGroupCategory.lowerBody:
        return 'Unterkörper';
      case MuscleGroupCategory.core:
        return 'Core';
    }
  }

  Color _getIntensityColor(double intensity) {
    if (intensity >= 2.0) return Colors.red;
    if (intensity >= 1.5) return Colors.orange;
    if (intensity >= 1.0) return Colors.yellow[700]!;
    return Colors.green;
  }

  String _getIntensityText(double intensity) {
    if (intensity >= 2.0) return 'Hoch';
    if (intensity >= 1.5) return 'Mittel-Hoch';
    if (intensity >= 1.0) return 'Mittel';
    return 'Niedrig';
  }

  Widget _buildIntensityLegend() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Intensitätsskala:',
          style: AppTextStyles.body2.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildLegendItem('Niedrig', Colors.green),
            _buildLegendItem('Mittel', Colors.yellow),
            _buildLegendItem('Hoch', Colors.orange),
            _buildLegendItem('Sehr Hoch', Colors.red),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
