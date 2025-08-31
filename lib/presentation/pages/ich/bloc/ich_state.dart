import 'package:equatable/equatable.dart';

import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart'; // Added
import '../../../../domain/entities/exercise.dart'; // Added

abstract class IchState extends Equatable {
  const IchState();

  @override
  List<Object?> get props => [];
}

/// Initial loading state
class IchLoading extends IchState {
  const IchLoading();
}

/// Error state
class IchError extends IchState {
  final String message;

  const IchError({required this.message});

  @override
  List<Object?> get props => [message];
}

/// Successfully loaded state
class IchLoaded extends IchState {
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, ExerciseMuscleMapping> exerciseMappings;
  final Map<String, Exercise> allExercises;
  final Map<MuscleGroupCategory, double> readinessSummary;
  final List<Workout> recommendedWorkouts;
  final String recommendationText;
  final bool isMale;
  final bool hasRecommendedWorkout;
  final List<String> recommendedMuscleGroups; // Added

  const IchLoaded({
    required this.muscleStates,
    required this.muscleGroups,
    required this.exerciseMappings,
    required this.allExercises,
    required this.readinessSummary,
    required this.recommendedWorkouts,
    required this.recommendationText,
    required this.isMale,
    required this.hasRecommendedWorkout,
    required this.recommendedMuscleGroups, // Added
  });

  IchLoaded copyWith({
    Map<String, MuscleGroup>? muscleGroups,
    Map<String, MuscleState>? muscleStates,
    Map<String, ExerciseMuscleMapping>? exerciseMappings,
    Map<String, Exercise>? allExercises,
    Map<MuscleGroupCategory, double>? readinessSummary,
    String? recommendationText,
    List<String>? recommendedMuscleGroups,
    List<Workout>? recommendedWorkouts,
    bool? hasRecommendedWorkout,
    bool? isMale,
  }) {
    return IchLoaded(
      muscleGroups: muscleGroups ?? this.muscleGroups,
      muscleStates: muscleStates ?? this.muscleStates,
      exerciseMappings: exerciseMappings ?? this.exerciseMappings,
      allExercises: allExercises ?? this.allExercises,
      readinessSummary: readinessSummary ?? this.readinessSummary,
      recommendationText: recommendationText ?? this.recommendationText,
      recommendedMuscleGroups:
          recommendedMuscleGroups ?? this.recommendedMuscleGroups,
      recommendedWorkouts: recommendedWorkouts ?? this.recommendedWorkouts,
      hasRecommendedWorkout:
          hasRecommendedWorkout ?? this.hasRecommendedWorkout,
      isMale: isMale ?? this.isMale,
    );
  }

  @override
  List<Object?> get props => [
        muscleStates,
        muscleGroups,
        exerciseMappings,
        allExercises,
        readinessSummary,
        recommendedWorkouts,
        recommendationText,
        isMale,
        hasRecommendedWorkout,
        recommendedMuscleGroups,
      ];
}
