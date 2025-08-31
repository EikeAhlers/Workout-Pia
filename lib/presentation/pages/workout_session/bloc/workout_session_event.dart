import 'package:equatable/equatable.dart';
import '../../../../domain/entities/workout.dart';

abstract class WorkoutSessionEvent extends Equatable {
  const WorkoutSessionEvent();

  @override
  List<Object> get props => [];
}

class StartWorkoutSessionEvent extends WorkoutSessionEvent {
  final Workout workout;

  const StartWorkoutSessionEvent(this.workout);

  @override
  List<Object> get props => [workout];
}

class PauseWorkout extends WorkoutSessionEvent {}

class ResumeWorkout extends WorkoutSessionEvent {}

class NextExercise extends WorkoutSessionEvent {}

class PreviousExercise extends WorkoutSessionEvent {}

class CompleteExercise extends WorkoutSessionEvent {}

class CompleteWorkout extends WorkoutSessionEvent {}

class ExitWorkout extends WorkoutSessionEvent {}

class UpdateTimer extends WorkoutSessionEvent {
  final int remainingSeconds;

  const UpdateTimer(this.remainingSeconds);

  @override
  List<Object> get props => [remainingSeconds];
}
