import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/muscle_group.dart';
import '../../domain/entities/muscle_state.dart';

/// Enhanced muscle readiness dashboard with real-time visualization
class MuscleReadinessDashboard extends StatefulWidget {
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;
  final Function(String muscleId)? onMuscleSelected;
  final bool showDetailedView;

  const MuscleReadinessDashboard({
    Key? key,
    required this.muscleStates,
    required this.muscleGroups,
    this.onMuscleSelected,
    this.showDetailedView = false,
  }) : super(key: key);

  @override
  State<MuscleReadinessDashboard> createState() =>
      _MuscleReadinessDashboardState();
}

class _MuscleReadinessDashboardState extends State<MuscleReadinessDashboard>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String? _selectedMuscle;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.surface.withValues(alpha: 0.8),
              AppColors.surfaceVariant.withValues(alpha: 0.6),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildOverallReadinessIndicator(),
            const SizedBox(height: 20),
            if (widget.showDetailedView) ...[
              _buildDetailedMuscleGrid(),
            ] else ...[
              _buildCompactMuscleList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final overallReadiness = _calculateOverallReadiness();
    final readinessColor = _getReadinessColor(overallReadiness);

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: readinessColor,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: readinessColor.withValues(alpha: 0.4),
                blurRadius: 8,
                spreadRadius: 2,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Muskel-Bereitschaft',
            style: AppTextStyles.headline3.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          '${overallReadiness.round()}%',
          style: AppTextStyles.headline3.copyWith(
            color: readinessColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildOverallReadinessIndicator() {
    final overallReadiness = _calculateOverallReadiness();
    final readinessColor = _getReadinessColor(overallReadiness);

    return Container(
      height: 8,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 1000),
            curve: Curves.easeInOut,
            width: MediaQuery.of(context).size.width * (overallReadiness / 100),
            height: 8,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  readinessColor.withValues(alpha: 0.7),
                  readinessColor,
                ],
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: [
                BoxShadow(
                  color: readinessColor.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactMuscleList() {
    final sortedMuscles = _getSortedMusclesByReadiness();

    return Column(
      children: sortedMuscles.take(6).map((entry) {
        final muscleId = entry.key;
        final muscleState = entry.value;
        final muscleGroup = widget.muscleGroups[muscleId];

        if (muscleGroup == null) return const SizedBox.shrink();

        return _buildMuscleReadinessItem(muscleId, muscleState, muscleGroup);
      }).toList(),
    );
  }

  Widget _buildDetailedMuscleGrid() {
    final sortedMuscles = _getSortedMusclesByReadiness();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: sortedMuscles.length,
      itemBuilder: (context, index) {
        final entry = sortedMuscles[index];
        final muscleId = entry.key;
        final muscleState = entry.value;
        final muscleGroup = widget.muscleGroups[muscleId];

        if (muscleGroup == null) return const SizedBox.shrink();

        return _buildMuscleReadinessCard(muscleId, muscleState, muscleGroup);
      },
    );
  }

  Widget _buildMuscleReadinessItem(
      String muscleId, MuscleState muscleState, MuscleGroup muscleGroup) {
    final readiness = muscleState.readiness;
    final readinessColor = _getReadinessColor(readiness.toDouble());
    final isSelected = _selectedMuscle == muscleId;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedMuscle = isSelected ? null : muscleId;
        });
        widget.onMuscleSelected?.call(muscleId);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? readinessColor.withValues(alpha: 0.1)
              : AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? readinessColor : AppColors.surfaceVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: readinessColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                muscleGroup.name,
                style: AppTextStyles.body2.copyWith(
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${readiness.round()}%',
              style: AppTextStyles.caption.copyWith(
                color: readinessColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMuscleReadinessCard(
      String muscleId, MuscleState muscleState, MuscleGroup muscleGroup) {
    final readiness = muscleState.readiness;
    final readinessColor = _getReadinessColor(readiness.toDouble());

    return GestureDetector(
      onTap: () => widget.onMuscleSelected?.call(muscleId),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: readinessColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    muscleGroup.name,
                    style: AppTextStyles.caption.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            Text(
              '${readiness.round()}%',
              style: AppTextStyles.body1.copyWith(
                color: readinessColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  double _calculateOverallReadiness() {
    if (widget.muscleStates.isEmpty) return 100.0;

    final readinessValues =
        widget.muscleStates.values.map((state) => state.readiness).toList();

    return readinessValues.reduce((a, b) => a + b) / readinessValues.length;
  }

  List<MapEntry<String, MuscleState>> _getSortedMusclesByReadiness() {
    final entries = widget.muscleStates.entries.toList();
    entries.sort((a, b) => a.value.readiness.compareTo(b.value.readiness));
    return entries;
  }

  Color _getReadinessColor(double readiness) {
    if (readiness >= 80) {
      return const Color(0xFF4CAF50); // Green - Fresh
    } else if (readiness >= 60) {
      return const Color(0xFF8BC34A); // Light Green - Good
    } else if (readiness >= 40) {
      return const Color(0xFFFFC107); // Yellow - Moderate
    } else if (readiness >= 20) {
      return const Color(0xFFFF9800); // Orange - Low
    } else {
      return const Color(0xFFF44336); // Red - Exhausted
    }
  }
}
