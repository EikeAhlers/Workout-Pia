import 'package:equatable/equatable.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/workout_category.dart';

abstract class MyWorkoutsEvent extends Equatable {
  const MyWorkoutsEvent();

  @override
  List<Object?> get props => [];
}

class LoadMyWorkouts extends MyWorkoutsEvent {}

class RefreshMyWorkouts extends MyWorkoutsEvent {}

class FilterWorkouts extends MyWorkoutsEvent {
  final WorkoutCategory? category;
  final String? muscleGroup;
  final String searchQuery;

  const FilterWorkouts({
    this.category,
    this.muscleGroup,
    required this.searchQuery,
  });

  @override
  List<Object?> get props => [category, muscleGroup, searchQuery];
}

class DeleteWorkout extends MyWorkoutsEvent {
  final String workoutId;

  const DeleteWorkout(this.workoutId);

  @override
  List<Object> get props => [workoutId];
}

class DuplicateWorkout extends MyWorkoutsEvent {
  final Workout workout;

  const DuplicateWorkout(this.workout);

  @override
  List<Object> get props => [workout];
}
