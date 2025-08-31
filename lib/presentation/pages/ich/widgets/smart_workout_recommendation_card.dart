import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_state.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../core/services/smart_workout_service.dart';
import '../../../widgets/app_card.dart';

class SmartWorkoutRecommendationCard extends StatelessWidget {
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;
  final Function(String workoutType)? onStartWorkout;

  const SmartWorkoutRecommendationCard({
    Key? key,
    required this.muscleStates,
    required this.muscleGroups,
    this.onStartWorkout,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final workoutService = SmartWorkoutService();
    final recommendation =
        workoutService.analyzeAndRecommend(muscleStates, muscleGroups);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _getRecommendationColor(recommendation.type),
                        _getRecommendationColor(recommendation.type)
                            .withValues(alpha: 0.8),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getRecommendationIcon(recommendation.type),
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Smart Workout',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        recommendation.title,
                        style: AppTextStyles.headline3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                // Intensity indicator
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getIntensityColor(recommendation.intensity)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _getIntensityColor(recommendation.intensity)
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _getIntensityText(recommendation.intensity),
                    style: AppTextStyles.caption.copyWith(
                      color: _getIntensityColor(recommendation.intensity),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Description
            Text(
              recommendation.description,
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 20),

            // Target muscles
            if (recommendation.targetMuscles.isNotEmpty) ...[
              Text(
                'Fokus Muskeln:',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: recommendation.targetMuscles.take(4).map((muscleId) {
                  final muscleName = muscleGroups[muscleId]?.name ?? muscleId;
                  final readiness = muscleStates[muscleId]?.readiness ?? 0;
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getMuscleColor(readiness),
                          _getMuscleColor(readiness).withValues(alpha: 0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      muscleName,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
            ],

            // Action button
            if (recommendation.type != RecommendationType.rest)
              _buildActionButton(context, recommendation)
            else
              _buildRestRecommendation(),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
      BuildContext context, WorkoutRecommendation recommendation) {
    return GestureDetector(
      onTap: () => onStartWorkout?.call(recommendation.type.name),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _getRecommendationColor(recommendation.type),
              _getRecommendationColor(recommendation.type)
                  .withValues(alpha: 0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: _getRecommendationColor(recommendation.type)
                  .withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_arrow,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Training starten',
              style: AppTextStyles.body2.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestRecommendation() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.1),
            Colors.blue.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.spa,
            color: Colors.blue,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ruhetag empfohlen',
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.blue,
                  ),
                ),
                Text(
                  'Leichte Dehnung oder Spaziergang ideal',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getRecommendationColor(RecommendationType type) {
    switch (type) {
      case RecommendationType.strength:
        return AppColors.primary;
      case RecommendationType.cardio:
        return Colors.orange;
      case RecommendationType.flexibility:
        return Colors.purple;
      case RecommendationType.rest:
        return Colors.blue;
    }
  }

  IconData _getRecommendationIcon(RecommendationType type) {
    switch (type) {
      case RecommendationType.strength:
        return Icons.fitness_center;
      case RecommendationType.cardio:
        return Icons.directions_run;
      case RecommendationType.flexibility:
        return Icons.self_improvement;
      case RecommendationType.rest:
        return Icons.spa;
    }
  }

  Color _getIntensityColor(WorkoutIntensity intensity) {
    switch (intensity) {
      case WorkoutIntensity.light:
        return Colors.green;
      case WorkoutIntensity.moderate:
        return Colors.orange;
      case WorkoutIntensity.high:
        return Colors.red;
    }
  }

  String _getIntensityText(WorkoutIntensity intensity) {
    switch (intensity) {
      case WorkoutIntensity.light:
        return 'Leicht';
      case WorkoutIntensity.moderate:
        return 'Moderat';
      case WorkoutIntensity.high:
        return 'Intensiv';
    }
  }

  Color _getMuscleColor(int readiness) {
    if (readiness >= 90) {
      return const Color(0xFF00E676); // Fresh green
    } else if (readiness >= 75) {
      return const Color(0xFF4CAF50); // Ready green
    } else if (readiness >= 45) {
      return const Color(0xFFFFC107); // Recovering yellow
    } else {
      return const Color(0xFFFF5722); // Fatigued red
    }
  }
}
