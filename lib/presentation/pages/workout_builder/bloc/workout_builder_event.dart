import 'package:equatable/equatable.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/workout.dart';

abstract class WorkoutBuilderEvent extends Equatable {
  const WorkoutBuilderEvent();

  @override
  List<Object?> get props => [];
}

class LoadExerciseLibrary extends WorkoutBuilderEvent {}

class LoadExistingWorkout extends WorkoutBuilderEvent {
  final Workout workout;

  const LoadExistingWorkout(this.workout);

  @override
  List<Object?> get props => [workout];
}

class ToggleExercise extends WorkoutBuilderEvent {
  final Exercise exercise;

  const ToggleExercise(this.exercise);

  @override
  List<Object?> get props => [exercise];
}

class RemoveExercise extends WorkoutBuilderEvent {
  final Exercise exercise;

  const RemoveExercise(this.exercise);

  @override
  List<Object?> get props => [exercise];
}

class ReorderExercises extends WorkoutBuilderEvent {
  final int oldIndex;
  final int newIndex;

  const ReorderExercises(this.oldIndex, this.newIndex);

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

class SaveWorkout extends WorkoutBuilderEvent {
  final Workout workout;

  const SaveWorkout(this.workout);

  @override
  List<Object?> get props => [workout];
}
