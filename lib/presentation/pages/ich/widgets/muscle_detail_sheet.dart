import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../domain/entities/exercise.dart'; // Added import
import '../../../widgets/app_card.dart';

class MuscleDetailSheet extends StatefulWidget {
  final MuscleGroup muscleGroup;
  final MuscleState muscleState;
  final Function(int soreness) onSorenessChanged;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;
  final Map<String, Exercise> allExercises; // Added parameter

  const MuscleDetailSheet({
    Key? key,
    required this.muscleGroup,
    required this.muscleState,
    required this.onSorenessChanged,
    required this.exerciseMappings,
    required this.allExercises, // Added to constructor
  }) : super(key: key);

  @override
  State<MuscleDetailSheet> createState() => _MuscleDetailSheetState();
}

class _MuscleDetailSheetState extends State<MuscleDetailSheet> {
  late int _selectedSoreness;

  @override
  void initState() {
    super.initState();
    _selectedSoreness = widget.muscleState.manualSoreness;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.8,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Header
                  Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _getReadinessColor().withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${widget.muscleState.readiness}',
                            style: AppTextStyles.headline3.copyWith(
                              color: _getReadinessColor(),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.muscleGroup.name,
                              style: AppTextStyles.headline2.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.muscleState.readinessLevel.description,
                              style: AppTextStyles.body2.copyWith(
                                color: _getReadinessColor(),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Muscle stats
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Trainingsdetails',
                            style: AppTextStyles.body1.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _buildStatRow('Bereitschaft',
                              '${widget.muscleState.readiness}%'),
                          _buildStatRow('Akute Belastung',
                              '${widget.muscleState.acuteLoad.toStringAsFixed(1)}'),
                          _buildStatRow('Chronische Belastung',
                              '${widget.muscleState.chronicLoad.toStringAsFixed(1)}'),
                          if (widget.muscleState.lastTrainedAt != null)
                            _buildStatRow(
                              'Letztes Training',
                              _formatLastTrained(
                                  widget.muscleState.lastTrainedAt!),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Soreness slider
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Wie fühlst du dich?',
                            style: AppTextStyles.body1.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Bewerte deine aktuellen Muskelschmerzen',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 16),
                          _buildSorenessSlider(),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Keine Schmerzen',
                                  style: AppTextStyles.caption),
                              Text('Starke Schmerzen',
                                  style: AppTextStyles.caption),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Exercise Impact Visualization
                  _buildMuscleImpactVisualization(
                      widget.muscleGroup.id, widget.exerciseMappings),

                  const SizedBox(height: 20),

                  // Recommendations
                  if (widget.muscleState.readiness >= 61)
                    _buildRecommendationCard(
                      'Bereit für Training',
                      'Diese Muskelgruppe ist bereit für intensives Training.',
                      AppColors.success,
                      Icons.fitness_center,
                    )
                  else if (widget.muscleState.readiness >= 36)
                    _buildRecommendationCard(
                      'In Erholung',
                      'Leichtes Training oder Dehnübungen sind möglich.',
                      AppColors.warning,
                      Icons.self_improvement,
                    )
                  else
                    _buildRecommendationCard(
                      'Ruhe benötigt',
                      'Diese Muskelgruppe braucht noch Erholung.',
                      AppColors.error,
                      Icons.spa,
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMuscleImpactVisualization(
      String muscleId, Map<String, ExerciseMuscleMapping> exerciseMappings) {
    final relevantExercises = exerciseMappings.values
        .where((mapping) => mapping.muscleWeights.containsKey(muscleId))
        .toList();

    if (relevantExercises.isEmpty) {
      return const SizedBox.shrink();
    }

    // Sort by impact on the current muscle
    relevantExercises.sort((a, b) {
      final impactA = a.muscleWeights[muscleId] ?? 0.0;
      final impactB = b.muscleWeights[muscleId] ?? 0.0;
      return impactB.compareTo(impactA); // Descending
    });

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Muskel-Belastung durch Übungen',
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...relevantExercises.take(5).map((mapping) {
              final impact = mapping.muscleWeights[muscleId] ?? 0.0; // Corrected
              final impactScore = (impact * 10).round(); // Scale to 1-10
              final impactColor = _getImpactColor(impactScore);

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.allExercises[mapping.exerciseId]?.name ?? mapping.exerciseId, // Corrected
                        style: AppTextStyles.body2,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 100, // Fixed width for the bar
                      height: 10,
                      decoration: BoxDecoration(
                        color: impactColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 100 * (impactScore / 10), // Fill based on score
                          height: 10,
                          decoration: BoxDecoration(
                            color: impactColor,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$impactScore/10',
                      style: AppTextStyles.caption.copyWith(
                        color: impactColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Color _getImpactColor(int impactScore) {
    if (impactScore >= 7) return Colors.red; // High impact
    if (impactScore >= 4) return Colors.orange; // Medium impact
    return Colors.green; // Low impact
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.body2,
          ),
          Text(
            value,
            style: AppTextStyles.body2.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSorenessSlider() {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.surfaceVariant,
            thumbColor: AppColors.primary,
            overlayColor: AppColors.primary.withValues(alpha: 0.2),
            trackHeight: 6,
          ),
          child: Slider(
            value: _selectedSoreness.toDouble(),
            min: 0,
            max: 3,
            divisions: 3,
            onChanged: (value) {
              setState(() {
                _selectedSoreness = value.round();
              });
            },
            onChangeEnd: (value) {
              widget.onSorenessChanged(_selectedSoreness);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSorenessLabel(0, 'Keine'),
            _buildSorenessLabel(1, 'Leicht'),
            _buildSorenessLabel(2, 'Mittel'),
            _buildSorenessLabel(3, 'Stark'),
          ],
        ),
      ],
    );
  }

  Widget _buildSorenessLabel(int level, String text) {
    final isSelected = _selectedSoreness == level;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTextStyles.caption.copyWith(
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }

  Widget _buildRecommendationCard(
    String title,
    String description,
    Color color,
    IconData icon,
  ) {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTextStyles.body2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getReadinessColor() {
    if (widget.muscleState.readiness >= 61) return AppColors.success;
    if (widget.muscleState.readiness >= 36) return AppColors.warning;
    return AppColors.error;
  }

  String _formatLastTrained(DateTime lastTrained) {
    final now = DateTime.now();
    final difference = now.difference(lastTrained);

    if (difference.inHours < 24) {
      return 'Vor ${difference.inHours} Stunden';
    } else if (difference.inDays < 7) {
      return 'Vor ${difference.inDays} Tagen';
    } else {
      return 'Vor ${(difference.inDays / 7).floor()} Wochen';
    }
  }
}
