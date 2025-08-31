import '../../domain/entities/muscle_state.dart';
import '../../domain/entities/muscle_group.dart';
import '../../domain/entities/workout.dart';
import '../../domain/entities/exercise.dart';
import '../data/exercise_muscle_database.dart';
import '../../domain/entities/workout_category.dart';

class SmartWorkoutService {
  final ExerciseMuscleDatabase _exerciseDatabase = ExerciseMuscleDatabase();

  WorkoutRecommendation analyzeAndRecommend(
    Map<String, MuscleState> muscleStates,
    Map<String, MuscleGroup> muscleGroups,
  ) {
    final analysis = _analyzeMuscleRecovery(muscleStates);
    final recommendation = _generateRecommendation(analysis, muscleGroups);
    return recommendation;
  }

  Workout generateTargetedWorkout({
    required List<String> targetMuscles,
    required Map<String, MuscleState> muscleStates,
    required String workoutType,
    int? exerciseCount,
  }) {
    final recoveredMuscles = targetMuscles
        .where((muscle) => (muscleStates[muscle]?.recoveryPercentage ?? 0) >= 0.7)
        .toList();

    final exercises = _exerciseDatabase.getExercisesForMuscles(
      recoveredMuscles,
      exerciseCount ?? 6,
    );

    return Workout(
      id: 'smart_${DateTime.now().millisecondsSinceEpoch}',
      name: _generateWorkoutName(recoveredMuscles),
      description: _generateWorkoutDescription(recoveredMuscles, muscleStates),
      exercises: exercises,
      totalDurationMinutes: exercises.length * 3,
      category: WorkoutCategory.fullBody,
    );
  }

  List<Exercise> getExercisesForMuscleGroup(String muscleId) {
    return _exerciseDatabase.getExercisesForMuscle(muscleId);
  }

  bool isWorkoutSuitable(
    Workout workout,
    Map<String, MuscleState> muscleStates,
  ) {
    final exerciseMuscles = <String>{};
    for (final exercise in workout.exercises) {
      final muscleWeights = _exerciseDatabase.getExerciseMuscleWeights(exercise.id);
      exerciseMuscles.addAll(muscleWeights.keys);
    }

    if (exerciseMuscles.isEmpty) return true;

    final avgRecovery = exerciseMuscles
            .map((muscle) => muscleStates[muscle]?.recoveryPercentage ?? 0)
            .reduce((a, b) => a + b) /
        exerciseMuscles.length;

    return avgRecovery >= 0.6;
  }

  MuscleRecoveryAnalysis _analyzeMuscleRecovery(Map<String, MuscleState> muscleStates) {
    final fresh = <String>[];
    final ready = <String>[];
    final moderate = <String>[];
    final fatigued = <String>[];

    for (final entry in muscleStates.entries) {
      final recovery = entry.value.recoveryPercentage;
      if (recovery >= 0.9) {
        fresh.add(entry.key);
      } else if (recovery >= 0.75) {
        ready.add(entry.key);
      } else if (recovery >= 0.45) {
        moderate.add(entry.key);
      } else {
        fatigued.add(entry.key);
      }
    }

    return MuscleRecoveryAnalysis(
      fresh: fresh,
      ready: ready,
      moderate: moderate,
      fatigued: fatigued,
    );
  }

  WorkoutRecommendation _generateRecommendation(
    MuscleRecoveryAnalysis analysis,
    Map<String, MuscleGroup> muscleGroups,
  ) {
    final targetMuscles = [...analysis.fresh, ...analysis.ready];

    if (targetMuscles.isEmpty) {
      return WorkoutRecommendation(
        type: RecommendationType.rest,
        title: 'Aktive Erholung empfohlen',
        description: 'Alle Muskelgruppen sind noch in der Erholung. Leichte Dehnung oder Cardio wären ideal.',
        targetMuscles: [],
        avoidMuscles: analysis.fatigued,
        intensity: WorkoutIntensity.light,
      );
    }

    final bodyRegions = _groupMusclesByRegion(targetMuscles, muscleGroups);
    final recommendedRegion = _selectOptimalRegion(bodyRegions, analysis);

    return WorkoutRecommendation(
      type: RecommendationType.strength,
      title: _generateRecommendationTitle(recommendedRegion, analysis),
      description: _generateRecommendationDescription(recommendedRegion, analysis),
      targetMuscles: bodyRegions[recommendedRegion] ?? [],
      avoidMuscles: analysis.fatigued,
      intensity: _determineIntensity(analysis),
    );
  }

  Map<BodyRegion, List<String>> _groupMusclesByRegion(
    List<String> muscles,
    Map<String, MuscleGroup> muscleGroups,
  ) {
    final regions = <BodyRegion, List<String>>{
      BodyRegion.upper: [],
      BodyRegion.lower: [],
      BodyRegion.core: [],
    };

    for (final muscle in muscles) {
      final group = muscleGroups[muscle];
      if (group != null) {
        final region = _getMuscleRegion(group.category);
        regions[region]?.add(muscle);
      }
    }
    return regions;
  }

  BodyRegion _getMuscleRegion(MuscleGroupCategory category) {
    switch (category) {
      case MuscleGroupCategory.upperBody:
        return BodyRegion.upper;
      case MuscleGroupCategory.lowerBody:
        return BodyRegion.lower;
      case MuscleGroupCategory.core:
        return BodyRegion.core;
    }
  }

  BodyRegion _selectOptimalRegion(
    Map<BodyRegion, List<String>> regions,
    MuscleRecoveryAnalysis analysis,
  ) {
    BodyRegion bestRegion = BodyRegion.upper;
    int maxFreshCount = 0;

    for (final entry in regions.entries) {
      final freshInRegion = entry.value.where((m) => analysis.fresh.contains(m)).length;
      if (freshInRegion > maxFreshCount) {
        maxFreshCount = freshInRegion;
        bestRegion = entry.key;
      }
    }
    return bestRegion;
  }

  String _generateRecommendationTitle(BodyRegion region, MuscleRecoveryAnalysis analysis) {
    final freshCount = analysis.fresh.length;
    final regionName = _getRegionDisplayName(region);

    if (freshCount >= 6) {
      return 'Intensives $regionName Training - Vollgas!';
    } else if (freshCount >= 3) {
      return '$regionName Training empfohlen';
    } else {
      return 'Leichtes $regionName Training';
    }
  }

  String _generateRecommendationDescription(BodyRegion region, MuscleRecoveryAnalysis analysis) {
    final regionName = _getRegionDisplayName(region);
    final freshCount = analysis.fresh.length;
    final readyCount = analysis.ready.length;

    if (freshCount >= 4) {
      return '$freshCount Muskelgruppen sind vollständig erholt und bereit für intensives Training. Perfekte Zeit für $regionName!';
    } else if (readyCount >= 3) {
      return '$readyCount Muskelgruppen zeigen gute Bereitschaft. Moderates $regionName Training empfohlen.';
    } else {
      return 'Wenige Muskelgruppen bereit. Leichtes Training oder Fokus auf $regionName.';
    }
  }

  String _getRegionDisplayName(BodyRegion region) {
    switch (region) {
      case BodyRegion.upper:
        return 'Oberkörper';
      case BodyRegion.lower:
        return 'Beine';
      case BodyRegion.core:
        return 'Core';
    }
  }

  WorkoutIntensity _determineIntensity(MuscleRecoveryAnalysis analysis) {
    final freshCount = analysis.fresh.length;
    if (freshCount >= 6) return WorkoutIntensity.high;
    if (freshCount >= 3) return WorkoutIntensity.moderate;
    return WorkoutIntensity.light;
  }

  String _generateWorkoutName(List<String> targetMuscles) {
    if (targetMuscles.length <= 2) {
      return 'Fokus Training';
    } else if (targetMuscles.length <= 4) {
      return 'Ausgewogenes Training';
    } else {
      return 'Ganzkörper Training';
    }
  }

  String _generateWorkoutDescription(List<String> targetMuscles, Map<String, MuscleState> muscleStates) {
    final avgRecovery = targetMuscles
            .map((m) => muscleStates[m]?.recoveryPercentage ?? 0)
            .reduce((a, b) => a + b) /
        targetMuscles.length;

    return 'Individuell generiertes Training für ${targetMuscles.length} erholte Muskelgruppen (Ø ${(avgRecovery * 100).round()}% Erholung).';
  }
}

class MuscleRecoveryAnalysis {
  final List<String> fresh;
  final List<String> ready;
  final List<String> moderate;
  final List<String> fatigued;

  const MuscleRecoveryAnalysis({
    required this.fresh,
    required this.ready,
    required this.moderate,
    required this.fatigued,
  });
}

class WorkoutRecommendation {
  final RecommendationType type;
  final String title;
  final String description;
  final List<String> targetMuscles;
  final List<String> avoidMuscles;
  final WorkoutIntensity intensity;

  const WorkoutRecommendation({
    required this.type,
    required this.title,
    required this.description,
    required this.targetMuscles,
    required this.avoidMuscles,
    required this.intensity,
  });
}

enum RecommendationType { strength, cardio, flexibility, rest }

enum WorkoutIntensity { light, moderate, high }

enum BodyRegion { upper, lower, core }
