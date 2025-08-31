import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/get_user_progress.dart';
import '../../../../domain/usecases/get_workouts_by_category.dart';
import '../../../../domain/usecases/get_random_workout.dart';
import '../../../../domain/entities/workout_category.dart';
import '../../../../domain/entities/workout.dart';
import '../../../../domain/repositories/workout_repository.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/services/muscle_tracking_service.dart'; // Added import

import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final GetUserProgress getUserProgress;
  final GetWorkoutsByCategory getWorkoutsByCategory;
  final GetRandomWorkout getRandomWorkout;
  final MuscleTrackingService _muscleTrackingService; // Added

  HomeBloc({
    required this.getUserProgress,
    required this.getWorkoutsByCategory,
    required this.getRandomWorkout,
  })  : _muscleTrackingService = sl<MuscleTrackingService>(), // Added
        super(HomeInitial()) {
    on<LoadHomeData>(_onLoadHomeData);
    on<SelectWorkoutCategory>(_onSelectWorkoutCategory);
    on<SelectCustomWorkout>(_onSelectCustomWorkout);
    on<StartRandomWorkout>(_onStartRandomWorkout);
    on<RefreshProgress>(_onRefreshProgress);
  }

  Future<void> _onLoadHomeData(
    LoadHomeData event,
    Emitter<HomeState> emit,
  ) async {
    try {
      emit(HomeLoading());

      // Get user progress
      final userProgress = await getUserProgress();

      // Get exercise mappings and all muscle groups
      final exerciseMappings = _muscleTrackingService.getAllExerciseMappings();
      final allMuscleGroups = _muscleTrackingService.getAllMuscleGroups();

      // Get featured workouts (one from each category)
      final fullBodyWorkouts =
          await getWorkoutsByCategory(WorkoutCategory.fullBody);
      final absWorkouts = await getWorkoutsByCategory(WorkoutCategory.abs);
      final legsWorkouts = await getWorkoutsByCategory(WorkoutCategory.legs);

      final featuredWorkouts = [
        if (fullBodyWorkouts.isNotEmpty) fullBodyWorkouts.first,
        if (absWorkouts.isNotEmpty) absWorkouts.first,
        if (legsWorkouts.isNotEmpty) legsWorkouts.first,
      ];

      // Get sample workouts for each category
      final sampleWorkouts = <WorkoutCategory, Workout>{};
      for (final category in WorkoutCategory.values) {
        final workouts = await getWorkoutsByCategory(category);
        if (workouts.isNotEmpty) {
          sampleWorkouts[category] = workouts.first;
        }
      }

      // Get custom workouts (with error handling)
      List<Workout> customWorkouts = [];
      try {
        final workoutRepo = sl<WorkoutRepository>();
        customWorkouts = await workoutRepo.getCustomWorkouts();
      } catch (e) {
        print('Error loading custom workouts: $e');
        // Continue without custom workouts
      }

      emit(HomeLoaded(
        userProgress: userProgress,
        featuredWorkouts: featuredWorkouts,
        customWorkouts: customWorkouts,
        hasWorkedOutToday: userProgress.hasWorkedOutToday,
        exerciseMappings: exerciseMappings,
        allMuscleGroups: allMuscleGroups,
        sampleWorkouts: sampleWorkouts, // Added
      ));
    } catch (e) {
      print('Home loading error: $e');
      emit(HomeError('Fehler beim Laden der Daten. Bitte versuche es erneut.'));
    }
  }

  Future<void> _onSelectWorkoutCategory(
    SelectWorkoutCategory event,
    Emitter<HomeState> emit,
  ) async {
    try {
      if (event.category == WorkoutCategory.random) {
        final randomWorkout = await getRandomWorkout();
        emit(WorkoutSelected(randomWorkout));
      } else {
        final workouts = await getWorkoutsByCategory(event.category);
        if (workouts.isNotEmpty) {
          // For now, select the first workout in the category
          // Later we can add workout selection screen
          emit(WorkoutSelected(workouts.first));
        }
      }
    } catch (e) {
      emit(HomeError('Failed to select workout: ${e.toString()}'));
    }
  }

  Future<void> _onStartRandomWorkout(
    StartRandomWorkout event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final randomWorkout = await getRandomWorkout();
      emit(WorkoutSelected(randomWorkout));
    } catch (e) {
      emit(HomeError('Failed to start random workout: ${e.toString()}'));
    }
  }

  Future<void> _onSelectCustomWorkout(
    SelectCustomWorkout event,
    Emitter<HomeState> emit,
  ) async {
    emit(WorkoutSelected(event.workout));
  }

  Future<void> _onRefreshProgress(
    RefreshProgress event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      try {
        final userProgress = await getUserProgress();
        // Also refresh custom workouts (with error handling)
        List<Workout> customWorkouts = [];
        try {
          final workoutRepo = sl<WorkoutRepository>();
          customWorkouts = await workoutRepo.getCustomWorkouts();
        } catch (e) {
          print('Error refreshing custom workouts: $e');
          // Continue without custom workouts
        }

        emit(currentState.copyWith(
          userProgress: userProgress,
          customWorkouts: customWorkouts,
          hasWorkedOutToday: userProgress.hasWorkedOutToday,
        ));
      } catch (e) {
        emit(HomeError('Failed to refresh progress: ${e.toString()}'));
      }
    }
  }
}
