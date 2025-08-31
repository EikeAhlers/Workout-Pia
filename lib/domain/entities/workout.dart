import 'package:equatable/equatable.dart';
import 'exercise.dart';
import 'workout_category.dart';
import 'muscle_group.dart'; // Added import
import 'exercise_muscle_mapping.dart'; // Added import

class Workout extends Equatable {
  final String id;
  final String name;
  final WorkoutCategory category;
  final List<Exercise> exercises;
  final int totalDurationMinutes;
  final String description;

  const Workout({
    required this.id,
    required this.name,
    required this.category,
    required this.exercises,
    required this.totalDurationMinutes,
    required this.description,
  });

  /// Infers the primary muscle group targeted by this workout.
  /// Returns null if no exercises or mappings are available.
  MuscleGroup? getPrimaryMuscleGroup(
      Map<String, ExerciseMuscleMapping> exerciseMappings,
      Map<String, MuscleGroup> allMuscleGroups) {
    final muscleHitCounts = <String, double>{};

    for (final exercise in exercises) {
      final mapping = exerciseMappings[exercise.id];
      if (mapping != null) {
        mapping.muscleWeights.forEach((muscleId, weight) {
          muscleHitCounts[muscleId] = (muscleHitCounts[muscleId] ?? 0) + weight;
        });
      }
    }

    if (muscleHitCounts.isEmpty) return null;

    // Find the muscle group with the highest hit count
    String? primaryMuscleId;
    double maxHitCount = 0.0;

    muscleHitCounts.forEach((muscleId, hitCount) {
      if (hitCount > maxHitCount) {
        maxHitCount = hitCount;
        primaryMuscleId = muscleId;
      }
    });

    return primaryMuscleId != null ? allMuscleGroups[primaryMuscleId] : null;
  }

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        exercises,
        totalDurationMinutes,
        description,
      ];

  Workout copyWith({
    String? id,
    String? name,
    WorkoutCategory? category,
    List<Exercise>? exercises,
    int? totalDurationMinutes,
    String? description,
  }) {
    return Workout(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      exercises: exercises ?? this.exercises,
      totalDurationMinutes: totalDurationMinutes ?? this.totalDurationMinutes,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.toString().split('.').last,
      'exercises': exercises.map((e) => e.toJson()).toList(),
      'totalDurationMinutes': totalDurationMinutes,
      'description': description,
    };
  }

  factory Workout.fromJson(Map<String, dynamic> json) {
    return Workout(
      id: json['id'] as String,
      name: json['name'] as String,
      category: WorkoutCategory.values.firstWhere(
        (e) => e.toString().split('.').last == json['category'],
        orElse: () => WorkoutCategory.fullBody,
      ),
      exercises: (json['exercises'] as List? ?? [])
          .map((e) => Exercise.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      totalDurationMinutes: json['totalDurationMinutes'] as int,
      description: json['description'] as String,
    );
  }
}
