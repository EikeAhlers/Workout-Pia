import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/muscle_group.dart';
import '../../domain/entities/muscle_state.dart';

/// Enhanced muscle impact visualization with readiness integration
class EnhancedMuscleImpactBar extends StatefulWidget {
  final Map<String, double> muscleImpacts;
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, MuscleState>? muscleStates;
  final bool showReadinessOverlay;
  final bool animateOnLoad;
  final double height;
  final EdgeInsets padding;

  const EnhancedMuscleImpactBar({
    Key? key,
    required this.muscleImpacts,
    required this.muscleGroups,
    this.muscleStates,
    this.showReadinessOverlay = true,
    this.animateOnLoad = true,
    this.height = 120.0,
    this.padding = const EdgeInsets.all(16),
  }) : super(key: key);

  @override
  State<EnhancedMuscleImpactBar> createState() =>
      _EnhancedMuscleImpactBarState();
}

class _EnhancedMuscleImpactBarState extends State<EnhancedMuscleImpactBar>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _pulseController;
  late List<Animation<double>> _barAnimations;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _setupAnimations();

    if (widget.animateOnLoad) {
      _animationController.forward();
      _pulseController.repeat(reverse: true);
    }
  }

  void _setupAnimations() {
    final muscleCount = widget.muscleImpacts.length;
    _barAnimations = List.generate(muscleCount, (index) {
      final delay = index * 0.1;
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(delay, 1.0, curve: Curves.easeOutCubic),
        ),
      );
    });

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.muscleImpacts.isEmpty) {
      return _buildEmptyState();
    }

    return Container(
      height: widget.height,
      padding: widget.padding,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.surface.withValues(alpha: 0.9),
            AppColors.surfaceVariant.withValues(alpha: 0.7),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 12),
          Expanded(
            child: _buildMuscleImpactVisualization(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final maxImpact = widget.muscleImpacts.values.isNotEmpty
        ? widget.muscleImpacts.values.reduce(math.max)
        : 0.0;

    return Row(
      children: [
        Icon(
          Icons.fitness_center,
          color: AppColors.primary,
          size: 20,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Muskel-Beanspruchung',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getIntensityColor(maxImpact).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _getIntensityLabel(maxImpact),
            style: AppTextStyles.caption.copyWith(
              color: _getIntensityColor(maxImpact),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMuscleImpactVisualization() {
    final sortedMuscles = widget.muscleImpacts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: sortedMuscles.asMap().entries.map((entry) {
              final index = entry.key;
              final muscleEntry = entry.value;
              return _buildMuscleBar(
                muscleEntry.key,
                muscleEntry.value,
                index,
                constraints.maxHeight,
              );
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildMuscleBar(
      String muscleId, double impact, int index, double maxHeight) {
    final muscleGroup = widget.muscleGroups[muscleId];
    final muscleState = widget.muscleStates?[muscleId];

    if (muscleGroup == null) return const SizedBox.shrink();

    final barHeight = (impact * maxHeight * 0.8).clamp(20.0, maxHeight);
    final impactColor = _getImpactColor(impact);
    final readinessColor = muscleState != null
        ? _getReadinessColor(muscleState.readiness.toDouble())
        : null;

    return AnimatedBuilder(
      animation: index < _barAnimations.length
          ? _barAnimations[index]
          : _animationController,
      builder: (context, child) {
        final animationValue =
            index < _barAnimations.length ? _barAnimations[index].value : 1.0;

        return AnimatedBuilder(
          animation: _pulseAnimation,
          builder: (context, child) {
            final shouldPulse = impact > 0.7; // Pulse for high impact
            final scale = shouldPulse ? _pulseAnimation.value : 1.0;

            return Transform.scale(
              scale: scale,
              child: Container(
                width: 60,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Impact value
                    Text(
                      '${(impact * 10).round()}',
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.bold,
                        color: impactColor,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // Bar container
                    Container(
                      width: 40,
                      height: barHeight * animationValue,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            impactColor,
                            impactColor.withValues(alpha: 0.7),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: impactColor.withValues(alpha: 0.3),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          // Readiness overlay
                          if (widget.showReadinessOverlay &&
                              readinessColor != null)
                            Positioned(
                              right: 0,
                              top: 0,
                              bottom: 0,
                              child: Container(
                                width: 6,
                                decoration: BoxDecoration(
                                  color: readinessColor,
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(8),
                                    bottomRight: Radius.circular(8),
                                  ),
                                ),
                              ),
                            ),

                          // Intensity indicator
                          if (impact > 0.8)
                            Positioned(
                              top: 4,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Icon(
                                  Icons.whatshot,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Muscle name
                    SizedBox(
                      height: 32,
                      child: Text(
                        muscleGroup.name,
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Readiness indicator dot
                    if (widget.showReadinessOverlay && muscleState != null)
                      Container(
                        width: 8,
                        height: 8,
                        margin: const EdgeInsets.only(top: 4),
                        decoration: BoxDecoration(
                          color: _getReadinessColor(
                              muscleState.readiness.toDouble()),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: _getReadinessColor(
                                      muscleState.readiness.toDouble())
                                  .withValues(alpha: 0.4),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Container(
      height: widget.height,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.surfaceVariant,
          style: BorderStyle.solid,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fitness_center,
              color: AppColors.textSecondary,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              'Keine Muskel-Daten verfügbar',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getImpactColor(double impact) {
    if (impact >= 0.8) return const Color(0xFFE53E3E); // Red - High impact
    if (impact >= 0.6)
      return const Color(0xFFFF8C00); // Orange - Medium-high impact
    if (impact >= 0.4) return const Color(0xFFFFC107); // Yellow - Medium impact
    if (impact >= 0.2)
      return const Color(0xFF8BC34A); // Light green - Low-medium impact
    return const Color(0xFF4CAF50); // Green - Low impact
  }

  Color _getReadinessColor(double readiness) {
    if (readiness >= 80) return const Color(0xFF4CAF50); // Green - Ready
    if (readiness >= 60) return const Color(0xFF8BC34A); // Light green - Good
    if (readiness >= 40) return const Color(0xFFFFC107); // Yellow - Moderate
    if (readiness >= 20) return const Color(0xFFFF9800); // Orange - Low
    return const Color(0xFFF44336); // Red - Exhausted
  }

  Color _getIntensityColor(double maxImpact) {
    if (maxImpact >= 0.8) return const Color(0xFFE53E3E);
    if (maxImpact >= 0.6) return const Color(0xFFFF8C00);
    if (maxImpact >= 0.4) return const Color(0xFFFFC107);
    return const Color(0xFF4CAF50);
  }

  String _getIntensityLabel(double maxImpact) {
    if (maxImpact >= 0.8) return 'Hoch';
    if (maxImpact >= 0.6) return 'Mittel-Hoch';
    if (maxImpact >= 0.4) return 'Mittel';
    return 'Niedrig';
  }
}
