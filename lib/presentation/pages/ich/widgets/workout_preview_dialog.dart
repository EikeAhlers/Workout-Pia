import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/muscle_state.dart';
import '../../../widgets/app_button.dart';
import 'workout_impact_visualization.dart';

/// Comprehensive workout preview dialog with real-time impact simulation
class WorkoutPreviewDialog extends StatefulWidget {
  final Workout workout;
  final Map<String, MuscleState> muscleStates;
  final Map<String, String> muscleNames;
  final VoidCallback? onStartWorkout;
  final VoidCallback? onCancel;

  const WorkoutPreviewDialog({
    Key? key,
    required this.workout,
    required this.muscleStates,
    required this.muscleNames,
    this.onStartWorkout,
    this.onCancel,
  }) : super(key: key);

  @override
  State<WorkoutPreviewDialog> createState() => _WorkoutPreviewDialogState();
}

class _WorkoutPreviewDialogState extends State<WorkoutPreviewDialog>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  bool _shouldProceedWithWorkout = true;
  bool _showingImpactAnalysis = false;

  @override
  void initState() {
    super.initState();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.elasticOut),
    );

    _scaleController.forward();

    // Show impact analysis after a short delay
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        setState(() {
          _showingImpactAnalysis = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                Colors.white.withValues(alpha: 0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 5,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  _buildHeader(),
                  const SizedBox(height: 20),

                  // Workout Overview
                  _buildWorkoutOverview(),
                  const SizedBox(height: 24),

                  // Impact Analysis
                  if (_showingImpactAnalysis)
                    WorkoutImpactVisualization(
                      currentMuscleStates: widget.muscleStates,
                      muscleNames: widget.muscleNames,
                      selectedWorkout: widget.workout,
                      onImpactAnalyzed: (shouldProceed) {
                        setState(() {
                          _shouldProceedWithWorkout = shouldProceed;
                        });
                      },
                    ),

                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary,
                AppColors.primary.withValues(alpha: 0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.preview,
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
                'Training Vorschau',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                widget.workout.name,
                style: AppTextStyles.headline3.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.close,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutOverview() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surfaceVariant.withValues(alpha: 0.3),
            AppColors.surface,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Workout Details',
            style: AppTextStyles.body2.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // Workout stats
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                icon: Icons.fitness_center,
                value: '${widget.workout.exercises.length}',
                label: 'Übungen',
              ),
              _buildStatItem(
                icon: Icons.schedule,
                value: _formatDuration(widget.workout.totalDurationMinutes),
                label: 'Dauer',
              ),
              _buildStatItem(
                icon: Icons.speed,
                value: 'Normal',
                label: 'Level',
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Description
          if (widget.workout.description.isNotEmpty) ...[
            Text(
              'Beschreibung',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.workout.description,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Exercise list preview
          _buildExerciseListPreview(),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: AppColors.primary,
            size: 20,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseListPreview() {
    final previewExercises = widget.workout.exercises.take(3).toList();
    final remainingCount =
        widget.workout.exercises.length - previewExercises.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Übungen',
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        ...previewExercises.map((exercise) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      exercise.name,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Text(
                    '${exercise.durationSeconds}s',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            )),
        if (remainingCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '+$remainingCount weitere Übungen...',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
                fontSize: 11,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        // Cancel button
        Expanded(
          child: AppButton(
            text: 'Abbrechen',
            onPressed: () {
              Navigator.of(context).pop();
              widget.onCancel?.call();
            },
            type: AppButtonType.outline,
          ),
        ),
        const SizedBox(width: 12),
        // Start workout button
        Expanded(
          flex: 2,
          child: AppButton(
            text: _shouldProceedWithWorkout
                ? 'Training starten'
                : 'Trotzdem starten',
            onPressed: () {
              Navigator.of(context).pop();
              widget.onStartWorkout?.call();
            },
            type: _shouldProceedWithWorkout
                ? AppButtonType.primary
                : AppButtonType.secondary,
            icon: _shouldProceedWithWorkout
                ? Icon(Icons.play_arrow)
                : Icon(Icons.warning),
          ),
        ),
      ],
    );
  }

  // Helper methods

  String _formatDuration(int minutes) {
    if (minutes < 60) {
      return '${minutes}min';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      return remainingMinutes > 0
          ? '${hours}h ${remainingMinutes}min'
          : '${hours}h';
    }
  }
}

/// Helper method to show the workout preview dialog
void showWorkoutPreview({
  required BuildContext context,
  required Workout workout,
  required Map<String, MuscleState> muscleStates,
  required Map<String, String> muscleNames,
  VoidCallback? onStartWorkout,
  VoidCallback? onCancel,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => WorkoutPreviewDialog(
      workout: workout,
      muscleStates: muscleStates,
      muscleNames: muscleNames,
      onStartWorkout: onStartWorkout,
      onCancel: onCancel,
    ),
  );
}
