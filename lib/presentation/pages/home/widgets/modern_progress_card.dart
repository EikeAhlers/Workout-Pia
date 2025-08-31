import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/user_progress.dart';
import '../../../widgets/app_card.dart';

class ModernProgressCard extends StatelessWidget {
  final UserProgress userProgress;

  const ModernProgressCard({
    Key? key,
    required this.userProgress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          // Large streak number with modern styling
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  AppColors.primaryLight,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '${userProgress.currentStreak}',
                style: AppTextStyles.displayMedium.copyWith(
                  color: AppColors.surface,
                  fontSize: 32,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),

          // Progress info with better hierarchy
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktuelle Serie',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: 4),
                Text(
                  '${userProgress.currentStreak} ${userProgress.currentStreak == 1 ? 'Tag' : 'Tage'}',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 16),

                // Stats row with flexible layout to prevent overflow
                Row(
                  children: [
                    Flexible(
                      child: _buildStatItem(
                        'Gesamt',
                        '${userProgress.totalWorkouts}',
                        Icons.fitness_center_rounded,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Flexible(
                      child: _buildStatItem(
                        'Beste Serie',
                        '${userProgress.longestStreak}',
                        Icons.emoji_events_rounded,
                      ),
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
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 16,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppTextStyles.headline3.copyWith(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                label,
                style: AppTextStyles.caption,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
