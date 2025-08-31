import 'package:equatable/equatable.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';

abstract class MyWorkoutsState extends Equatable {
  const MyWorkoutsState();

  @override
  List<Object?> get props => [];
}

class MyWorkoutsInitial extends MyWorkoutsState {}

class MyWorkoutsLoading extends MyWorkoutsState {}

class MyWorkoutsLoaded extends MyWorkoutsState {
  final List<Workout> workouts;
  final List<Workout> filteredWorkouts;
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;

  const MyWorkoutsLoaded({
    required this.workouts,
    required this.filteredWorkouts,
    required this.muscleGroups,
    required this.exerciseMappings,
  });

  @override
  List<Object> get props =>
      [workouts, filteredWorkouts, muscleGroups, exerciseMappings];

  MyWorkoutsLoaded copyWith({
    List<Workout>? workouts,
    List<Workout>? filteredWorkouts,
    Map<String, MuscleGroup>? muscleGroups,
    Map<String, ExerciseMuscleMapping>? exerciseMappings,
  }) {
    return MyWorkoutsLoaded(
      workouts: workouts ?? this.workouts,
      filteredWorkouts: filteredWorkouts ?? this.filteredWorkouts,
      muscleGroups: muscleGroups ?? this.muscleGroups,
      exerciseMappings: exerciseMappings ?? this.exerciseMappings,
    );
  }
}

class MyWorkoutsError extends MyWorkoutsState {
  final String message;

  const MyWorkoutsError(this.message);

  @override
  List<Object> get props => [message];
}

class WorkoutDeleted extends MyWorkoutsState {
  final String workoutName;

  const WorkoutDeleted(this.workoutName);

  @override
  List<Object> get props => [workoutName];
}

class WorkoutDuplicated extends MyWorkoutsState {
  final String workoutName;

  const WorkoutDuplicated(this.workoutName);

  @override
  List<Object> get props => [workoutName];
}
