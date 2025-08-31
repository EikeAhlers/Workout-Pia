import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/workout_category.dart';
import '../../../widgets/app_card.dart';

class WorkoutCategoryCard extends StatelessWidget {
  final WorkoutCategory category;
  final VoidCallback onTap;
  final IconData icon;
  final Color color;

  const WorkoutCategoryCard({
    Key? key,
    required this.category,
    required this.onTap,
    required this.icon,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            category.displayName,
            style: AppTextStyles.headline3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            category.description,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class WorkoutCategoryIcons {
  static IconData getIcon(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return Icons.fitness_center;
      case WorkoutCategory.abs:
        return Icons.accessibility_new;
      case WorkoutCategory.legs:
        return Icons.directions_run;
      case WorkoutCategory.random:
        return Icons.shuffle;
    }
  }

  static Color getColor(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return AppColors.primary;
      case WorkoutCategory.abs:
        return AppColors.accent;
      case WorkoutCategory.legs:
        return AppColors.secondary;
      case WorkoutCategory.random:
        return AppColors.warning;
    }
  }
}
