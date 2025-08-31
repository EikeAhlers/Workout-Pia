import '../../domain/entities/workout.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout_category.dart';
import '../../domain/entities/muscle_state.dart';
import '../../domain/repositories/workout_repository.dart';
import 'muscle_tracking_service.dart';

/// Intelligent workout generator that creates personalized workouts based on muscle recovery.
class IntelligentWorkoutGenerator {
  final MuscleTrackingService _muscleTrackingService;
  final WorkoutRepository _workoutRepository;

  IntelligentWorkoutGenerator(
    this._muscleTrackingService,
    this._workoutRepository,
  );

  /// Generate a personalized workout based on current muscle states.
  Future<Workout?> generateIntelligentWorkout({
    int targetDurationMinutes = 12,
    int maxExercises = 8,
    WorkoutIntensity intensity = WorkoutIntensity.moderate,
    List<String>? focusMuscles,
    List<String>? avoidMuscles,
  }) async {
    try {
      final muscleStates = _muscleTrackingService.getAllMuscleStates();
      if (muscleStates.isEmpty) {
        return await _generateFallbackWorkout(targetDurationMinutes, maxExercises);
      }

      final muscleAnalysis = _analyzeMuscleRecovery(muscleStates);
      final availableExercises = await _getAllAvailableExercises();
      final suitableExercises = _filterExercisesByRecovery(
        availableExercises,
        muscleAnalysis,
        focusMuscles,
        avoidMuscles,
      );

      if (suitableExercises.isEmpty) {
        return await _generateRecoveryWorkout(targetDurationMinutes);
      }

      final selectedExercises = _selectOptimalExercises(
        suitableExercises,
        muscleAnalysis,
        maxExercises,
        intensity,
      );

      return _createWorkout(
        selectedExercises,
        targetDurationMinutes,
        intensity,
        muscleAnalysis,
      );
    } catch (e) {
      print('Error generating intelligent workout: $e');
      return await _generateFallbackWorkout(targetDurationMinutes, maxExercises);
    }
  }

  MuscleRecoveryAnalysis _analyzeMuscleRecovery(Map<String, MuscleState> muscleStates) {
    final recoveredMuscles = <String>[];
    final partiallyRecoveredMuscles = <String>[];
    final fatiguedMuscles = <String>[];

    double totalRecovery = 0.0;

    for (final entry in muscleStates.entries) {
      final recovery = entry.value.recoveryPercentage;
      totalRecovery += recovery;

      if (recovery >= 0.85) {
        recoveredMuscles.add(entry.key);
      } else if (recovery >= 0.6) {
        partiallyRecoveredMuscles.add(entry.key);
      } else {
        fatiguedMuscles.add(entry.key);
      }
    }

    final averageRecovery = muscleStates.isNotEmpty ? totalRecovery / muscleStates.length : 1.0;

    return MuscleRecoveryAnalysis(
      recoveredMuscles: recoveredMuscles,
      partiallyRecoveredMuscles: partiallyRecoveredMuscles,
      fatiguedMuscles: fatiguedMuscles,
      averageRecovery: averageRecovery,
    );
  }

  Future<List<Exercise>> _getAllAvailableExercises() async {
    // This should be fetched from a repository that has all exercises.
    // For now, using the workout repository is a workaround.
    final allExercises = <Exercise>[];
    for (final category in WorkoutCategory.values) {
      try {
        final workouts = await _workoutRepository.getWorkoutsByCategory(category);
        for (final workout in workouts) {
          allExercises.addAll(workout.exercises);
        }
      } catch (e) {
        print('Error loading exercises from category $category: $e');
      }
    }
    final uniqueExercises = <String, Exercise>{};
    for (final exercise in allExercises) {
      uniqueExercises[exercise.id] = exercise;
    }
    return uniqueExercises.values.toList();
  }

  List<ExerciseWithScore> _filterExercisesByRecovery(
    List<Exercise> exercises,
    MuscleRecoveryAnalysis analysis,
    List<String>? focusMuscles,
    List<String>? avoidMuscles,
  ) {
    final scoredExercises = <ExerciseWithScore>[];
    for (final exercise in exercises) {
      final score = _calculateExerciseSuitabilityScore(
        exercise,
        analysis,
        focusMuscles,
        avoidMuscles,
      );
      if (score > 0.3) {
        scoredExercises.add(ExerciseWithScore(exercise, score));
      }
    }
    scoredExercises.sort((a, b) => b.score.compareTo(a.score));
    return scoredExercises;
  }

  double _calculateExerciseSuitabilityScore(
    Exercise exercise,
    MuscleRecoveryAnalysis analysis,
    List<String>? focusMuscles,
    List<String>? avoidMuscles,
  ) {
    double score = 1.0;
    double readinessScore = 0.0;
    int muscleCount = 0;

    final allMuscles = [...exercise.primaryMuscles, ...exercise.secondaryMuscles];

    for (final muscleActivation in allMuscles) {
      final muscleId = muscleActivation.muscleId;
      final weight = muscleActivation.fatigueContribution;

      if (analysis.recoveredMuscles.contains(muscleId)) {
        readinessScore += weight * 1.0;
      } else if (analysis.partiallyRecoveredMuscles.contains(muscleId)) {
        readinessScore += weight * 0.6;
      } else if (analysis.fatiguedMuscles.contains(muscleId)) {
        readinessScore += weight * 0.2;
      }
      muscleCount++;
    }

    if (muscleCount > 0) {
      score *= readinessScore / muscleCount;
    }

    if (focusMuscles != null) {
      for (final focusMuscle in focusMuscles) {
        if (allMuscles.any((m) => m.muscleId == focusMuscle)) {
          score *= 1.5;
          break;
        }
      }
    }

    if (avoidMuscles != null) {
      for (final avoidMuscle in avoidMuscles) {
        if (allMuscles.any((m) => m.muscleId == avoidMuscle)) {
          score *= 0.2;
          break;
        }
      }
    }

    return score.clamp(0.0, 2.0);
  }

  List<Exercise> _selectOptimalExercises(
    List<ExerciseWithScore> scoredExercises,
    MuscleRecoveryAnalysis analysis,
    int maxExercises,
    WorkoutIntensity intensity,
  ) {
    final selectedExercises = <Exercise>[];
    final usedMuscles = <String, double>{};

    for (final scoredExercise in scoredExercises) {
      if (selectedExercises.length >= maxExercises) break;

      final exercise = scoredExercise.exercise;
      final allMuscles = [...exercise.primaryMuscles, ...exercise.secondaryMuscles];
      
      bool wouldOveruse = false;
      for (final muscleActivation in allMuscles) {
        final muscleId = muscleActivation.muscleId;
        final weight = muscleActivation.fatigueContribution;
        final currentUsage = usedMuscles[muscleId] ?? 0.0;

        double maxUsage = 1.0;
        if (analysis.recoveredMuscles.contains(muscleId)) {
          maxUsage = 2.0;
        } else if (analysis.partiallyRecoveredMuscles.contains(muscleId)) {
          maxUsage = 1.2;
        } else {
          maxUsage = 0.5;
        }

        if (currentUsage + weight > maxUsage) {
          wouldOveruse = true;
          break;
        }
      }

      if (!wouldOveruse) {
        selectedExercises.add(exercise);
        for (final muscleActivation in allMuscles) {
          final muscleId = muscleActivation.muscleId;
          final weight = muscleActivation.fatigueContribution;
          usedMuscles[muscleId] = (usedMuscles[muscleId] ?? 0.0) + weight;
        }
      }
    }
    return selectedExercises;
  }

  Workout _createWorkout(
    List<Exercise> exercises,
    int targetDurationMinutes,
    WorkoutIntensity intensity,
    MuscleRecoveryAnalysis analysis,
  ) {
    final workoutName = _generateWorkoutName(analysis, intensity);
    final workoutDescription = _generateWorkoutDescription(analysis, exercises.length);

    return Workout(
      id: 'intelligent_${DateTime.now().millisecondsSinceEpoch}',
      name: workoutName,
      description: workoutDescription,
      exercises: exercises,
      category: WorkoutCategory.fullBody,
      totalDurationMinutes: targetDurationMinutes,
    );
  }

  String _generateWorkoutName(MuscleRecoveryAnalysis analysis, WorkoutIntensity intensity) {
    final intensityNames = {
      WorkoutIntensity.light: 'Sanftes',
      WorkoutIntensity.moderate: 'Moderates',
      WorkoutIntensity.intense: 'Intensives',
    };

    if (analysis.averageRecovery >= 0.8) {
      return '${intensityNames[intensity]} Power-Training';
    } else if (analysis.averageRecovery >= 0.6) {
      return '${intensityNames[intensity]} Aufbau-Training';
    } else {
      return 'Regeneratives Training';
    }
  }

  String _generateWorkoutDescription(MuscleRecoveryAnalysis analysis, int exerciseCount) {
    if (analysis.averageRecovery >= 0.8) {
      return 'Intelligentes Training für frische Muskeln - $exerciseCount Übungen für optimale Leistung';
    } else if (analysis.averageRecovery >= 0.6) {
      return 'Ausgewogenes Training angepasst an deine aktuelle Erholung - $exerciseCount Übungen';
    } else {
      return 'Leichtes Erholungstraining - $exerciseCount sanfte Übungen zur Regeneration';
    }
  }

  Future<Workout?> _generateFallbackWorkout(int duration, int maxExercises) async {
    try {
      final workouts = await _workoutRepository.getWorkoutsByCategory(WorkoutCategory.fullBody);
      return workouts.isNotEmpty ? workouts.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<Workout?> _generateRecoveryWorkout(int duration) async {
    try {
      final workouts = await _workoutRepository.getWorkoutsByCategory(WorkoutCategory.abs);
      return workouts.isNotEmpty ? workouts.first : null;
    } catch (e) {
      return null;
    }
  }
}

class MuscleRecoveryAnalysis {
  final List<String> recoveredMuscles;
  final List<String> partiallyRecoveredMuscles;
  final List<String> fatiguedMuscles;
  final double averageRecovery;

  MuscleRecoveryAnalysis({
    required this.recoveredMuscles,
    required this.partiallyRecoveredMuscles,
    required this.fatiguedMuscles,
    required this.averageRecovery,
  });
}

class ExerciseWithScore {
  final Exercise exercise;
  final double score;

  ExerciseWithScore(this.exercise, this.score);
}

enum WorkoutIntensity {
  light,
  moderate,
  intense,
}
