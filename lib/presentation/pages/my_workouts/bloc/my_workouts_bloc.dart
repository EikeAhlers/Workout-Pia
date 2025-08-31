import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/repositories/workout_repository.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../../domain/entities/workout.dart';

import '../../../../domain/entities/exercise_muscle_mapping.dart';
import 'my_workouts_event.dart';
import 'my_workouts_state.dart';

class MyWorkoutsBloc extends Bloc<MyWorkoutsEvent, MyWorkoutsState> {
  final WorkoutRepository workoutRepository;
  final MuscleTrackingService muscleTrackingService;

  MyWorkoutsBloc({
    required this.workoutRepository,
    required this.muscleTrackingService,
  }) : super(MyWorkoutsInitial()) {
    on<LoadMyWorkouts>(_onLoadMyWorkouts);
    on<FilterWorkouts>(_onFilterWorkouts);
    on<DeleteWorkout>(_onDeleteWorkout);
    on<DuplicateWorkout>(_onDuplicateWorkout);
    on<RefreshMyWorkouts>(_onRefreshMyWorkouts);
  }

  Future<void> _onLoadMyWorkouts(
    LoadMyWorkouts event,
    Emitter<MyWorkoutsState> emit,
  ) async {
    try {
      emit(MyWorkoutsLoading());

      // Load custom workouts
      final customWorkouts = await workoutRepository.getCustomWorkouts();

      // Load muscle groups and exercise mappings
      final muscleGroups = muscleTrackingService.getAllMuscleGroups();
      final exerciseMappings = muscleTrackingService.getAllExerciseMappings();

      emit(MyWorkoutsLoaded(
        workouts: customWorkouts,
        filteredWorkouts: customWorkouts,
        muscleGroups: muscleGroups,
        exerciseMappings: exerciseMappings,
      ));
    } catch (e) {
      emit(MyWorkoutsError('Fehler beim Laden der Workouts: $e'));
    }
  }

  Future<void> _onFilterWorkouts(
    FilterWorkouts event,
    Emitter<MyWorkoutsState> emit,
  ) async {
    if (state is MyWorkoutsLoaded) {
      final currentState = state as MyWorkoutsLoaded;

      List<Workout> filteredWorkouts = List.from(currentState.workouts);

      // Filter by category
      if (event.category != null) {
        filteredWorkouts = filteredWorkouts
            .where((workout) => workout.category == event.category)
            .toList();
      }

      // Filter by muscle group
      if (event.muscleGroup != null) {
        filteredWorkouts = filteredWorkouts.where((workout) {
          return _workoutTargetsMuscleGroup(
              workout, event.muscleGroup!, currentState.exerciseMappings);
        }).toList();
      }

      // Filter by search query
      if (event.searchQuery.isNotEmpty) {
        final query = event.searchQuery.toLowerCase();
        filteredWorkouts = filteredWorkouts.where((workout) {
          return workout.name.toLowerCase().contains(query) ||
              workout.description.toLowerCase().contains(query) ||
              workout.exercises.any((exercise) =>
                  exercise.name.toLowerCase().contains(query) ||
                  exercise.description.toLowerCase().contains(query));
        }).toList();
      }

      emit(currentState.copyWith(filteredWorkouts: filteredWorkouts));
    }
  }

  Future<void> _onDeleteWorkout(
    DeleteWorkout event,
    Emitter<MyWorkoutsState> emit,
  ) async {
    try {
      if (state is MyWorkoutsLoaded) {
        final currentState = state as MyWorkoutsLoaded;

        // Find the workout to get its name for the success message
        final workoutToDelete = currentState.workouts.firstWhere(
          (workout) => workout.id == event.workoutId,
        );

        // Delete the workout
        await workoutRepository.deleteCustomWorkout(event.workoutId);

        // Update the state
        final updatedWorkouts = currentState.workouts
            .where((workout) => workout.id != event.workoutId)
            .toList();

        final updatedFilteredWorkouts = currentState.filteredWorkouts
            .where((workout) => workout.id != event.workoutId)
            .toList();

        emit(WorkoutDeleted(workoutToDelete.name));

        emit(currentState.copyWith(
          workouts: updatedWorkouts,
          filteredWorkouts: updatedFilteredWorkouts,
        ));
      }
    } catch (e) {
      emit(MyWorkoutsError('Fehler beim Löschen des Workouts: $e'));
    }
  }

  Future<void> _onDuplicateWorkout(
    DuplicateWorkout event,
    Emitter<MyWorkoutsState> emit,
  ) async {
    try {
      if (state is MyWorkoutsLoaded) {
        final currentState = state as MyWorkoutsLoaded;

        // Save the duplicated workout
        await workoutRepository.saveCustomWorkout(event.workout);

        // Update the state
        final updatedWorkouts = [...currentState.workouts, event.workout];
        final updatedFilteredWorkouts = [
          ...currentState.filteredWorkouts,
          event.workout
        ];

        emit(currentState.copyWith(
          workouts: updatedWorkouts,
          filteredWorkouts: updatedFilteredWorkouts,
        ));

        // Show success message
        emit(WorkoutDuplicated(event.workout.name));

        emit(currentState.copyWith(
          workouts: updatedWorkouts,
          filteredWorkouts: updatedFilteredWorkouts,
        ));
      }
    } catch (e) {
      emit(MyWorkoutsError('Fehler beim Duplizieren des Workouts: $e'));
    }
  }

  Future<void> _onRefreshMyWorkouts(
    RefreshMyWorkouts event,
    Emitter<MyWorkoutsState> emit,
  ) async {
    add(LoadMyWorkouts());
  }

  bool _workoutTargetsMuscleGroup(
    Workout workout,
    String muscleGroupId,
    Map<String, ExerciseMuscleMapping> exerciseMappings,
  ) {
    for (final exercise in workout.exercises) {
      final mapping = exerciseMappings[exercise.id];
      if (mapping != null && mapping.muscleWeights.containsKey(muscleGroupId)) {
        return true;
      }
    }
    return false;
  }
}
