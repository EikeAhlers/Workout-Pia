import '../../domain/entities/exercise_muscle_mapping.dart';
import '../../domain/entities/muscle_group.dart';

class MuscleExerciseMappings {
  static Map<String, MuscleGroup> getAllMuscleGroups() {
    return {
      // Upper Body
      'chest': const MuscleGroup(
        id: 'chest',
        name: 'Brust',
        description: 'Brustmuskulatur (Pectoralis)',
        displayRegionId: 'chest',
        category: MuscleGroupCategory.upperBody,
        recoveryHours: 48,
        capA: 6.0,
        capC: 10.0,
      ),
      'shoulders': const MuscleGroup(
        id: 'shoulders',
        name: 'Schultern',
        description: 'Schultermuskulatur (Deltoideus)',
        displayRegionId: 'shoulders',
        category: MuscleGroupCategory.upperBody,
        recoveryHours: 48,
        capA: 5.5,
        capC: 9.0,
      ),
      'triceps': const MuscleGroup(
        id: 'triceps',
        name: 'Trizeps',
        description: 'Dreiköpfiger Armstrecker',
        displayRegionId: 'triceps',
        category: MuscleGroupCategory.upperBody,
        recoveryHours: 48,
        capA: 5.0,
        capC: 8.0,
      ),
      'biceps': const MuscleGroup(
        id: 'biceps',
        name: 'Bizeps',
        description: 'Zweiköpfiger Armbeuger',
        displayRegionId: 'biceps',
        category: MuscleGroupCategory.upperBody,
        recoveryHours: 48,
        capA: 5.0,
        capC: 8.0,
      ),
      'back': const MuscleGroup(
        id: 'back',
        name: 'Rücken',
        description: 'Rückenmuskulatur',
        displayRegionId: 'back',
        category: MuscleGroupCategory.upperBody,
        recoveryHours: 48,
        capA: 6.5,
        capC: 11.0,
      ),

      // Lower Body
      'quadriceps': const MuscleGroup(
        id: 'quadriceps',
        name: 'Quadrizeps',
        description: 'Vierköpfiger Oberschenkelstrecker',
        displayRegionId: 'quadriceps',
        category: MuscleGroupCategory.lowerBody,
        recoveryHours: 48,
        capA: 7.0,
        capC: 12.0,
      ),
      'hamstrings': const MuscleGroup(
        id: 'hamstrings',
        name: 'Beinbeuger',
        description: 'Rückseite des Oberschenkels',
        displayRegionId: 'hamstrings',
        category: MuscleGroupCategory.lowerBody,
        recoveryHours: 48,
        capA: 6.5,
        capC: 11.0,
      ),
      'glutes': const MuscleGroup(
        id: 'glutes',
        name: 'Gesäß',
        description: 'Gesäßmuskulatur',
        displayRegionId: 'glutes',
        category: MuscleGroupCategory.lowerBody,
        recoveryHours: 48,
        capA: 7.0,
        capC: 12.0,
      ),
      'calves': const MuscleGroup(
        id: 'calves',
        name: 'Waden',
        description: 'Wadenmuskulatur',
        displayRegionId: 'calves',
        category: MuscleGroupCategory.lowerBody,
        recoveryHours: 24,
        capA: 4.0,
        capC: 7.0,
      ),

      // Core
      'abs': const MuscleGroup(
        id: 'abs',
        name: 'Bauch',
        description: 'Bauchmuskulatur',
        displayRegionId: 'abs',
        category: MuscleGroupCategory.core,
        recoveryHours: 24,
        capA: 5.0,
        capC: 8.0,
      ),
      'obliques': const MuscleGroup(
        id: 'obliques',
        name: 'Seitliche Bauchmuskeln',
        description: 'Schräge Bauchmuskeln',
        displayRegionId: 'obliques',
        category: MuscleGroupCategory.core,
        recoveryHours: 24,
        capA: 4.5,
        capC: 7.5,
      ),
      'lower_back': const MuscleGroup(
        id: 'lower_back',
        name: 'Unterer Rücken',
        description: 'Untere Rückenmuskulatur',
        displayRegionId: 'lower_back',
        category: MuscleGroupCategory.core,
        recoveryHours: 48,
        capA: 5.5,
        capC: 9.0,
      ),
    };
  }

  static Map<String, ExerciseMuscleMapping> getExerciseMappings() {
    return {
      // Upper Body Exercises
      'pushups': const ExerciseMuscleMapping(
        exerciseId: 'pushups',
        baseUnit: 0.05,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'chest': 0.6,
          'triceps': 0.3,
          'shoulders': 0.1,
          'abs': 0.2,
        },
        movementPatterns: [MovementPattern.push],
        difficulty: 2,
      ),
      'tricep_dips': const ExerciseMuscleMapping(
        exerciseId: 'tricep_dips',
        baseUnit: 0.06,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'triceps': 0.7,
          'chest': 0.2,
          'shoulders': 0.1,
        },
        movementPatterns: [MovementPattern.push],
        difficulty: 3,
      ),
      'pike_pushups': const ExerciseMuscleMapping(
        exerciseId: 'pike_pushups',
        baseUnit: 0.07,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'shoulders': 0.7,
          'triceps': 0.2,
          'chest': 0.1,
        },
        movementPatterns: [MovementPattern.push],
        difficulty: 3,
      ),

      // Lower Body Exercises
      'squats': const ExerciseMuscleMapping(
        exerciseId: 'squats',
        baseUnit: 0.06,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'quadriceps': 0.6,
          'glutes': 0.3,
          'hamstrings': 0.1,
        },
        movementPatterns: [MovementPattern.squat],
        difficulty: 2,
      ),
      'lunges': const ExerciseMuscleMapping(
        exerciseId: 'lunges',
        baseUnit: 0.07,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'quadriceps': 0.5,
          'glutes': 0.4,
          'hamstrings': 0.1,
        },
        movementPatterns: [MovementPattern.lunge],
        difficulty: 2,
      ),
      'calf_raises': const ExerciseMuscleMapping(
        exerciseId: 'calf_raises',
        baseUnit: 0.03,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'calves': 1.0,
        },
        movementPatterns: [MovementPattern.stability],
        difficulty: 1,
      ),
      'glute_bridges': const ExerciseMuscleMapping(
        exerciseId: 'glute_bridges',
        baseUnit: 0.05,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'glutes': 0.8,
          'hamstrings': 0.2,
        },
        movementPatterns: [MovementPattern.hinge],
        difficulty: 1,
      ),

      // Core Exercises
      'plank': const ExerciseMuscleMapping(
        exerciseId: 'plank',
        baseUnit: 0.02,
        mode: ExerciseMode.time,
        muscleWeights: {
          'abs': 0.6,
          'lower_back': 0.2,
          'obliques': 0.2,
        },
        movementPatterns: [MovementPattern.stability],
        difficulty: 2,
      ),
      'crunches': const ExerciseMuscleMapping(
        exerciseId: 'crunches',
        baseUnit: 0.04,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'abs': 0.9,
          'obliques': 0.1,
        },
        movementPatterns: [MovementPattern.stability],
        difficulty: 1,
      ),
      'bicycle_crunches': const ExerciseMuscleMapping(
        exerciseId: 'bicycle_crunches',
        baseUnit: 0.05,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'abs': 0.6,
          'obliques': 0.4,
        },
        movementPatterns: [MovementPattern.rotation],
        difficulty: 2,
      ),
      'mountain_climbers': const ExerciseMuscleMapping(
        exerciseId: 'mountain_climbers',
        baseUnit: 0.04,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'abs': 0.5,
          'shoulders': 0.2,
          'quadriceps': 0.3,
        },
        movementPatterns: [MovementPattern.cardio, MovementPattern.stability],
        difficulty: 2,
      ),

      // Cardio Exercises
      'jumping_jacks': const ExerciseMuscleMapping(
        exerciseId: 'jumping_jacks',
        baseUnit: 0.03,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'calves': 0.4,
          'shoulders': 0.3,
          'quadriceps': 0.3,
        },
        movementPatterns: [MovementPattern.cardio],
        difficulty: 1,
      ),
      'high_knees': const ExerciseMuscleMapping(
        exerciseId: 'high_knees',
        baseUnit: 0.03,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'quadriceps': 0.6,
          'calves': 0.4,
        },
        movementPatterns: [MovementPattern.cardio],
        difficulty: 2,
      ),
      'butt_kicks': const ExerciseMuscleMapping(
        exerciseId: 'butt_kicks',
        baseUnit: 0.03,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'hamstrings': 0.6,
          'calves': 0.4,
        },
        movementPatterns: [MovementPattern.cardio],
        difficulty: 2,
      ),
      'burpees': const ExerciseMuscleMapping(
        exerciseId: 'burpees',
        baseUnit: 0.1,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'chest': 0.3,
          'quadriceps': 0.3,
          'shoulders': 0.2,
          'abs': 0.2,
        },
        movementPatterns: [
          MovementPattern.push,
          MovementPattern.squat,
          MovementPattern.cardio
        ],
        difficulty: 3,
      ),
      'star_jumps': const ExerciseMuscleMapping(
        exerciseId: 'star_jumps',
        baseUnit: 0.04,
        mode: ExerciseMode.reps,
        muscleWeights: {
          'shoulders': 0.4,
          'quadriceps': 0.3,
          'calves': 0.3,
        },
        movementPatterns: [MovementPattern.cardio],
        difficulty: 2,
      ),
    };
  }

  static Map<String, ExerciseMuscleMapping> getAllExerciseMappings() {
    return getExerciseMappings();
  }
}
