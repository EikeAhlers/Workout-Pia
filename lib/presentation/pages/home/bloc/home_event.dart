import 'package:equatable/equatable.dart';
import '../../../../domain/entities/workout_category.dart';
import '../../../../domain/entities/workout.dart';

abstract class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object> get props => [];
}

class LoadHomeData extends HomeEvent {}

class SelectWorkoutCategory extends HomeEvent {
  final WorkoutCategory category;

  const SelectWorkoutCategory(this.category);

  @override
  List<Object> get props => [category];
}

class SelectCustomWorkout extends HomeEvent {
  final Workout workout;

  const SelectCustomWorkout(this.workout);

  @override
  List<Object> get props => [workout];
}

class StartRandomWorkout extends HomeEvent {}

class RefreshProgress extends HomeEvent {}
