import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/services/workout_impact_simulator.dart';
import '../../../../domain/entities/muscle_state.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/workout.dart';
import '../../../widgets/app_card.dart';

/// Real-time workout impact visualization widget
class WorkoutImpactVisualization extends StatefulWidget {
  final Map<String, MuscleState> currentMuscleStates;
  final Map<String, String> muscleNames;
  final Exercise? selectedExercise;
  final Workout? selectedWorkout;
  final Function(bool shouldProceed)? onImpactAnalyzed;

  const WorkoutImpactVisualization({
    Key? key,
    required this.currentMuscleStates,
    required this.muscleNames,
    this.selectedExercise,
    this.selectedWorkout,
    this.onImpactAnalyzed,
  }) : super(key: key);

  @override
  State<WorkoutImpactVisualization> createState() =>
      _WorkoutImpactVisualizationState();
}

class _WorkoutImpactVisualizationState extends State<WorkoutImpactVisualization>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _slideController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _slideAnimation;

  final WorkoutImpactSimulator _simulator = WorkoutImpactSimulator();
  Map<String, MuscleState>? _simulatedStates;
  Map<String, ReadinessChange>? _readinessChanges;
  WorkoutImpactPreview? _impactPreview;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));

    _runSimulation();
    _slideController.forward();
  }

  @override
  void didUpdateWidget(WorkoutImpactVisualization oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedExercise != widget.selectedExercise ||
        oldWidget.selectedWorkout != widget.selectedWorkout) {
      _runSimulation();
    }
  }

  void _runSimulation() {
    if (widget.selectedExercise != null) {
      _simulatedStates = _simulator.simulateExerciseImpact(
        exercise: widget.selectedExercise!,
        currentMuscleStates: widget.currentMuscleStates,
        sets: 3,
        intensityMultiplier: 1.0,
      );
    } else if (widget.selectedWorkout != null) {
      _simulatedStates = _simulator.simulateWorkoutImpact(
        workout: widget.selectedWorkout!,
        currentMuscleStates: widget.currentMuscleStates,
      );
    }

    if (_simulatedStates != null) {
      _readinessChanges = _simulator.calculateReadinessChanges(
        currentStates: widget.currentMuscleStates,
        simulatedStates: _simulatedStates!,
      );

      _impactPreview = _simulator.createImpactPreview(
        currentStates: widget.currentMuscleStates,
        simulatedStates: _simulatedStates!,
        changes: _readinessChanges!,
      );

      // Notify parent about analysis result
      widget.onImpactAnalyzed?.call(_impactPreview!.overallBalance > 60);
    }

    setState(() {});
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_simulatedStates == null ||
        _readinessChanges == null ||
        _impactPreview == null) {
      return const SizedBox.shrink();
    }

    return SlideTransition(
      position: _slideAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 16),

          // Overall Impact Summary
          _buildOverallImpactSummary(),
          const SizedBox(height: 20),

          // Muscle Impact Visualization
          _buildMuscleImpactGrid(),
          const SizedBox(height: 20),

          // Recovery Analysis
          _buildRecoveryAnalysis(),
          const SizedBox(height: 16),

          // Recommendations
          _buildRecommendations(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    String title;
    if (widget.selectedExercise != null) {
      title = 'Übungs-Auswirkung: ${widget.selectedExercise!.name}';
    } else {
      title =
          'Workout-Auswirkung: ${widget.selectedWorkout?.name ?? "Unbekannt"}';
    }

    return Row(
      children: [
        AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) => Transform.scale(
            scale: _pulseAnimation.value,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,
                    AppColors.primary.withValues(alpha: 0.7)
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.science,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Echtzeit-Simulation',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                title,
                style: AppTextStyles.body2.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildOverallImpactSummary() {
    final balanceColor = _getBalanceColor(_impactPreview!.overallBalance);

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Balance indicator
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    balanceColor,
                    balanceColor.withValues(alpha: 0.7),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${_impactPreview!.overallBalance.round()}%',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white,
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
                    'Trainingsbalance',
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    _getBalanceDescription(_impactPreview!.overallBalance),
                    style: AppTextStyles.caption.copyWith(
                      color: balanceColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule,
                        size: 14,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Erholung: ${_impactPreview!.estimatedRecoveryHours}h',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleImpactGrid() {
    final musclesByImpact = _groupMusclesByImpact();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Muskel-Auswirkungen',
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),

        // High Impact Muscles
        if (musclesByImpact['high']!.isNotEmpty)
          _buildImpactSection(
              'Starke Belastung', musclesByImpact['high']!, Colors.red),

        // Moderate Impact Muscles
        if (musclesByImpact['moderate']!.isNotEmpty)
          _buildImpactSection('Moderate Belastung',
              musclesByImpact['moderate']!, Colors.orange),

        // Low Impact Muscles
        if (musclesByImpact['low']!.isNotEmpty)
          _buildImpactSection(
              'Leichte Belastung', musclesByImpact['low']!, Colors.green),
      ],
    );
  }

  Widget _buildImpactSection(String title, List<String> muscles, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: muscles
                  .map((muscleId) => _buildMuscleChip(muscleId, color))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleChip(String muscleId, Color color) {
    final change = _readinessChanges![muscleId]!;
    final muscleName = widget.muscleNames[muscleId] ?? muscleId;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            muscleName,
            style: AppTextStyles.caption.copyWith(
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            '${change.change > 0 ? '+' : ''}${change.change.round()}%',
            style: AppTextStyles.caption.copyWith(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryAnalysis() {
    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.healing,
                  color: AppColors.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Erholungsanalyse',
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Recovery timeline
            _buildRecoveryTimeline(),
          ],
        ),
      ),
    );
  }

  Widget _buildRecoveryTimeline() {
    final recoveryHours = _impactPreview!.estimatedRecoveryHours;
    final milestones = _getRecoveryMilestones(recoveryHours);

    return Column(
      children: milestones.asMap().entries.map((entry) {
        final index = entry.key;
        final milestone = entry.value;
        final isLast = index == milestones.length - 1;

        return Row(
          children: [
            Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: milestone.isReached
                        ? AppColors.primary
                        : AppColors.textSecondary.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 24,
                    color: AppColors.textSecondary.withValues(alpha: 0.2),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      milestone.title,
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: milestone.isReached
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      milestone.description,
                      style: AppTextStyles.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Text(
              '+${milestone.hours}h',
              style: AppTextStyles.caption.copyWith(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildRecommendations() {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.lightbulb_outline,
                color: Colors.blue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Empfehlung',
                style: AppTextStyles.body2.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _impactPreview!.recommendation,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods

  Map<String, List<String>> _groupMusclesByImpact() {
    return {
      'high': _impactPreview!.highImpactMuscles,
      'moderate': _impactPreview!.moderateImpactMuscles,
      'low': _impactPreview!.lowImpactMuscles,
    };
  }

  Color _getBalanceColor(double balance) {
    if (balance >= 80) return Colors.green;
    if (balance >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getBalanceDescription(double balance) {
    if (balance >= 80) return 'Ausgezeichnet ausgewogen';
    if (balance >= 60) return 'Gut ausgewogen';
    return 'Unausgewogen - Vorsicht geboten';
  }

  List<RecoveryMilestone> _getRecoveryMilestones(int totalHours) {
    return [
      RecoveryMilestone(
        hours: 0,
        title: 'Sofort nach dem Training',
        description: 'Muskeln sind ermüdet, Erholung beginnt',
        isReached: true,
      ),
      RecoveryMilestone(
        hours: 12,
        title: 'Erste Erholung',
        description: 'Leichte Verbesserung der Bereitschaft',
        isReached: false,
      ),
      RecoveryMilestone(
        hours: 24,
        title: 'Moderate Erholung',
        description: 'Deutliche Verbesserung spürbar',
        isReached: false,
      ),
      if (totalHours >= 48)
        RecoveryMilestone(
          hours: 48,
          title: 'Vollständige Erholung',
          description: 'Muskeln sind wieder trainingsbereit',
          isReached: false,
        ),
    ];
  }
}

/// Represents a recovery milestone
class RecoveryMilestone {
  final int hours;
  final String title;
  final String description;
  final bool isReached;

  const RecoveryMilestone({
    required this.hours,
    required this.title,
    required this.description,
    required this.isReached,
  });
}
