import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

/// Widget for displaying muscle statistics overlay
class StatsOverlayWidget extends StatelessWidget {
  final int freshMuscles;
  final int readyMuscles;
  final int fatiguedMuscles;
  final double overallReadiness;

  const StatsOverlayWidget({
    Key? key,
    required this.freshMuscles,
    required this.readyMuscles,
    required this.fatiguedMuscles,
    required this.overallReadiness,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Muskelstatistiken',
      hint: 'Übersicht über die Bereitschaft der Muskelgruppen',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.surfaceVariant.withValues(alpha: 0.9),
              AppColors.surfaceVariant.withValues(alpha: 0.7),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.surfaceVariant.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Overall readiness indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    gradient: _getReadinessGradient(overallReadiness.round()),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Bereitschaft: ${overallReadiness.round()}%',
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Muscle counts
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatChip('Bereit', freshMuscles, AppColors.success),
                _buildStatChip('Mittel', readyMuscles, AppColors.primary),
                _buildStatChip('Müde', fatiguedMuscles, AppColors.error),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, int count, Color color) {
    return Semantics(
      label: '$count $label Muskelgruppen',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(width: 2),
            Flexible(
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  fontSize: 10,
                  color: AppColors.textSecondary,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gets gradient based on overall readiness level
  LinearGradient _getReadinessGradient(int readiness) {
    if (readiness >= 90) {
      return const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
      );
    } else if (readiness >= 75) {
      return const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
      );
    } else if (readiness >= 45) {
      return const LinearGradient(
        colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
      );
    } else {
      return const LinearGradient(
        colors: [Color(0xFFF44336), Color(0xFFE57373)],
      );
    }
  }
}
