import 'package:flutter/material.dart';
import 'dart:math' as math;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../widgets/app_card.dart';

class ReadinessSummaryCard extends StatefulWidget {
  final Map<MuscleGroupCategory, double> summary;

  const ReadinessSummaryCard({
    Key? key,
    required this.summary,
  }) : super(key: key);

  @override
  State<ReadinessSummaryCard> createState() => _ReadinessSummaryCardState();
}

class _ReadinessSummaryCardState extends State<ReadinessSummaryCard>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // Create staggered animations for each category
    final categoryCount = widget.summary.length;
    final staggerDelay = categoryCount > 1 ? 0.6 / (categoryCount - 1) : 0.0;

    _animations = widget.summary.entries.map((entry) {
      final index = widget.summary.keys.toList().indexOf(entry.key);
      final startTime = index * staggerDelay;
      final endTime = math.min(1.0, 0.4 + startTime); // Ensure end <= 1.0

      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            startTime,
            endTime,
            curve: Curves.easeOutBack,
          ),
        ),
      );
    }).toList();

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.summary.isEmpty) {
      return const SizedBox.shrink();
    }

    final avgReadiness =
        widget.summary.values.reduce((a, b) => a + b) / widget.summary.length;
    final readyCount = widget.summary.values.where((r) => r >= 70).length;
    final totalCount = widget.summary.length;

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with overall stats
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gesamtbereitschaft',
                        style: AppTextStyles.headline3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$readyCount von $totalCount Körperregionen bereit',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Overall readiness circle
                Container(
                  width: 60,
                  height: 60,
                  child: Stack(
                    children: [
                      // Background circle
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.surfaceVariant,
                        ),
                      ),
                      // Animated progress circle
                      AnimatedBuilder(
                        animation: _animationController,
                        builder: (context, child) {
                          return CustomPaint(
                            size: const Size(60, 60),
                            painter: CircularProgressPainter(
                              progress: avgReadiness /
                                  100 *
                                  _animationController.value,
                              color: _getReadinessColor(avgReadiness),
                              strokeWidth: 6,
                            ),
                          );
                        },
                      ),
                      // Percentage text
                      Center(
                        child: AnimatedBuilder(
                          animation: _animationController,
                          builder: (context, child) {
                            final displayValue =
                                (avgReadiness * _animationController.value)
                                    .round();
                            return Text(
                              '$displayValue%',
                              style: AppTextStyles.body1.copyWith(
                                fontWeight: FontWeight.bold,
                                color: _getReadinessColor(avgReadiness),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Category breakdowns
            ...widget.summary.entries.toList().asMap().entries.map((entry) {
              final index = entry.key;
              final categoryEntry = entry.value;
              return _buildAnimatedCategoryRow(
                categoryEntry.key,
                categoryEntry.value,
                _animations[index],
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCategoryRow(MuscleGroupCategory category,
      double readiness, Animation<double> animation) {
    final color = _getReadinessColor(readiness);
    final percentage = readiness / 100.0;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.3),
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        category.displayName,
                        style: AppTextStyles.body2.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '${(readiness * animation.value).round()}%',
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(3),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: (percentage * animation.value).clamp(0.0, 1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          color.withValues(alpha: 0.7),
                          color,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getReadinessColor(double readiness) {
    if (readiness >= 70) return const Color(0xFF00C851); // Green
    if (readiness >= 50) return const Color(0xFFFFBB33); // Amber
    if (readiness >= 30) return const Color(0xFFFF4444); // Red
    return const Color(0xFF8E24AA); // Purple
  }
}

// Custom painter for circular progress
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  CircularProgressPainter({
    required this.progress,
    required this.color,
    this.strokeWidth = 4.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Draw progress arc
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2, // Start from top
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
