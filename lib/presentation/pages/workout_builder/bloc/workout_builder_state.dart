import 'package:equatable/equatable.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../domain/entities/muscle_group.dart';

abstract class WorkoutBuilderState extends Equatable {
  const WorkoutBuilderState();

  @override
  List<Object?> get props => [];
}

class WorkoutBuilderInitial extends WorkoutBuilderState {}

class WorkoutBuilderLoading extends WorkoutBuilderState {}

class WorkoutBuilderSaving extends WorkoutBuilderState {}

class WorkoutBuilderLoaded extends WorkoutBuilderState {
  final List<Exercise> exercises;
  final List<Exercise> selectedExercises;
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;

  const WorkoutBuilderLoaded({
    required this.exercises,
    required this.selectedExercises,
    required this.muscleGroups,
    required this.exerciseMappings,
  });

  @override
  List<Object?> get props =>
      [exercises, selectedExercises, muscleGroups, exerciseMappings];

  WorkoutBuilderLoaded copyWith({
    List<Exercise>? exercises,
    List<Exercise>? selectedExercises,
    Map<String, MuscleGroup>? muscleGroups,
    Map<String, ExerciseMuscleMapping>? exerciseMappings,
  }) {
    return WorkoutBuilderLoaded(
      exercises: exercises ?? this.exercises,
      selectedExercises: selectedExercises ?? this.selectedExercises,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      exerciseMappings: exerciseMappings ?? this.exerciseMappings,
    );
  }
}

class WorkoutSaved extends WorkoutBuilderState {
  final Workout workout;

  const WorkoutSaved(this.workout);

  @override
  List<Object?> get props => [workout];
}

class WorkoutBuilderError extends WorkoutBuilderState {
  final String message;

  const WorkoutBuilderError(this.message);

  @override
  List<Object?> get props => [message];
}
