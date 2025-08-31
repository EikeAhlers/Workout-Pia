import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

import '../../../../core/services/muscle_tracking_service.dart';
import '../../../../core/services/settings_service.dart';
import '../../../../core/services/workout_recommendation_service.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/gender.dart';
import '../../../../domain/repositories/workout_repository.dart';
import '../../../../domain/entities/exercise.dart'; // Added import
import '../../../../domain/entities/workout_category.dart'; // Added import
import '../../workout_session/workout_session_page.dart';
import 'ich_event.dart';
import 'ich_state.dart';

class IchBloc extends Bloc<IchEvent, IchState> {
  final MuscleTrackingService _muscleTrackingService;
  final SettingsService _settingsService;
  final WorkoutRecommendationService _workoutRecommendationService;
  final WorkoutRepository _workoutRepository;

  IchBloc()
      : _muscleTrackingService = sl<MuscleTrackingService>(),
        _settingsService = sl<SettingsService>(),
        _workoutRecommendationService = sl<WorkoutRecommendationService>(),
        _workoutRepository = sl<WorkoutRepository>(),
        super(const IchLoading()) {
    on<IchInitialize>(_onInitialize);
    on<IchRefresh>(_onRefresh);
    on<IchUpdateSoreness>(_onUpdateSoreness);
    on<IchStartRecommendedWorkout>(_onStartRecommendedWorkout);
    on<IchStartRandomWorkout>(_onStartRandomWorkout);
    on<IchUpdateGender>(_onUpdateGender);
  }

  Future<void> _onInitialize(
      IchInitialize event, Emitter<IchState> emit) async {
    try {
      emit(const IchLoading());

      // Initialize muscle tracking service
      await _muscleTrackingService.initialize();

      // Load data and generate recommendations
      await _loadDataAndEmit(emit);
    } catch (e) {
      emit(IchError(message: 'Fehler beim Laden der Muskeldaten: $e'));
    }
  }

  Future<void> _onRefresh(IchRefresh event, Emitter<IchState> emit) async {
    try {
      // Refresh readiness scores
      await _muscleTrackingService.refreshReadinessScores();

      // Reload data
      await _loadDataAndEmit(emit);
    } catch (e) {
      emit(IchError(message: 'Fehler beim Aktualisieren der Daten: $e'));
    }
  }

  Future<void> _onUpdateSoreness(
      IchUpdateSoreness event, Emitter<IchState> emit) async {
    try {
      // Update soreness in service
      await _muscleTrackingService.updateMusclesoreness(
        event.muscleGroupId,
        event.soreness,
      );

      // Reload data to reflect changes
      await _loadDataAndEmit(emit);
    } catch (e) {
      emit(IchError(
          message: 'Fehler beim Aktualisieren der Muskelschmerzen: $e'));
    }
  }

  Future<void> _onStartRecommendedWorkout(
      IchStartRecommendedWorkout event, Emitter<IchState> emit) async {
    try {
      // Generate a recommended workout based on muscle readiness
      final recommendedWorkout =
          await _workoutRecommendationService.generateRecommendedWorkout(
        targetDurationMinutes: 12, // Default to 12-minute workout
        maxExercises: 8,
      );

      if (recommendedWorkout != null) {
        // First save the recommended workout to local storage
        try {
          await _workoutRepository.saveCustomWorkout(recommendedWorkout);
          print('Saved recommended workout: ${recommendedWorkout.id}');
        } catch (e) {
          print('Failed to save recommended workout: $e');
          // If we can't save the workout, show error and return
          if (event.context != null) {
            ScaffoldMessenger.of(event.context!).showSnackBar(
              SnackBar(
                content: Text('Fehler beim Speichern des Trainings: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        // Navigate to workout session page
        if (event.context != null) {
          Navigator.of(event.context!).push(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  WorkoutSessionPage(workout: recommendedWorkout),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOut,
                  )),
                  child: child,
                );
              },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          );
        }
      } else {
        // If no recommended workout could be generated, start a random workout
        final randomWorkout = await _workoutRepository.getRandomWorkout();

        if (event.context != null) {
          Navigator.of(event.context!).push(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  WorkoutSessionPage(workout: randomWorkout),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                return SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(1.0, 0.0),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeInOut,
                  )),
                  child: child,
                );
              },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          );
        }
      }
    } catch (e) {
      // If error occurs, emit error state but don't break the UI
      print('Error starting recommended workout: $e');
      // Optionally show error to user
      if (event.context != null) {
        ScaffoldMessenger.of(event.context!).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Starten des Trainings: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _onStartRandomWorkout(
      IchStartRandomWorkout event, Emitter<IchState> emit) async {
    try {
      // Get a random workout
      final randomWorkout = await _workoutRepository.getRandomWorkout();

      // Navigate to workout session page
      if (event.context != null) {
        Navigator.of(event.context!).push(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                WorkoutSessionPage(workout: randomWorkout),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeInOut,
                )),
                child: child,
              );
            },
            transitionDuration: const Duration(milliseconds: 300),
          ),
        );
      }
    } catch (e) {
      // If error occurs, show error to user
      print('Error starting random workout: $e');
      if (event.context != null) {
        ScaffoldMessenger.of(event.context!).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Starten des Trainings: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _onUpdateGender(
      IchUpdateGender event, Emitter<IchState> emit) async {
    if (state is IchLoaded) {
      final currentState = state as IchLoaded;
      emit(currentState.copyWith(isMale: event.isMale));
    }
  }

  Future<void> _loadDataAndEmit(Emitter<IchState> emit) async {
    // Get current muscle data
    final muscleGroups = _muscleTrackingService.getAllMuscleGroups();
    final muscleStates = _muscleTrackingService.getAllMuscleStates();
    final exerciseMappings = _muscleTrackingService.getAllExerciseMappings();

    // Fetch all exercises
    final allExercises = <String, Exercise>{};
    for (final category in WorkoutCategory.values) {
      final workouts = await _workoutRepository.getWorkoutsByCategory(category);
      for (final workout in workouts) {
        for (final exercise in workout.exercises) {
          allExercises[exercise.id] = exercise;
        }
      }
    }

    final readinessSummary = _muscleTrackingService.getBodyReadinessSummary();

    // Get recommendations
    final recommendedMuscleGroups =
        _muscleTrackingService.getRecommendedMuscleGroups();
    final recommendationText = await _generateRecommendationText(
      readinessSummary,
      recommendedMuscleGroups,
      muscleGroups,
    );

    // Generate recommended workouts
    final recommendedWorkout = await _workoutRecommendationService.generateRecommendedWorkout(
      targetDurationMinutes: 12,
      maxExercises: 8,
    );

    // Get current gender setting from settings service
    final isMale = _settingsService.selectedGender == Gender.male;

    emit(IchLoaded(
      muscleGroups: muscleGroups,
      muscleStates: muscleStates,
      exerciseMappings: exerciseMappings,
      allExercises: allExercises,
      readinessSummary: readinessSummary,
      recommendedWorkouts: recommendedWorkout != null ? [recommendedWorkout] : [], // Pass the actual recommended workouts
      recommendationText: recommendationText,
      recommendedMuscleGroups: recommendedMuscleGroups,
      hasRecommendedWorkout: recommendedWorkout != null, // Check if recommendedWorkouts is not null
      isMale: isMale,
    ));
  }

  Future<String> _generateRecommendationText(
    Map<MuscleGroupCategory, double> readinessSummary,
    List<String> recommendedMuscles,
    Map<String, MuscleGroup> muscleGroups,
  ) async {
    // Check if this is a new user
    final isNewUser = await _muscleTrackingService.isNewUser();
    if (isNewUser) {
      return 'Willkommen! Dein Körper ist bereit für das erste Training. '
          'Die grünen Bereiche zeigen frische Muskeln - perfekt für den Start!';
    }

    // Get detailed muscle readiness for smarter recommendations
    final allStates = _muscleTrackingService.getAllMuscleStates();
    final freshMuscles = <String>[];
    final readyMuscles = <String>[];
    final recoveringMuscles = <String>[];
    final fatiguedMuscles = <String>[];

    for (final entry in allStates.entries) {
      final readiness = entry.value.readiness;
      final muscleId = entry.key;

      if (readiness >= 90) {
        freshMuscles.add(muscleId);
      } else if (readiness >= 75) {
        readyMuscles.add(muscleId);
      } else if (readiness >= 45) {
        recoveringMuscles.add(muscleId);
      } else {
        fatiguedMuscles.add(muscleId);
      }
    }

    // Generate smart recommendations based on muscle states
    if (freshMuscles.isNotEmpty) {
      final freshCategory = _getMostCommonCategory(freshMuscles, muscleGroups);
      if (freshCategory != null) {
        return '${freshCategory.displayName} sind vollständig erholt und glühen grün! '
            'Perfekt für intensives Training.';
      }
    }

    if (readyMuscles.isNotEmpty) {
      final readyCategory = _getMostCommonCategory(readyMuscles, muscleGroups);
      if (readyCategory != null) {
        return '${readyCategory.displayName} sind bereit! '
            'Zeit für ein kraftvolles Training.';
      }
    }

    if (fatiguedMuscles.length > allStates.length * 0.7) {
      return 'Viele Muskeln erholen sich noch (orange/rot). '
          'Ruhetag oder sanfte Bewegung empfohlen.';
    }

    if (recoveringMuscles.isNotEmpty) {
      return 'Einige Muskeln sind in der Erholung (gelb). '
          'Leichtes Training oder Fokus auf grüne Bereiche.';
    }

    // Fallback for balanced state
    return 'Dein Körper zeigt ein ausgewogenes Muster. '
        'Wähle basierend auf den grünen Bereichen!';
  }

  MuscleGroupCategory? _getMostCommonCategory(
      List<String> muscleIds, Map<String, MuscleGroup> muscleGroups) {
    final categories = <MuscleGroupCategory, int>{};

    for (final muscleId in muscleIds) {
      final muscle = muscleGroups[muscleId];
      if (muscle != null) {
        categories[muscle.category] = (categories[muscle.category] ?? 0) + 1;
      }
    }

    if (categories.isEmpty) return null;

    return categories.entries.reduce((a, b) => a.value > b.value ? a : b).key;
  }
}