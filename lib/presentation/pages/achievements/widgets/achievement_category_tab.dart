import 'package:flutter/material.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/achievement.dart';

class AchievementCategoryTab extends StatelessWidget {
  final AchievementCategory category;
  final int unlockedCount;
  final int totalCount;

  const AchievementCategoryTab({
    Key? key,
    required this.category,
    required this.unlockedCount,
    required this.totalCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            _getCategoryDisplayName(category),
            style: AppTextStyles.caption.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '$unlockedCount/$totalCount',
            style: AppTextStyles.caption.copyWith(
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryDisplayName(AchievementCategory category) {
    switch (category) {
      case AchievementCategory.streaks:
        return 'Serien';
      case AchievementCategory.workouts:
        return 'Trainings';
      case AchievementCategory.milestones:
        return 'Meilensteine';
      case AchievementCategory.special:
        return 'Spezial';
    }
  }
}
