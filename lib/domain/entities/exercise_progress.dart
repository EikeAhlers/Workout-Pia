import 'package:equatable/equatable.dart';

class ExerciseProgress extends Equatable {
  final String exerciseId;
  final bool completed;
  final int secondsCompleted;
  final DateTime startTime;
  final DateTime? endTime;

  const ExerciseProgress({
    required this.exerciseId,
    required this.completed,
    required this.secondsCompleted,
    required this.startTime,
    this.endTime,
  });

  @override
  List<Object?> get props => [
        exerciseId,
        completed,
        secondsCompleted,
        startTime,
        endTime,
      ];

  ExerciseProgress copyWith({
    String? exerciseId,
    bool? completed,
    int? secondsCompleted,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return ExerciseProgress(
      exerciseId: exerciseId ?? this.exerciseId,
      completed: completed ?? this.completed,
      secondsCompleted: secondsCompleted ?? this.secondsCompleted,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'completed': completed,
      'secondsCompleted': secondsCompleted,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
    };
  }

  factory ExerciseProgress.fromJson(Map<String, dynamic> json) {
    return ExerciseProgress(
      exerciseId: json['exerciseId'] as String,
      completed: json['completed'] as bool,
      secondsCompleted: json['secondsCompleted'] as int,
      startTime: DateTime.parse(json['startTime'] as String),
      endTime: json['endTime'] != null
          ? DateTime.parse(json['endTime'] as String)
          : null,
    );
  }
}
