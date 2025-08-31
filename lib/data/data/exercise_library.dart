import '../../domain/entities/exercise.dart';
import '../../domain/entities/exercise_category.dart';

class ExerciseLibrary {
  static List<Exercise> getAllExercises() {
    return [
      // Upper Body Exercises
      const Exercise(
        id: 'pushups',
        nameEnglish: 'Push-ups',
        nameGerman: 'Liegestütze',
        descriptionGerman: 'Klassische Liegestütze für Brust, Schultern und Trizeps',
        lottieAsset: 'lotties/pushups.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Beginne in der Plank-Position',
          'Hände schulterbreit auseinander',
          'Senke den Körper bis die Brust fast den Boden berührt',
          'Drücke dich kraftvoll nach oben',
          'Halte den Körper gerade'
        ],
      ),
      const Exercise(
        id: 'tricep_dips',
        nameEnglish: 'Tricep Dips',
        nameGerman: 'Trizeps-Dips',
        descriptionGerman: 'Effektive Übung für die Rückseite der Oberarme',
        lottieAsset: 'lotties/tricep-dips.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 6,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Setze dich auf eine Stuhl- oder Bankkante',
          'Hände neben dem Körper platzieren',
          'Rutsche vom Sitz und senke den Körper',
          'Drücke dich mit den Armen nach oben',
          'Halte die Ellbogen nah am Körper'
        ],
      ),
      const Exercise(
        id: 'pike_pushups',
        nameEnglish: 'Pike Push-ups',
        nameGerman: 'Pike Liegestütze',
        descriptionGerman: 'Liegestütze in Pike-Position für Schultern',
        lottieAsset: 'lotties/pike_pushups.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 7,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Beginne in der Plank-Position',
          'Hebe das Gesäß hoch in Pike-Position',
          'Senke den Kopf Richtung Boden',
          'Drücke dich zurück in die Pike-Position',
          'Halte die Beine gestreckt'
        ],
      ),

      // Lower Body Exercises
      const Exercise(
        id: 'squats',
        nameEnglish: 'Squats',
        nameGerman: 'Kniebeugen',
        descriptionGerman: 'Grundübung für Beine und Gesäß',
        lottieAsset: 'lotties/squats.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe mit den Füßen schulterbreit auseinander',
          'Senke das Gesäß nach hinten und unten',
          'Halte den Rücken gerade',
          'Gehe so tief wie möglich',
          'Drücke dich kraftvoll nach oben'
        ],
      ),
      const Exercise(
        id: 'lunges',
        nameEnglish: 'Lunges',
        nameGerman: 'Ausfallschritte',
        descriptionGerman: 'Einbeinige Übung für Beine und Balance',
        lottieAsset: 'lotties/lunges.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 7,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe aufrecht mit den Füßen hüftbreit',
          'Mache einen großen Schritt nach vorn',
          'Senke das hintere Knie Richtung Boden',
          'Drücke dich zurück in die Ausgangsposition',
          'Wechsle die Beine ab'
        ],
      ),
      const Exercise(
        id: 'calf_raises',
        nameEnglish: 'Calf Raises',
        nameGerman: 'Wadenheben',
        descriptionGerman: 'Isolationsübung für die Wadenmuskulatur',
        lottieAsset: 'lotties/calf_raises.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 4,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Stehe aufrecht mit den Füßen hüftbreit',
          'Hebe dich auf die Zehenspitzen',
          'Halte kurz die Spannung',
          'Senke die Fersen kontrolliert ab',
          'Wiederhole die Bewegung'
        ],
      ),
      const Exercise(
        id: 'glute_bridges',
        nameEnglish: 'Glute Bridges',
        nameGerman: 'Gesäßbrücke',
        descriptionGerman: 'Aktivierung der Gesäßmuskulatur',
        lottieAsset: 'lotties/glute_bridges.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Lege dich auf den Rücken',
          'Stelle die Füße hüftbreit auf',
          'Hebe das Gesäß vom Boden',
          'Spanne die Gesäßmuskeln an',
          'Senke kontrolliert ab'
        ],
      ),

      // Core Exercises
      const Exercise(
        id: 'plank',
        nameEnglish: 'Plank',
        nameGerman: 'Plank',
        descriptionGerman: 'Isometrische Übung für die Körpermitte',
        lottieAsset: 'lotties/plank.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Beginne in der Liegestütz-Position',
          'Stütze dich auf die Unterarme',
          'Halte den Körper in einer geraden Linie',
          'Spanne Bauch und Gesäß an',
          'Atme gleichmäßig weiter'
        ],
      ),
      const Exercise(
        id: 'crunches',
        nameEnglish: 'Crunches',
        nameGerman: 'Crunches',
        descriptionGerman: 'Klassische Bauchmuskelübung',
        lottieAsset: 'lotties/crunches.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 4,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Lege dich auf den Rücken',
          'Stelle die Füße auf, Knie angewinkelt',
          'Hände hinter den Kopf',
          'Hebe Kopf und Schultern vom Boden',
          'Senke kontrolliert ab'
        ],
      ),
      const Exercise(
        id: 'bicycle_crunches',
        nameEnglish: 'Bicycle Crunches',
        nameGerman: 'Fahrrad Crunches',
        descriptionGerman: 'Dynamische Bauchübung mit Rotation',
        lottieAsset: 'lotties/bicycle_crunches.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 6,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Lege dich auf den Rücken',
          'Hebe die Beine an, Knie angewinkelt',
          'Hände hinter den Kopf',
          'Führe Ellbogen zum gegenüberliegenden Knie',
          'Wechsle die Seiten ab'
        ],
      ),
      const Exercise(
        id: 'mountain_climbers',
        nameEnglish: 'Mountain Climbers',
        nameGerman: 'Bergsteiger',
        descriptionGerman: 'Dynamische Ganzkörperübung',
        lottieAsset: 'lotties/mountain-climbers.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 10,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Beginne in der Plank-Position',
          'Ziehe ein Knie zur Brust',
          'Wechsle schnell die Beine',
          'Halte die Hüfte stabil',
          'Atme gleichmäßig'
        ],
      ),

      // Cardio Exercises
      const Exercise(
        id: 'jumping_jacks',
        nameEnglish: 'Jumping Jacks',
        nameGerman: 'Hampelmänner',
        descriptionGerman: 'Klassische Cardio-Übung',
        lottieAsset: 'lotties/jumping-jacks.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 8,
        type: ExerciseType.CARDIO,
        instructionsGerman: [
          'Stehe aufrecht, Arme an den Seiten',
          'Springe und spreize die Beine',
          'Hebe gleichzeitig die Arme über den Kopf',
          'Springe zurück in die Ausgangsposition',
          'Halte einen gleichmäßigen Rhythmus'
        ],
      ),
      const Exercise(
        id: 'high_knees',
        nameEnglish: 'High Knees',
        nameGerman: 'Knie hoch',
        descriptionGerman: 'Laufen auf der Stelle mit hohen Knien',
        lottieAsset: 'lotties/high-knees.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 9,
        type: ExerciseType.CARDIO,
        instructionsGerman: [
          'Stehe aufrecht',
          'Laufe auf der Stelle',
          'Hebe die Knie so hoch wie möglich',
          'Schwinge die Arme mit',
          'Halte ein schnelles Tempo'
        ],
      ),
      const Exercise(
        id: 'butt_kicks',
        nameEnglish: 'Butt Kicks',
        nameGerman: 'Fersenkicks',
        descriptionGerman: 'Laufen mit Fersen zum Gesäß',
        lottieAsset: 'lotties/butt_kicks.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 8,
        type: ExerciseType.CARDIO,
        instructionsGerman: [
          'Stehe aufrecht',
          'Laufe auf der Stelle',
          'Bringe die Fersen zum Gesäß',
          'Schwinge die Arme mit',
          'Halte ein schnelles Tempo'
        ],
      ),

      // Full Body Exercises
      const Exercise(
        id: 'burpees',
        nameEnglish: 'Burpees',
        nameGerman: 'Burpees',
        descriptionGerman: 'Intensive Ganzkörperübung',
        lottieAsset: 'lotties/burpees.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.fullBody,
        caloriesPerMinute: 12,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe aufrecht',
          'Gehe in die Hocke, Hände auf den Boden',
          'Springe in die Plank-Position',
          'Mache einen Liegestütz (optional)',
          'Springe zurück und hoch mit Armen über Kopf'
        ],
      ),
      const Exercise(
        id: 'star_jumps',
        nameEnglish: 'Star Jumps',
        nameGerman: 'Sternsprünge',
        descriptionGerman: 'Explosive Ganzkörperbewegung',
        lottieAsset: 'lotties/star_jumps.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.fullBody,
        caloriesPerMinute: 10,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe in der Hocke',
          'Springe explosiv hoch',
          'Spreize Arme und Beine wie einen Stern',
          'Lande weich in der Hocke',
          'Wiederhole die Bewegung'
        ],
      ),
    ];
  }

  static List<Exercise> getExercisesByCategory(ExerciseCategory category) {
    return getAllExercises()
        .where((exercise) => exercise.category == category)
        .toList();
  }

  static Exercise? getExerciseById(String id) {
    try {
      return getAllExercises().firstWhere((exercise) => exercise.id == id);
    } catch (e) {
      return null;
    }
  }
}
