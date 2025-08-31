import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/user_progress.dart';
import '../../../widgets/progress_ring.dart';
import '../../../widgets/app_card.dart';

class ProgressOverview extends StatelessWidget {
  final UserProgress userProgress;

  const ProgressOverview({
    Key? key,
    required this.userProgress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          // Progress Ring
          ProgressRing(
            progress: _getStreakProgress(),
            size: 80,
            strokeWidth: 6,
            progressColor: AppColors.accent,
            centerText: '${userProgress.currentStreak}',
          ),
          const SizedBox(width: 16),
          // Progress Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktuelle Serie',
                  style: AppTextStyles.body2,
                ),
                const SizedBox(height: 4),
                Text(
                  '${userProgress.currentStreak} ${userProgress.currentStreak == 1 ? 'Tag' : 'Tage'}',
                  style: AppTextStyles.headline3.copyWith(
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStatItem(
                      'Gesamt',
                      '${userProgress.totalWorkouts}',
                      Icons.fitness_center,
                    ),
                    const SizedBox(width: 16),
                    _buildStatItem(
                      'Beste',
                      '${userProgress.longestStreak}',
                      Icons.emoji_events,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: 4),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppTextStyles.body1.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      ],
    );
  }

  double _getStreakProgress() {
    if (userProgress.currentStreak == 0) return 0.0;
    // Show progress based on current streak, with a max visual of 30 days
    final maxVisualStreak = 30;
    return (userProgress.currentStreak / maxVisualStreak).clamp(0.0, 1.0);
  }
}
