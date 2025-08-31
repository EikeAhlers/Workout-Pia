import '../../domain/entities/exercise.dart';
import '../../domain/entities/exercise_category.dart';

/// Comprehensive database mapping exercises to muscle groups.
class ExerciseMuscleDatabase {
  late final Map<String, List<Exercise>> _exercisesByMuscle;
  final List<Exercise> _allExercises = [];

  ExerciseMuscleDatabase() {
    _initializeDatabase();
  }

  List<Exercise> getExercisesForMuscle(String muscleId) {
    return _exercisesByMuscle[muscleId] ?? [];
  }

  List<Exercise> getExercisesForMuscles(List<String> muscleIds, int count) {
    final allExercises = <Exercise>[];
    for (final muscleId in muscleIds) {
      allExercises.addAll(getExercisesForMuscle(muscleId));
    }
    final uniqueExercises = allExercises.toSet().toList();
    uniqueExercises.sort((a, b) => _getCompoundScore(b).compareTo(_getCompoundScore(a)));
    return uniqueExercises.take(count).toList();
  }

  Map<String, double> getExerciseMuscleWeights(String exerciseId) {
    final exercise = _allExercises.firstWhere((e) => e.id == exerciseId);
    final weights = <String, double>{};
    for (var muscle in exercise.primaryMuscles) {
      weights[muscle.muscleId] = muscle.fatigueContribution;
    }
    for (var muscle in exercise.secondaryMuscles) {
      weights[muscle.muscleId] = muscle.fatigueContribution;
    }
    for (var muscle in exercise.stabilizerMuscles) {
      weights[muscle.muscleId] = muscle.fatigueContribution;
    }
    return weights;
  }

  void _initializeDatabase() {
    _exercisesByMuscle = {};
    final muscleIds = [
      'chest_upper', 'chest_lower', 'delts_anterior', 'delts_lateral',
      'delts_posterior', 'biceps', 'triceps_long', 'triceps_lateral', 'lats', 'mid_traps',
      'rhomboids', 'brachioradialis', 'finger_extensors', 'finger_flexors',
      'abs_upper', 'abs_lower', 'obliques', 'erectors', 'quads', 'hamstrings', 'glutes',
      'gluteus_maximus', 'gluteus_medius', 'gastrocnemius', 'soleus', 'tibialis_anterior',
      'adductors', 'sartorius', 'hip_flexors'
    ];
    for (final muscleId in muscleIds) {
      _exercisesByMuscle[muscleId] = [];
    }
    _initializeExercises();
  }

  void _initializeExercises() {
    _addExerciseWithWeights(
      Exercise(
        id: 'pushups',
        nameEnglish: 'Push-Ups',
        nameGerman: 'Liegestütze',
        descriptionGerman: 'Klassische Liegestütze für Brust, Schultern und Trizeps.',
        lottieAsset: 'assets/lotties/pushups.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Körper in Planke-Position', 'Arme beugen bis Brust fast den Boden berührt', 'Kraftvoll nach oben drücken'],
      ),
      muscleWeights: {'chest_upper': 0.4, 'chest_lower': 0.6, 'delts_anterior': 0.3, 'triceps_long': 0.4, 'triceps_lateral': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'incline_pushups',
        nameEnglish: 'Incline Push-Ups',
        nameGerman: 'Schräge Liegestütze',
        descriptionGerman: 'Erhöhte Liegestütze für obere Brust.',
        lottieAsset: 'assets/lotties/incline_pushups.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 6,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Hände auf erhöhte Oberfläche', 'Körper in gerader Linie', 'Kontrolliert nach unten und oben'],
      ),
      muscleWeights: {'chest_upper': 0.7, 'chest_lower': 0.3, 'delts_anterior': 0.4, 'triceps_long': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'wide_pushups',
        nameEnglish: 'Wide Push-Ups',
        nameGerman: 'Breite Liegestütze',
        descriptionGerman: 'Breite Liegestütze für äußere Brust.',
        lottieAsset: 'assets/lotties/wide_pushups.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Hände breiter als schulterbreit', 'Langsam absenken', 'Explosiv nach oben drücken'],
      ),
      muscleWeights: {'chest_upper': 0.5, 'chest_lower': 0.5, 'delts_anterior': 0.2, 'triceps_long': 0.2},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'pike_pushups',
        nameEnglish: 'Pike Push-Ups',
        nameGerman: 'Hecht-Liegestütze',
        descriptionGerman: 'V-förmige Liegestütze für Schultern.',
        lottieAsset: 'assets/lotties/pike_pushups.json',
        durationSeconds: 45,
        restSeconds: 20,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 10,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['In V-Position gehen', 'Kopf zum Boden senken', 'Kraftvoll zurück in V-Position'],
      ),
      muscleWeights: {'delts_anterior': 0.7, 'delts_lateral': 0.4, 'triceps_long': 0.3, 'chest_upper': 0.2},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'lateral_raises',
        nameEnglish: 'Lateral Raises',
        nameGerman: 'Seitheben',
        descriptionGerman: 'Seitliches Armheben für seitliche Schultern.',
        lottieAsset: 'assets/lotties/lateral_raises.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Arme seitlich bis Schulterhöhe heben', 'Kurz halten', 'Kontrolliert senken'],
      ),
      muscleWeights: {'delts_lateral': 0.9, 'delts_anterior': 0.2, 'delts_posterior': 0.1},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'pullups',
        nameEnglish: 'Pull-Ups',
        nameGerman: 'Klimmzüge',
        descriptionGerman: 'Klimmzüge für Rücken und Bizeps.',
        lottieAsset: 'assets/lotties/pullups.json',
        durationSeconds: 45,
        restSeconds: 20,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 12,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['An Stange hängen', 'Körper nach oben ziehen', 'Kinn über die Stange'],
      ),
      muscleWeights: {'lats': 0.8, 'mid_traps': 0.6, 'rhomboids': 0.5, 'biceps': 0.7, 'brachioradialis': 0.4},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'rows',
        nameEnglish: 'Bodyweight Rows',
        nameGerman: 'Körpergewicht-Rudern',
        descriptionGerman: 'Horizontales Rudern für mittleren Rücken.',
        lottieAsset: 'assets/lotties/rows.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Unter Stange legen', 'Körper zur Stange ziehen', 'Kontrolliert zurück'],
      ),
      muscleWeights: {'mid_traps': 0.7, 'rhomboids': 0.8, 'lats': 0.5, 'delts_posterior': 0.6, 'biceps': 0.4},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'reverse_fly',
        nameEnglish: 'Reverse Fly',
        nameGerman: 'Vorgebeugtes Seitheben',
        descriptionGerman: 'Rückwärtige Bewegung für hintere Schultern.',
        lottieAsset: 'assets/lotties/reverse_fly.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 4,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Arme seitlich ausbreiten', 'Schulterblätter zusammenziehen', 'Langsam zurück'],
      ),
      muscleWeights: {'delts_posterior': 0.9, 'mid_traps': 0.4, 'rhomboids': 0.5},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'diamond_pushups',
        nameEnglish: 'Diamond Push-Ups',
        nameGerman: 'Diamant-Liegestütze',
        descriptionGerman: 'Enge Liegestütze für Trizeps.',
        lottieAsset: 'assets/lotties/diamond_pushups.json',
        durationSeconds: 45,
        restSeconds: 20,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 10,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Hände diamond-förmig', 'Enge Liegestütze', 'Fokus auf Trizeps'],
      ),
      muscleWeights: {'triceps_long': 0.8, 'triceps_lateral': 0.7, 'chest_upper': 0.3, 'delts_anterior': 0.2},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'tricep_dips',
        nameEnglish: 'Tricep Dips',
        nameGerman: 'Trizeps-Dips',
        descriptionGerman: 'Dips für Trizeps und Brust.',
        lottieAsset: 'assets/lotties/tricep_dips.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['An Bank oder Stuhl stützen', 'Körper absenken', 'Nach oben drücken'],
      ),
      muscleWeights: {'triceps_long': 0.7, 'triceps_lateral': 0.6, 'chest_lower': 0.4, 'delts_anterior': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'plank',
        nameEnglish: 'Plank',
        nameGerman: 'Unterarmstütz',
        descriptionGerman: 'Unterarmstütz für Core-Stabilität.',
        lottieAsset: 'assets/lotties/plank.json',
        durationSeconds: 60,
        restSeconds: 15,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 6,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['In Unterarmstütz-Position', 'Körper gerade halten', 'Core anspannen'],
      ),
      muscleWeights: {'abs_upper': 0.6, 'abs_lower': 0.7, 'obliques': 0.5, 'erectors': 0.4, 'delts_anterior': 0.2},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'crunches',
        nameEnglish: 'Crunches',
        nameGerman: 'Bauchpressen',
        descriptionGerman: 'Bauchpressen für obere Bauchmuskeln.',
        lottieAsset: 'assets/lotties/crunches.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 4,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Auf Rücken legen', 'Oberkörper heben', 'Langsam absenken'],
      ),
      muscleWeights: {'abs_upper': 0.9, 'abs_lower': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'leg_raises',
        nameEnglish: 'Leg Raises',
        nameGerman: 'Beinheben',
        descriptionGerman: 'Beinheben für untere Bauchmuskeln.',
        lottieAsset: 'assets/lotties/leg_raises.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Auf Rücken legen', 'Beine gestreckt heben', 'Kontrolliert senken'],
      ),
      muscleWeights: {'abs_lower': 0.9, 'abs_upper': 0.4, 'hip_flexors': 0.6},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'side_plank',
        nameEnglish: 'Side Plank',
        nameGerman: 'Seitstütz',
        descriptionGerman: 'Seitlicher Unterarmstütz für seitliche Bauchmuskulatur.',
        lottieAsset: 'assets/lotties/side_plank.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Seitlich auf Unterarm stützen', 'Körper gerade halten', 'Position halten'],
      ),
      muscleWeights: {'obliques': 0.9, 'abs_upper': 0.3, 'abs_lower': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'squats',
        nameEnglish: 'Squats',
        nameGerman: 'Kniebeugen',
        descriptionGerman: 'Kniebeugen für Beine und Gesäß.',
        lottieAsset: 'assets/lotties/squats.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Füße schulterbreit', 'Gesäß nach hinten', 'Tief in Hocke gehen'],
      ),
      muscleWeights: {'quads': 0.8, 'gluteus_maximus': 0.7, 'gluteus_medius': 0.4, 'hamstrings': 0.3, 'gastrocnemius': 0.2},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'lunges',
        nameEnglish: 'Lunges',
        nameGerman: 'Ausfallschritte',
        descriptionGerman: 'Ausfallschritte für Beine und Balance.',
        lottieAsset: 'assets/lotties/lunges.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 7,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Großen Schritt nach vorn', 'Knie beugen', 'Zurück in Ausgangsposition'],
      ),
      muscleWeights: {'quads': 0.7, 'gluteus_maximus': 0.8, 'hamstrings': 0.4, 'gastrocnemius': 0.3, 'adductors': 0.5},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'single_leg_deadlift',
        nameEnglish: 'Single Leg Deadlift',
        nameGerman: 'Einbeiniges Kreuzheben',
        descriptionGerman: 'Einbeiniges Kreuzheben für Hamstrings.',
        lottieAsset: 'assets/lotties/single_leg_deadlift.json',
        durationSeconds: 45,
        restSeconds: 20,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 6,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['Auf einem Bein stehen', 'Oberkörper nach vorn', 'Hamstrings dehnen'],
      ),
      muscleWeights: {'hamstrings': 0.9, 'gluteus_maximus': 0.7, 'erectors': 0.5, 'gastrocnemius': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'calf_raises',
        nameEnglish: 'Calf Raises',
        nameGerman: 'Wadenheben',
        descriptionGerman: 'Wadenheben für Wadenmuskulatur.',
        lottieAsset: 'assets/lotties/calf_raises.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 3,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Auf Zehenspitzen heben', 'Kurz halten', 'Langsam senken'],
      ),
      muscleWeights: {'gastrocnemius': 0.8, 'soleus': 0.6},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'glute_bridges',
        nameEnglish: 'Glute Bridges',
        nameGerman: 'Beckenbrücke',
        descriptionGerman: 'Beckenbrücke für Gesäßmuskulatur.',
        lottieAsset: 'assets/lotties/glute_bridges.json',
        durationSeconds: 45,
        restSeconds: 15,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: ['Auf Rücken legen', 'Becken heben', 'Gesäß anspannen'],
      ),
      muscleWeights: {'gluteus_maximus': 0.9, 'hamstrings': 0.4, 'erectors': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'burpees',
        nameEnglish: 'Burpees',
        nameGerman: 'Burpees',
        descriptionGerman: 'Ganzkörper-Übung für Ausdauer und Kraft.',
        lottieAsset: 'assets/lotties/burpees.json',
        durationSeconds: 45,
        restSeconds: 20,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 12,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['In Hocke gehen', 'Beine nach hinten springen', 'Liegestütz', 'Aufspringen'],
      ),
      muscleWeights: {'quads': 0.6, 'gluteus_maximus': 0.5, 'chest_upper': 0.4, 'chest_lower': 0.4, 'delts_anterior': 0.5, 'triceps_long': 0.4, 'abs_upper': 0.3, 'abs_lower': 0.3},
    );

    _addExerciseWithWeights(
      Exercise(
        id: 'mountain_climbers',
        nameEnglish: 'Mountain Climbers',
        nameGerman: 'Bergsteiger',
        descriptionGerman: 'Bergsteiger für Cardio und Core.',
        lottieAsset: 'assets/lotties/mountain_climbers.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 10,
        type: ExerciseType.COMPOUND,
        instructionsGerman: ['In Planke-Position', 'Knie abwechselnd zur Brust', 'Schnelle Bewegung'],
      ),
      muscleWeights: {'abs_upper': 0.7, 'abs_lower': 0.7, 'delts_anterior': 0.4, 'quads': 0.3, 'gluteus_maximus': 0.3},
    );
  }

  void _addExerciseWithWeights(Exercise exercise, {required Map<String, double> muscleWeights}) {
    final primary = <MuscleActivation>[];
    final secondary = <MuscleActivation>[];

    muscleWeights.forEach((muscleId, weight) {
      if (weight >= 0.6) {
        primary.add(MuscleActivation(muscleId: muscleId, fatigueContribution: weight));
      } else {
        secondary.add(MuscleActivation(muscleId: muscleId, fatigueContribution: weight));
      }
    });

    final finalExercise = exercise.copyWith(
      primaryMuscles: primary,
      secondaryMuscles: secondary,
    );

    _allExercises.add(finalExercise);
    for (final muscleId in muscleWeights.keys) {
      if (_exercisesByMuscle.containsKey(muscleId)) {
        _exercisesByMuscle[muscleId]!.add(finalExercise);
      }
    }
  }

  int _getCompoundScore(Exercise exercise) {
    return exercise.primaryMuscles.length + exercise.secondaryMuscles.length + exercise.stabilizerMuscles.length;
  }
}
