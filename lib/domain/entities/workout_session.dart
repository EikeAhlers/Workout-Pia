import 'package:equatable/equatable.dart';
import 'exercise_progress.dart';

class WorkoutSession extends Equatable {
  final String id;
  final String workoutId;
  final DateTime startTime;
  final DateTime? endTime;
  final bool completed;
  final int caloriesBurned;
  final List<ExerciseProgress> exerciseProgress;

  const WorkoutSession({
    required this.id,
    required this.workoutId,
    required this.startTime,
    this.endTime,
    required this.completed,
    required this.caloriesBurned,
    required this.exerciseProgress,
  });

  @override
  List<Object?> get props => [
        id,
        workoutId,
        startTime,
        endTime,
        completed,
        caloriesBurned,
        exerciseProgress,
      ];

  WorkoutSession copyWith({
    String? id,
    String? workoutId,
    DateTime? startTime,
    DateTime? endTime,
    bool? completed,
    int? caloriesBurned,
    List<ExerciseProgress>? exerciseProgress,
  }) {
    return WorkoutSession(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      completed: completed ?? this.completed,
      caloriesBurned: caloriesBurned ?? this.caloriesBurned,
      exerciseProgress: exerciseProgress ?? this.exerciseProgress,
    );
  }

  Duration get duration {
    if (endTime != null) {
      return endTime!.difference(startTime);
    }
    return DateTime.now().difference(startTime);
  }

  double get completionPercentage {
    if (exerciseProgress.isEmpty) return 0.0;
    final completedCount = exerciseProgress.where((e) => e.completed).length;
    return completedCount / exerciseProgress.length;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'workoutId': workoutId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'completed': completed,
      'caloriesBurned': caloriesBurned,
      'exerciseProgress': exerciseProgress.map((e) => e.toJson()).toList(),
    };
  }

  factory WorkoutSession.fromJson(Map<String, dynamic> json) {
    return WorkoutSession(
      id: json['id'] as String,
      workoutId: json['workoutId'] as String,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
      completed: json['completed'] as bool,
      caloriesBurned: json['caloriesBurned'] as int,
      exerciseProgress: (json['exerciseProgress'] as List? ?? [])
          .map((e) =>
              ExerciseProgress.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
    );
  }
}
