import 'dart:math';

import '../../domain/entities/workout.dart';
import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout_category.dart';
import '../../domain/entities/muscle_group.dart';
import '../../domain/repositories/workout_repository.dart';
import 'muscle_tracking_service.dart';

/// Service for generating personalized workout recommendations based on muscle recovery.
class WorkoutRecommendationService {
  final MuscleTrackingService _muscleTrackingService;
  final WorkoutRepository _workoutRepository;

  WorkoutRecommendationService(
    this._muscleTrackingService,
    this._workoutRepository,
  );

  Future<Workout?> generateRecommendedWorkout({
    int targetDurationMinutes = 12,
    int maxExercises = 8,
  }) async {
    final recommendedMuscles = _muscleTrackingService.getRecommendedMuscleGroups(
      maxGroups: 3,
      minRecoveryPercentage: 0.85, // Use new property and scale
    );

    if (recommendedMuscles.isEmpty) {
      return await _generateBalancedWorkout(targetDurationMinutes, maxExercises);
    }

    final allExercises = await _getAllAvailableExercises();

    return _buildCustomWorkout(
      exercises: allExercises,
      targetMuscles: recommendedMuscles,
      targetDurationMinutes: targetDurationMinutes,
      maxExercises: maxExercises,
    );
  }

  Future<List<Exercise>> _getAllAvailableExercises() async {
    final allWorkouts = <Workout>[];
    for (final category in WorkoutCategory.values) {
      final categoryWorkouts = await _workoutRepository.getWorkoutsByCategory(category);
      allWorkouts.addAll(categoryWorkouts);
    }
    final allExercises = <Exercise>[];
    for (final workout in allWorkouts) {
      allExercises.addAll(workout.exercises);
    }
    final uniqueExercises = <String, Exercise>{};
    for (final exercise in allExercises) {
      uniqueExercises[exercise.id] = exercise;
    }
    return uniqueExercises.values.toList();
  }

  Future<Workout?> _generateBalancedWorkout(
    int targetDurationMinutes,
    int maxExercises,
  ) async {
    try {
      final allExercises = await _getAllAvailableExercises();
      return _buildBalancedWorkout(allExercises, targetDurationMinutes, maxExercises);
    } catch (e) {
      print('Error generating balanced workout: $e');
      return null;
    }
  }

  Workout _buildCustomWorkout({
    required List<Exercise> exercises,
    required List<String> targetMuscles,
    required int targetDurationMinutes,
    required int maxExercises,
  }) {
    final muscleGroups = _muscleTrackingService.getAllMuscleGroups();
    final targetCategories = <MuscleGroupCategory>{};

    for (final muscleId in targetMuscles) {
      final muscle = muscleGroups[muscleId];
      if (muscle != null) {
        targetCategories.add(muscle.category);
      }
    }

    final scoredExercises = <_ScoredExercise>[];
    for (final exercise in exercises) {
      final score = _scoreExerciseForTargets(exercise, targetMuscles);
      if (score > 0) {
        scoredExercises.add(_ScoredExercise(exercise, score));
      }
    }

    scoredExercises.sort((a, b) => b.score.compareTo(a.score));

    final selectedExercises = <Exercise>[];
    final usedPrimaryMuscles = <String>{};
    int totalDuration = 0;

    for (final scoredExercise in scoredExercises) {
      if (selectedExercises.length >= maxExercises) break;
      if (totalDuration >= targetDurationMinutes * 60) break;

      final exercise = scoredExercise.exercise;
      final primaryMuscles = exercise.primaryMuscles.map((m) => m.muscleId).toList();
      bool hasOverlap = false;
      for (final muscle in primaryMuscles) {
        if (usedPrimaryMuscles.contains(muscle)) {
          hasOverlap = true;
          break;
        }
      }

      if (hasOverlap && selectedExercises.length > 2) {
        continue;
      }

      selectedExercises.add(exercise);
      totalDuration += exercise.durationSeconds;
      usedPrimaryMuscles.addAll(primaryMuscles);
    }

    if (selectedExercises.length < 4) {
      final remainingExercises = exercises.where((ex) => !selectedExercises.any((sel) => sel.id == ex.id)).toList();
      remainingExercises.shuffle();
      for (final exercise in remainingExercises) {
        if (selectedExercises.length >= maxExercises) break;
        if (totalDuration >= targetDurationMinutes * 60) break;
        selectedExercises.add(exercise);
        totalDuration += exercise.durationSeconds;
      }
    }

    final categoryName = targetCategories.isNotEmpty ? targetCategories.first.displayName : 'Ganzkörper';

    return Workout(
      id: 'recommended_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Empfohlenes $categoryName-Training',
      category: _determineWorkoutCategory(targetCategories),
      exercises: selectedExercises,
      totalDurationMinutes: (totalDuration / 60).ceil(),
      description: 'Personalisiertes Training basierend auf deiner Muskelbereitschaft',
    );
  }

  Workout _buildBalancedWorkout(
    List<Exercise> exercises,
    int targetDurationMinutes,
    int maxExercises,
  ) {
    exercises.shuffle();
    final upperBodyExercises = exercises.where((e) => e.category == ExerciseCategory.arms).toList();
    final coreExercises = exercises.where((e) => e.category == ExerciseCategory.abs).toList();
    final lowerBodyExercises = exercises.where((e) => e.category == ExerciseCategory.legs).toList();
    final cardioExercises = exercises.where((e) => e.category == ExerciseCategory.cardio).toList();

    final selectedExercises = <Exercise>[];
    int totalDuration = 0;

    final categories = [upperBodyExercises, lowerBodyExercises, coreExercises, cardioExercises];
    int categoryIndex = 0;

    while (selectedExercises.length < maxExercises && totalDuration < targetDurationMinutes * 60) {
      final category = categories[categoryIndex % categories.length];
      if (category.isNotEmpty) {
        final exercise = category.removeAt(0);
        selectedExercises.add(exercise);
        totalDuration += exercise.durationSeconds;
      }
      categoryIndex++;
      if (categories.every((cat) => cat.isEmpty)) break;
    }

    return Workout(
      id: 'balanced_${DateTime.now().millisecondsSinceEpoch}',
      name: 'Ausgewogenes Ganzkörper-Training',
      category: WorkoutCategory.fullBody,
      exercises: selectedExercises,
      totalDurationMinutes: (totalDuration / 60).ceil(),
      description: 'Ausgewogenes Training für den ganzen Körper',
    );
  }

  double _scoreExerciseForTargets(Exercise exercise, List<String> targetMuscles) {
    double score = 0.0;
    final allMuscles = [...exercise.primaryMuscles, ...exercise.secondaryMuscles];

    for (final targetMuscle in targetMuscles) {
      for (final activatedMuscle in allMuscles) {
        if (activatedMuscle.muscleId == targetMuscle) {
          score += activatedMuscle.fatigueContribution;
        }
      }
    }

    final targetedMusclesCount = allMuscles.where((m) => targetMuscles.contains(m.muscleId)).length;
    if (targetedMusclesCount > 1) {
      score += 0.2 * (targetedMusclesCount - 1);
    }

    return score;
  }

  WorkoutCategory _determineWorkoutCategory(Set<MuscleGroupCategory> categories) {
    if (categories.length > 1) return WorkoutCategory.fullBody;
    if (categories.contains(MuscleGroupCategory.upperBody)) return WorkoutCategory.fullBody; // No dedicated upper body category
    if (categories.contains(MuscleGroupCategory.lowerBody)) return WorkoutCategory.legs;
    if (categories.contains(MuscleGroupCategory.core)) return WorkoutCategory.abs;
    return WorkoutCategory.fullBody;
  }
}

class _ScoredExercise {
  final Exercise exercise;
  final double score;
  _ScoredExercise(this.exercise, this.score);
}
