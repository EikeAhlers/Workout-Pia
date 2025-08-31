import 'package:equatable/equatable.dart';
import 'exercise_category.dart';

// New enum for Exercise Type as per the guide
enum ExerciseType { COMPOUND, ISOLATION, CARDIO }

// New class to define muscle activation and contribution
class MuscleActivation extends Equatable {
  final String muscleId;
  final double fatigueContribution; // A factor from 0.0 to 1.0

  const MuscleActivation({
    required this.muscleId,
    required this.fatigueContribution,
  });

  @override
  List<Object?> get props => [muscleId, fatigueContribution];

  factory MuscleActivation.fromJson(Map<String, dynamic> json) {
    return MuscleActivation(
      muscleId: json['muscleId'] as String,
      fatigueContribution: (json['fatigueContribution'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'muscleId': muscleId,
      'fatigueContribution': fatigueContribution,
    };
  }
}

class Exercise extends Equatable {
  final String id;
  // English name (from existing 'name' field)
  final String nameEnglish;
  final String lottieAsset;
  final int durationSeconds;
  final int restSeconds;
  final ExerciseCategory category;
  final int caloriesPerMinute;

  // New fields from the guide
  final ExerciseType type;
  final List<MuscleActivation> primaryMuscles;
  final List<MuscleActivation> secondaryMuscles;
  final List<MuscleActivation> stabilizerMuscles;

  // German localization fields
  final String nameGerman;
  final String descriptionGerman;
  final List<String> instructionsGerman;
  final List<String> tipsGerman;
  final List<String> commonMistakesGerman;


  const Exercise({
    required this.id,
    required this.nameEnglish,
    required this.lottieAsset,
    required this.durationSeconds,
    required this.restSeconds,
    required this.category,
    required this.caloriesPerMinute,
    required this.type,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.stabilizerMuscles = const [],
    required this.nameGerman,
    required this.descriptionGerman,
    this.instructionsGerman = const [],
    this.tipsGerman = const [],
    this.commonMistakesGerman = const [],
  });

  @override
  List<Object?> get props => [
        id,
        nameEnglish,
        lottieAsset,
        durationSeconds,
        restSeconds,
        category,
        caloriesPerMinute,
        type,
        primaryMuscles,
        secondaryMuscles,
        stabilizerMuscles,
        nameGerman,
        descriptionGerman,
        instructionsGerman,
        tipsGerman,
        commonMistakesGerman,
      ];

  Exercise copyWith({
    String? id,
    String? nameEnglish,
    String? lottieAsset,
    int? durationSeconds,
    int? restSeconds,
    ExerciseCategory? category,
    int? caloriesPerMinute,
    ExerciseType? type,
    List<MuscleActivation>? primaryMuscles,
    List<MuscleActivation>? secondaryMuscles,
    List<MuscleActivation>? stabilizerMuscles,
    String? nameGerman,
    String? descriptionGerman,
    List<String>? instructionsGerman,
    List<String>? tipsGerman,
    List<String>? commonMistakesGerman,
  }) {
    return Exercise(
      id: id ?? this.id,
      nameEnglish: nameEnglish ?? this.nameEnglish,
      lottieAsset: lottieAsset ?? this.lottieAsset,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      restSeconds: restSeconds ?? this.restSeconds,
      category: category ?? this.category,
      caloriesPerMinute: caloriesPerMinute ?? this.caloriesPerMinute,
      type: type ?? this.type,
      primaryMuscles: primaryMuscles ?? this.primaryMuscles,
      secondaryMuscles: secondaryMuscles ?? this.secondaryMuscles,
      stabilizerMuscles: stabilizerMuscles ?? this.stabilizerMuscles,
      nameGerman: nameGerman ?? this.nameGerman,
      descriptionGerman: descriptionGerman ?? this.descriptionGerman,
      instructionsGerman: instructionsGerman ?? this.instructionsGerman,
      tipsGerman: tipsGerman ?? this.tipsGerman,
      commonMistakesGerman: commonMistakesGerman ?? this.commonMistakesGerman,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': nameEnglish, // Keep 'name' for backward compatibility if needed
      'lottieAsset': lottieAsset,
      'durationSeconds': durationSeconds,
      'restSeconds': restSeconds,
      'category': category.toString().split('.').last,
      'caloriesPerMinute': caloriesPerMinute,
      'type': type.toString().split('.').last,
      'primaryMuscles': primaryMuscles.map((m) => m.toJson()).toList(),
      'secondaryMuscles': secondaryMuscles.map((m) => m.toJson()).toList(),
      'stabilizerMuscles': stabilizerMuscles.map((m) => m.toJson()).toList(),
      'nameGerman': nameGerman,
      'descriptionGerman': descriptionGerman,
      'instructionsGerman': instructionsGerman,
      'tipsGerman': tipsGerman,
      'commonMistakesGerman': commonMistakesGerman,
    };
  }

  factory Exercise.fromJson(Map<String, dynamic> json) {
    return Exercise(
      id: json['id'] as String,
      // Handle old 'name' and 'description' fields gracefully
      nameEnglish: json['nameEnglish'] as String? ?? json['name'] as String,
      lottieAsset: json['lottieAsset'] as String,
      durationSeconds: json['durationSeconds'] as int,
      restSeconds: json['restSeconds'] as int,
      category: ExerciseCategory.values.firstWhere(
        (e) => e.toString().split('.').last == json['category'],
        orElse: () => ExerciseCategory.fullBody,
      ),
      caloriesPerMinute: json['caloriesPerMinute'] as int,
      type: ExerciseType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => ExerciseType.ISOLATION,
      ),
      primaryMuscles: (json['primaryMuscles'] as List? ?? [])
          .map((m) => MuscleActivation.fromJson(m))
          .toList(),
      secondaryMuscles: (json['secondaryMuscles'] as List? ?? [])
          .map((m) => MuscleActivation.fromJson(m))
          .toList(),
      stabilizerMuscles: (json['stabilizerMuscles'] as List? ?? [])
          .map((m) => MuscleActivation.fromJson(m))
          .toList(),
      nameGerman: json['nameGerman'] as String? ?? '',
      descriptionGerman: json['descriptionGerman'] as String? ?? json['description'] as String,
      instructionsGerman: List<String>.from(json['instructionsGerman'] as List? ?? json['instructions'] as List? ?? []),
      tipsGerman: List<String>.from(json['tipsGerman'] as List? ?? []),
      commonMistakesGerman: List<String>.from(json['commonMistakesGerman'] as List? ?? []),
    );
  }
}
