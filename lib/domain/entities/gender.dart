enum Gender { male, female }

extension GenderExtension on Gender {
  String get name {
    switch (this) {
      case Gender.male:
        return 'Männlich';
      case Gender.female:
        return 'Weiblich';
    }
  }

  String get displayName => name;

  String get description {
    switch (this) {
      case Gender.male:
        return 'Männlicher Avatar wird angezeigt';
      case Gender.female:
        return 'Weiblicher Avatar wird angezeigt';
    }
  }
}
