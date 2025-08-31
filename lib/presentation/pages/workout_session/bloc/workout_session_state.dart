import 'package:equatable/equatable.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/workout_session.dart';
import '../../../../domain/entities/exercise.dart';

enum WorkoutPhase { exercise, rest, completed }

enum WorkoutStatus { notStarted, running, paused, completed }

abstract class WorkoutSessionState extends Equatable {
  const WorkoutSessionState();

  @override
  List<Object?> get props => [];
}

class WorkoutSessionInitial extends WorkoutSessionState {}

class WorkoutSessionLoading extends WorkoutSessionState {}

class WorkoutSessionActive extends WorkoutSessionState {
  final Workout workout;
  final WorkoutSession session;
  final int currentExerciseIndex;
  final Exercise currentExercise;
  final WorkoutPhase phase;
  final WorkoutStatus status;
  final int remainingSeconds;
  final int totalElapsedSeconds;
  final double progress;
  final int totalWorkoutSeconds;

  const WorkoutSessionActive({
    required this.workout,
    required this.session,
    required this.currentExerciseIndex,
    required this.currentExercise,
    required this.phase,
    required this.status,
    required this.remainingSeconds,
    required this.totalElapsedSeconds,
    required this.progress,
    required this.totalWorkoutSeconds,
  });

  @override
  List<Object?> get props => [
        workout,
        session,
        currentExerciseIndex,
        currentExercise,
        phase,
        status,
        remainingSeconds,
        totalElapsedSeconds,
        progress,
        totalWorkoutSeconds,
      ];

  WorkoutSessionActive copyWith({
    Workout? workout,
    WorkoutSession? session,
    int? currentExerciseIndex,
    Exercise? currentExercise,
    WorkoutPhase? phase,
    WorkoutStatus? status,
    int? remainingSeconds,
    int? totalElapsedSeconds,
    double? progress,
    int? totalWorkoutSeconds,
  }) {
    return WorkoutSessionActive(
      workout: workout ?? this.workout,
      session: session ?? this.session,
      currentExerciseIndex: currentExerciseIndex ?? this.currentExerciseIndex,
      currentExercise: currentExercise ?? this.currentExercise,
      phase: phase ?? this.phase,
      status: status ?? this.status,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      totalElapsedSeconds: totalElapsedSeconds ?? this.totalElapsedSeconds,
      progress: progress ?? this.progress,
      totalWorkoutSeconds: totalWorkoutSeconds ?? this.totalWorkoutSeconds,
    );
  }

  bool get isLastExercise =>
      currentExerciseIndex >= workout.exercises.length - 1;
  bool get isPaused => status == WorkoutStatus.paused;
  bool get isRunning => status == WorkoutStatus.running;
  bool get isCompleted => status == WorkoutStatus.completed;

  String get phaseText {
    switch (phase) {
      case WorkoutPhase.exercise:
        return 'ÜBUNG';
      case WorkoutPhase.rest:
        return 'PAUSE';
      case WorkoutPhase.completed:
        return 'ABGESCHLOSSEN';
    }
  }

  String get exercisePosition =>
      '${currentExerciseIndex + 1} von ${workout.exercises.length}';
}

class WorkoutSessionCompleted extends WorkoutSessionState {
  final Workout workout;
  final WorkoutSession session;
  final int totalCaloriesBurned;
  final Duration totalDuration;

  const WorkoutSessionCompleted({
    required this.workout,
    required this.session,
    required this.totalCaloriesBurned,
    required this.totalDuration,
  });

  @override
  List<Object> get props =>
      [workout, session, totalCaloriesBurned, totalDuration];
}

class WorkoutSessionError extends WorkoutSessionState {
  final String message;

  const WorkoutSessionError(this.message);

  @override
  List<Object> get props => [message];
}
