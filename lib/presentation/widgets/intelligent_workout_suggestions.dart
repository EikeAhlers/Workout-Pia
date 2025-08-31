import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/workout.dart';
import '../../domain/entities/muscle_group.dart';
import '../../domain/entities/muscle_state.dart';
import '../widgets/app_button.dart';

/// Intelligent workout suggestions based on muscle readiness and recovery state
class IntelligentWorkoutSuggestions extends StatefulWidget {
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;
  final List<Workout> recommendedWorkouts;
  final Function(Workout workout)? onWorkoutSelected;
  final Function()? onGenerateCustomWorkout;

  const IntelligentWorkoutSuggestions({
    Key? key,
    required this.muscleStates,
    required this.muscleGroups,
    required this.recommendedWorkouts,
    this.onWorkoutSelected,
    this.onGenerateCustomWorkout,
  }) : super(key: key);

  @override
  State<IntelligentWorkoutSuggestions> createState() =>
      _IntelligentWorkoutSuggestionsState();
}

class _IntelligentWorkoutSuggestionsState
    extends State<IntelligentWorkoutSuggestions> with TickerProviderStateMixin {
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  int _selectedWorkoutIndex = 0;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));
    _slideController.forward();
  }

  @override
  void dispose() {
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface,
              AppColors.surfaceVariant.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildReadinessInsight(),
            const SizedBox(height: 24),
            if (widget.recommendedWorkouts.isNotEmpty) ...[
              _buildWorkoutRecommendations(),
              const SizedBox(height: 20),
            ],
            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.accent],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(
            Icons.psychology,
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
                'Intelligente Empfehlungen',
                style: AppTextStyles.headline3.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Basierend auf deiner Muskel-Bereitschaft',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadinessInsight() {
    final freshMuscles = _getFreshMuscles();
    final fatiguedMuscles = _getFatiguedMuscles();
    final overallReadiness = _calculateOverallReadiness();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: _getReadinessColor(overallReadiness).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _getReadinessIcon(overallReadiness),
                color: _getReadinessColor(overallReadiness),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _getReadinessMessage(overallReadiness),
                style: AppTextStyles.body1.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _getReadinessColor(overallReadiness),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (freshMuscles.isNotEmpty) ...[
            _buildMuscleGroupChips(
              'Bereit für Training:',
              freshMuscles,
              const Color(0xFF4CAF50),
            ),
            const SizedBox(height: 8),
          ],
          if (fatiguedMuscles.isNotEmpty) ...[
            _buildMuscleGroupChips(
              'Brauchen Erholung:',
              fatiguedMuscles,
              const Color(0xFFF44336),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMuscleGroupChips(
      String label, List<String> muscleIds, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: muscleIds.take(4).map((muscleId) {
            final muscleGroup = widget.muscleGroups[muscleId];
            if (muscleGroup == null) return const SizedBox.shrink();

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
        ),
      ],
    );
  }

  Widget _buildWorkoutRecommendations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Empfohlene Workouts',
          style: AppTextStyles.body1.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: PageView.builder(
            itemCount: widget.recommendedWorkouts.length,
            onPageChanged: (index) {
              setState(() {
                _selectedWorkoutIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final workout = widget.recommendedWorkouts[index];
              return _buildWorkoutCard(workout, index == _selectedWorkoutIndex);
            },
          ),
        ),
        const SizedBox(height: 8),
        _buildPageIndicator(),
      ],
    );
  }

  Widget _buildWorkoutCard(Workout workout, bool isSelected) {
    final suitabilityScore = _calculateWorkoutSuitability(workout);
    final suitabilityColor = _getSuitabilityColor(suitabilityScore);

    return GestureDetector(
      onTap: () => widget.onWorkoutSelected?.call(workout),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isSelected
                ? [
                    AppColors.primary.withValues(alpha: 0.1),
                    AppColors.accent.withValues(alpha: 0.1)
                  ]
                : [
                    AppColors.surface,
                    AppColors.surfaceVariant.withValues(alpha: 0.5)
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.surfaceVariant,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    workout.name,
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: suitabilityColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${(suitabilityScore * 100).round()}%',
                    style: AppTextStyles.caption.copyWith(
                      color: suitabilityColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              workout.description,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.timer,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${workout.totalDurationMinutes} Min',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  '${workout.exercises.length} Übungen',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.recommendedWorkouts.length,
        (index) => AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: index == _selectedWorkoutIndex ? 20 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: index == _selectedWorkoutIndex
                ? AppColors.primary
                : AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            text: 'Eigenes Workout erstellen',
            onPressed: widget.onGenerateCustomWorkout,
            type: AppButtonType.secondary,
            icon: const Icon(Icons.auto_awesome, size: 20),
          ),
        ),
        if (widget.recommendedWorkouts.isNotEmpty) ...[
          const SizedBox(width: 12),
          Expanded(
            child: AppButton(
              text: 'Workout starten',
              onPressed: () {
                if (widget.recommendedWorkouts.isNotEmpty) {
                  widget.onWorkoutSelected?.call(
                    widget.recommendedWorkouts[_selectedWorkoutIndex],
                  );
                }
              },
              type: AppButtonType.primary,
              icon: const Icon(Icons.play_arrow, size: 20),
            ),
          ),
        ],
      ],
    );
  }

  List<String> _getFreshMuscles() {
    return widget.muscleStates.entries
        .where((entry) => entry.value.readiness >= 80)
        .map((entry) => entry.key)
        .toList();
  }

  List<String> _getFatiguedMuscles() {
    return widget.muscleStates.entries
        .where((entry) => entry.value.readiness < 40)
        .map((entry) => entry.key)
        .toList();
  }

  double _calculateOverallReadiness() {
    if (widget.muscleStates.isEmpty) return 100.0;

    final readinessValues =
        widget.muscleStates.values.map((state) => state.readiness).toList();

    return readinessValues.reduce((a, b) => a + b) / readinessValues.length;
  }

  double _calculateWorkoutSuitability(Workout workout) {
    // Calculate how suitable this workout is based on current muscle readiness
    double totalSuitability = 0.0;
    int muscleCount = 0;

    for (final _ in workout.exercises) {
      // This would need to be implemented with actual exercise-muscle mappings
      // For now, return a mock value based on overall readiness
      totalSuitability += _calculateOverallReadiness() / 100;
      muscleCount++;
    }

    return muscleCount > 0 ? totalSuitability / muscleCount : 0.0;
  }

  Color _getReadinessColor(double readiness) {
    if (readiness >= 80) return const Color(0xFF4CAF50);
    if (readiness >= 60) return const Color(0xFF8BC34A);
    if (readiness >= 40) return const Color(0xFFFFC107);
    if (readiness >= 20) return const Color(0xFFFF9800);
    return const Color(0xFFF44336);
  }

  Color _getSuitabilityColor(double suitability) {
    if (suitability >= 0.8) return const Color(0xFF4CAF50);
    if (suitability >= 0.6) return const Color(0xFF8BC34A);
    if (suitability >= 0.4) return const Color(0xFFFFC107);
    return const Color(0xFFFF9800);
  }

  IconData _getReadinessIcon(double readiness) {
    if (readiness >= 80) return Icons.flash_on;
    if (readiness >= 60) return Icons.trending_up;
    if (readiness >= 40) return Icons.schedule;
    return Icons.warning;
  }

  String _getReadinessMessage(double readiness) {
    if (readiness >= 80) return 'Bereit für intensives Training!';
    if (readiness >= 60) return 'Gute Bereitschaft für moderates Training';
    if (readiness >= 40) return 'Leichtes Training empfohlen';
    return 'Erholung wird empfohlen';
  }
}
