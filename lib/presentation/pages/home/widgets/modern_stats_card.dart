import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../widgets/app_card.dart';

class ModernStatsCard extends StatelessWidget {
  final int workoutsThisWeek;
  final int totalWorkouts;

  const ModernStatsCard({
    Key? key,
    required this.workoutsThisWeek,
    required this.totalWorkouts,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: _buildStatColumn(
              'Trainings',
              '$workoutsThisWeek',
              'Diese Woche',
              Icons.fitness_center_rounded,
              AppColors.primary,
            ),
          ),
          Container(
            width: 1,
            height: 60,
            color: AppColors.surfaceVariant,
          ),
          Expanded(
            child: _buildStatColumn(
              'Gesamt',
              '$totalWorkouts',
              'Alle Trainings',
              Icons.trending_up_rounded,
              AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(
    String title,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            size: 24,
            color: color,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          value,
          style: AppTextStyles.displayMedium.copyWith(
            fontSize: 28,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: AppTextStyles.body1.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          subtitle,
          style: AppTextStyles.caption,
        ),
      ],
    );
  }
}
