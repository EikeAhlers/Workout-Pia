enum ExerciseCategory { fullBody, abs, legs, arms, cardio }

extension ExerciseCategoryExtension on ExerciseCategory {
  String get name {
    switch (this) {
      case ExerciseCategory.fullBody:
        return 'Full Body';
      case ExerciseCategory.abs:
        return 'Abs';
      case ExerciseCategory.legs:
        return 'Legs';
      case ExerciseCategory.arms:
        return 'Arms';
      case ExerciseCategory.cardio:
        return 'Cardio';
    }
  }

  String get displayName => name;
}
