import 'package:equatable/equatable.dart';
import '../../../../domain/entities/user_progress.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart'; // Added
import '../../../../domain/entities/muscle_group.dart'; // Added
import '../../../../domain/entities/workout_category.dart'; // Added

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final UserProgress userProgress;
  final List<Workout> featuredWorkouts;
  final List<Workout> customWorkouts;
  final bool hasWorkedOutToday;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;
  final Map<String, MuscleGroup> allMuscleGroups;
  final Map<WorkoutCategory, Workout> sampleWorkouts; // Added

  const HomeLoaded({
    required this.userProgress,
    required this.featuredWorkouts,
    required this.customWorkouts,
    required this.hasWorkedOutToday,
    required this.exerciseMappings,
    required this.allMuscleGroups,
    required this.sampleWorkouts, // Added
  });

  @override
  List<Object?> get props => [
        userProgress,
        featuredWorkouts,
        customWorkouts,
        hasWorkedOutToday,
        exerciseMappings,
        allMuscleGroups,
        sampleWorkouts, // Added
      ];

  HomeLoaded copyWith({
    UserProgress? userProgress,
    List<Workout>? featuredWorkouts,
    List<Workout>? customWorkouts,
    bool? hasWorkedOutToday,
    Map<String, ExerciseMuscleMapping>? exerciseMappings,
    Map<String, MuscleGroup>? allMuscleGroups,
    Map<WorkoutCategory, Workout>? sampleWorkouts, // Added
  }) {
    return HomeLoaded(
      userProgress: userProgress ?? this.userProgress,
      featuredWorkouts: featuredWorkouts ?? this.featuredWorkouts,
      customWorkouts: customWorkouts ?? this.customWorkouts,
      hasWorkedOutToday: hasWorkedOutToday ?? this.hasWorkedOutToday,
      exerciseMappings: exerciseMappings ?? this.exerciseMappings,
      allMuscleGroups: allMuscleGroups ?? this.allMuscleGroups,
      sampleWorkouts: sampleWorkouts ?? this.sampleWorkouts,
    );
  }
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object> get props => [message];
}

class WorkoutSelected extends HomeState {
  final Workout workout;

  const WorkoutSelected(this.workout);

  @override
  List<Object> get props => [workout];
}
