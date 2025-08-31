enum WorkoutCategory { fullBody, abs, legs, random }

extension WorkoutCategoryExtension on WorkoutCategory {
  String get name {
    switch (this) {
      case WorkoutCategory.fullBody:
        return 'Ganzkörper';
      case WorkoutCategory.abs:
        return 'Bauch';
      case WorkoutCategory.legs:
        return 'Beine';
      case WorkoutCategory.random:
        return 'Zufällig';
    }
  }

  String get displayName => name;

  String get description {
    switch (this) {
      case WorkoutCategory.fullBody:
        return 'Ganzkörpertraining für alle Muskelgruppen';
      case WorkoutCategory.abs:
        return 'Bauchmuskel-Training für einen starken Core';
      case WorkoutCategory.legs:
        return 'Beintraining für stärkere Beine';
      case WorkoutCategory.random:
        return 'Überraschungstraining mit verschiedenen Übungen';
    }
  }
}
