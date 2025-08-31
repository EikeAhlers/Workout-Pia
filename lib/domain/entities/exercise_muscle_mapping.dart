import 'package:equatable/equatable.dart';

/// Represents how an exercise targets different muscle groups
class ExerciseMuscleMapping extends Equatable {
  final String exerciseId;
  final Map<String, double> muscleWeights; // muscleGroupId -> weight (0.0-1.0)
  final double baseUnit; // base load per rep or per second
  final ExerciseMode mode; // reps or time-based
  final List<MovementPattern> movementPatterns;
  final EquipmentType equipment;
  final int difficulty; // 1-3 scale

  const ExerciseMuscleMapping({
    required this.exerciseId,
    required this.muscleWeights,
    required this.baseUnit,
    required this.mode,
    this.movementPatterns = const [],
    this.equipment = EquipmentType.bodyweight,
    this.difficulty = 2,
  });

  /// Returns primary muscle groups (weight >= 0.7)
  List<String> get primaryMuscles {
    return muscleWeights.entries
        .where((entry) => entry.value >= 0.7)
        .map((entry) => entry.key)
        .toList();
  }

  /// Returns secondary muscle groups (weight 0.4-0.69)
  List<String> get secondaryMuscles {
    return muscleWeights.entries
        .where((entry) => entry.value >= 0.4 && entry.value < 0.7)
        .map((entry) => entry.key)
        .toList();
  }

  /// Returns stabilizer muscle groups (weight < 0.4)
  List<String> get stabilizerMuscles {
    return muscleWeights.entries
        .where((entry) => entry.value < 0.4 && entry.value > 0.0)
        .map((entry) => entry.key)
        .toList();
  }

  /// Calculate total load dose with sophisticated intensity factors
  double calculateDose({
    required int count, // reps or seconds
    double intensityMultiplier = 1.0,
  }) {
    // Base calculation
    double baseDose = baseUnit * count * intensityMultiplier;

    // Difficulty multiplier (harder exercises create more fatigue)
    double difficultyMultiplier = 1.0;
    switch (difficulty) {
      case 1: // Easy exercises
        difficultyMultiplier = 0.8;
        break;
      case 2: // Moderate exercises
        difficultyMultiplier = 1.0;
        break;
      case 3: // Hard exercises
        difficultyMultiplier = 1.3;
        break;
    }

    // Movement pattern intensity (compound exercises create more systemic fatigue)
    double patternMultiplier = 1.0;
    if (movementPatterns.contains(MovementPattern.squat) ||
        movementPatterns.contains(MovementPattern.hinge)) {
      patternMultiplier *= 1.2; // Compound lower body
    }
    if (movementPatterns.contains(MovementPattern.push) &&
        movementPatterns.contains(MovementPattern.pull)) {
      patternMultiplier *= 1.15; // Full upper body engagement
    }
    if (movementPatterns.contains(MovementPattern.cardio)) {
      patternMultiplier *= 1.1; // Cardiovascular stress
    }

    // Equipment intensity
    double equipmentMultiplier = 1.0;
    switch (equipment) {
      case EquipmentType.bodyweight:
        equipmentMultiplier = 1.0;
        break;
      case EquipmentType.minimal:
        equipmentMultiplier = 1.05;
        break;
      case EquipmentType.resistance:
        equipmentMultiplier = 1.2; // External resistance increases load
        break;
    }

    return baseDose *
        difficultyMultiplier *
        patternMultiplier *
        equipmentMultiplier;
  }

  ExerciseMuscleMapping copyWith({
    String? exerciseId,
    Map<String, double>? muscleWeights,
    double? baseUnit,
    ExerciseMode? mode,
    List<MovementPattern>? movementPatterns,
    EquipmentType? equipment,
    int? difficulty,
  }) {
    return ExerciseMuscleMapping(
      exerciseId: exerciseId ?? this.exerciseId,
      muscleWeights: muscleWeights ?? this.muscleWeights,
      baseUnit: baseUnit ?? this.baseUnit,
      mode: mode ?? this.mode,
      movementPatterns: movementPatterns ?? this.movementPatterns,
      equipment: equipment ?? this.equipment,
      difficulty: difficulty ?? this.difficulty,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'exerciseId': exerciseId,
      'muscleWeights': muscleWeights,
      'baseUnit': baseUnit,
      'mode': mode.index,
      'movementPatterns': movementPatterns.map((p) => p.index).toList(),
      'equipment': equipment.index,
      'difficulty': difficulty,
    };
  }

  factory ExerciseMuscleMapping.fromJson(Map<String, dynamic> json) {
    return ExerciseMuscleMapping(
      exerciseId: json['exerciseId'],
      muscleWeights: Map<String, double>.from(json['muscleWeights'] ?? {}),
      baseUnit: json['baseUnit']?.toDouble() ?? 0.05,
      mode: ExerciseMode.values[json['mode'] ?? 0],
      movementPatterns: (json['movementPatterns'] as List?)
              ?.map((p) => MovementPattern.values[p])
              .toList() ??
          [],
      equipment: EquipmentType.values[json['equipment'] ?? 0],
      difficulty: json['difficulty'] ?? 2,
    );
  }

  @override
  List<Object?> get props => [
        exerciseId,
        muscleWeights,
        baseUnit,
        mode,
        movementPatterns,
        equipment,
        difficulty,
      ];
}

/// Exercise execution mode
enum ExerciseMode {
  reps, // Repetition-based (push-ups, squats)
  time, // Time-based (plank, mountain climbers)
  distance, // Distance-based (rarely used in bodyweight)
}

/// Movement patterns for exercise classification
enum MovementPattern {
  push, // Push-ups, dips
  pull, // Pull-ups, rows
  squat, // Squats, lunges
  hinge, // Hip hinge movements
  lunge, // Lunging patterns
  rotation, // Rotational core work
  stability, // Planks, holds
  cardio, // High-intensity movements
}

/// Equipment requirements
enum EquipmentType {
  bodyweight,
  minimal, // Towel, wall, chair
  resistance, // Bands, weights
}

/// Extension for German display names
extension ExerciseModeExtension on ExerciseMode {
  String get displayName {
    switch (this) {
      case ExerciseMode.reps:
        return 'Wiederholungen';
      case ExerciseMode.time:
        return 'Zeit';
      case ExerciseMode.distance:
        return 'Strecke';
    }
  }
}

extension MovementPatternExtension on MovementPattern {
  String get displayName {
    switch (this) {
      case MovementPattern.push:
        return 'Drücken';
      case MovementPattern.pull:
        return 'Ziehen';
      case MovementPattern.squat:
        return 'Kniebeuge';
      case MovementPattern.hinge:
        return 'Hüftbeuge';
      case MovementPattern.lunge:
        return 'Ausfallschritt';
      case MovementPattern.rotation:
        return 'Rotation';
      case MovementPattern.stability:
        return 'Stabilität';
      case MovementPattern.cardio:
        return 'Kardio';
    }
  }
}

extension EquipmentTypeExtension on EquipmentType {
  String get displayName {
    switch (this) {
      case EquipmentType.bodyweight:
        return 'Körpergewicht';
      case EquipmentType.minimal:
        return 'Minimal';
      case EquipmentType.resistance:
        return 'Widerstand';
    }
  }
}
