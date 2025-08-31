import 'package:equatable/equatable.dart';

enum FitnessLevel { BEGINNER, INTERMEDIATE, ADVANCED }

enum Gender { MALE, FEMALE }

class UserProfile extends Equatable {
  final String id;
  final int age;
  final double averageSleepHours;
  final FitnessLevel fitnessLevel;
  final Gender gender;

  const UserProfile({
    required this.id,
    required this.age,
    required this.averageSleepHours,
    required this.fitnessLevel,
    required this.gender,
  });

  @override
  List<Object?> get props => [id, age, averageSleepHours, fitnessLevel, gender];

  UserProfile copyWith({
    String? id,
    int? age,
    double? averageSleepHours,
    FitnessLevel? fitnessLevel,
    Gender? gender,
  }) {
    return UserProfile(
      id: id ?? this.id,
      age: age ?? this.age,
      averageSleepHours: averageSleepHours ?? this.averageSleepHours,
      fitnessLevel: fitnessLevel ?? this.fitnessLevel,
      gender: gender ?? this.gender,
    );
  }

  // Add toJson and fromJson if serialization is needed, for now keeping it simple.
}
