import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../widgets/cached_lottie.dart';
import '../../../widgets/app_button.dart';

class ExercisePreviewDialog extends StatefulWidget {
  final Exercise exercise;

  const ExercisePreviewDialog({
    Key? key,
    required this.exercise,
  }) : super(key: key);

  @override
  State<ExercisePreviewDialog> createState() => _ExercisePreviewDialogState();
}

class _ExercisePreviewDialogState extends State<ExercisePreviewDialog> {
  bool _isPlaying = true;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _muscleTrackingService = GetIt.instance<MuscleTrackingService>();
  }

  @override
  Widget build(BuildContext context) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(widget.exercise.id);
    final muscleGroups = _muscleTrackingService.getAllMuscleGroups();

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.8,
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.exercise.name,
                          style: AppTextStyles.headline2.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.exercise.description,
                          style: AppTextStyles.body2.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Animation Preview
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: Stack(
                  children: [
                    // Animation
                    Center(
                      child: Container(
                        width: double.infinity,
                        height: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CachedLottie(
                            asset: widget.exercise.lottieAsset,
                            fit: BoxFit.contain,
                            repeat: true,
                            isPaused: !_isPlaying,
                          ),
                        ),
                      ),
                    ),

                    // Play/Pause Button
                    Positioned(
                      bottom: 16,
                      right: 16,
                      child: FloatingActionButton(
                        mini: true,
                        backgroundColor: AppColors.primary,
                        onPressed: () {
                          setState(() {
                            _isPlaying = !_isPlaying;
                          });
                        },
                        child: Icon(
                          _isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Exercise Details
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Exercise Info Row
                    Row(
                      children: [
                        _buildInfoChip(
                          Icons.timer,
                          '${widget.exercise.durationSeconds}s',
                          AppColors.primary,
                        ),
                        const SizedBox(width: 12),
                        _buildInfoChip(
                          Icons.local_fire_department,
                          '${widget.exercise.caloriesPerMinute} cal/min',
                          AppColors.accent,
                        ),
                        if (exerciseMapping != null) ...[
                          const SizedBox(width: 12),
                          _buildInfoChip(
                            Icons.fitness_center,
                            '${exerciseMapping.muscleWeights.length} Muskeln',
                            AppColors.success,
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Muscle Impact Section (New)
                    if (exerciseMapping != null) ...[
                      Text(
                        'Muskelbeanspruchung:',
                        style: AppTextStyles.body1.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildMuscleImpactSection(exerciseMapping, muscleGroups),
                      const SizedBox(height: 16),
                    ],

                    // Instructions
                    Text(
                      'Anleitung:',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Expanded(
                      child: ListView.builder(
                        itemCount: widget.exercise.instructions.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      '${index + 1}',
                                      style: AppTextStyles.caption.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    widget.exercise.instructions[index],
                                    style: AppTextStyles.body2,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: AppButton(
                      text: 'Schließen',
                      onPressed: () => Navigator.of(context).pop(),
                      type: AppButtonType.outline,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      text: '+',
                      onPressed: () {
                        Navigator.of(context).pop(widget.exercise);
                      },
                      type: AppButtonType.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // New method to build muscle impact section
  Widget _buildMuscleImpactSection(
      ExerciseMuscleMapping mapping, Map<String, MuscleGroup> muscleGroups) {
    // Get all muscles sorted by impact (highest first)
    final sortedMuscles = mapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Separate into primary, secondary, and stabilizer muscles
    final primaryMuscles =
        sortedMuscles.where((entry) => entry.value >= 0.7).toList();
    final secondaryMuscles = sortedMuscles
        .where((entry) => entry.value >= 0.4 && entry.value < 0.7)
        .toList();
    final stabilizerMuscles =
        sortedMuscles.where((entry) => entry.value < 0.4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Primary Muscles (7-10 points)
        if (primaryMuscles.isNotEmpty) ...[
          Text(
            'Primäre Muskeln',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          _buildMuscleList(primaryMuscles, muscleGroups),
          const SizedBox(height: 8),
        ],

        // Secondary Muscles (4-6 points)
        if (secondaryMuscles.isNotEmpty) ...[
          Text(
            'Sekundäre Muskeln',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 4),
          _buildMuscleList(secondaryMuscles, muscleGroups),
          const SizedBox(height: 8),
        ],

        // Stabilizer Muscles (1-3 points)
        if (stabilizerMuscles.isNotEmpty) ...[
          Text(
            'Stabilisatoren',
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 4),
          _buildMuscleList(stabilizerMuscles, muscleGroups),
        ],
      ],
    );
  }

  // Helper method to build a list of muscles with their impact values
  Widget _buildMuscleList(List<MapEntry<String, double>> muscles,
      Map<String, MuscleGroup> muscleGroups) {
    return Column(
      children: muscles.map((entry) {
        final muscleId = entry.key;
        final impactValue = entry.value;
        final muscleGroup = muscleGroups[muscleId];
        final muscleName = muscleGroup?.name ?? muscleId;

        // Convert 0.0-1.0 scale to 1-10 point system
        final impactPoints = (impactValue * 10).round().clamp(1, 10);

        // Determine color based on impact level
        Color impactColor;
        if (impactPoints >= 7) {
          impactColor = AppColors.primary; // High impact
        } else if (impactPoints >= 4) {
          impactColor = AppColors.accent; // Medium impact
        } else {
          impactColor = AppColors.success; // Low impact
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              // Muscle name
              Expanded(
                flex: 3,
                child: Text(
                  muscleName,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Impact visualization
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    // Numeric value
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: impactColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$impactPoints',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Visual bar representation
                    Expanded(
                      child: LinearProgressIndicator(
                        value: impactValue,
                        backgroundColor: AppColors.surface,
                        color: impactColor,
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
