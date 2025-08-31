import '../../domain/entities/exercise.dart';
import '../../domain/entities/workout.dart';
import '../../domain/entities/exercise_category.dart';
import '../../domain/entities/workout_category.dart';

class DefaultWorkouts {
  static List<Exercise> getDefaultExercises() {
    return [
      // Full Body Exercises
      const Exercise(
        id: 'burpees',
        nameEnglish: 'Burpees',
        nameGerman: 'Burpees',
        descriptionGerman: 'Ganzkörperübung mit Kniebeuge, Plank und Sprung',
        lottieAsset: 'lotties/burpees.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.fullBody,
        caloriesPerMinute: 12,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe aufrecht',
          'Gehe in die Hocke mit Händen am Boden',
          'Springe in die Plank-Position',
          'Mache einen Liegestütz (optional)',
          'Springe zurück in die Hocke',
          'Springe hoch mit Armen über dem Kopf'
        ],
      ),
      const Exercise(
        id: 'jumping-jacks',
        nameEnglish: 'Jumping Jacks',
        nameGerman: 'Hampelmänner',
        descriptionGerman: 'Klassische Cardio-Übung für Ganzkörper-Aktivierung',
        lottieAsset: 'lotties/jumping-jacks.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 8,
        type: ExerciseType.CARDIO,
        instructionsGerman: [
          'Stehe mit geschlossenen Beinen, Arme an den Seiten',
          'Springe und spreize die Beine schulterbreit',
          'Hebe gleichzeitig die Arme über den Kopf',
          'Springe zurück zur Ausgangsposition',
          'Halte einen gleichmäßigen Rhythmus'
        ],
      ),
      const Exercise(
        id: 'push-up',
        nameEnglish: 'Push-ups',
        nameGerman: 'Liegestütze',
        descriptionGerman: 'Oberkörper-Kraftübung für Brust, Schultern und Trizeps',
        lottieAsset: 'lotties/push_up.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 7,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Starte in Plank-Position mit schulterbreiten Händen',
          'Senke den Körper bis die Brust fast den Boden berührt',
          'Drücke dich zurück zur Ausgangsposition',
          'Halte den Körper die ganze Zeit gerade',
          'Modifiziere auf den Knien falls nötig'
        ],
      ),
      const Exercise(
        id: 'inchworm',
        nameEnglish: 'Inchworm',
        nameGerman: 'Inchworm',
        descriptionGerman: 'Dynamische Ganzkörperübung für Flexibilität und Kraft',
        lottieAsset: 'lotties/inchworm.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.fullBody,
        caloriesPerMinute: 6,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe mit hüftbreiten Füßen',
          'Beuge dich vor und lege die Hände auf den Boden',
          'Laufe mit den Händen in die Plank-Position',
          'Laufe mit den Händen zurück zu den Füßen',
          'Kehre zur stehenden Position zurück'
        ],
      ),
      const Exercise(
        id: 'hip-rotation',
        nameEnglish: 'Hip Rotation',
        nameGerman: 'Hüftrotation',
        descriptionGerman: 'Core- und Hüftmobilitätsübung',
        lottieAsset: 'lotties/hip-rotation.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.fullBody,
        caloriesPerMinute: 4,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Stehe mit schulterbreiten Füßen',
          'Lege die Hände auf die Hüften',
          'Rotiere die Hüften in großen Kreisen',
          'Führe Rotationen in beide Richtungen aus',
          'Halte den Oberkörper stabil'
        ],
      ),

      // Abs Exercises
      const Exercise(
        id: 'crunches',
        nameEnglish: 'Crunches',
        nameGerman: 'Crunches',
        descriptionGerman: 'Klassische Bauchmuskelübung für die oberen Bauchmuskeln',
        lottieAsset: 'lotties/crunches.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Liege auf dem Rücken mit angewinkelten Knien',
          'Lege die Hände hinter den Kopf oder auf die Brust',
          'Hebe die Schultern mit den Bauchmuskeln vom Boden',
          'Senke kontrolliert zurück',
          'Halte den unteren Rücken am Boden'
        ],
      ),
      const Exercise(
        id: 'leg-raises',
        nameEnglish: 'Leg Raises',
        nameGerman: 'Beinheben',
        descriptionGerman: 'Untere Bauchmuskelübung für Core-Kraft',
        lottieAsset: 'lotties/leg-raises.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 6,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Liege auf dem Rücken mit geraden Beinen',
          'Lege die Hände seitlich zur Unterstützung',
          'Hebe die Beine auf 90 Grad',
          'Senke die Beine langsam ohne den Boden zu berühren',
          'Halte den unteren Rücken gedrückt'
        ],
      ),
      const Exercise(
        id: 't-plank',
        nameEnglish: 'T-Plank',
        nameGerman: 'T-Plank',
        descriptionGerman: 'Erweiterte Plank-Variation für Core-Stabilität',
        lottieAsset: 'lotties/t-plank.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 7,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Starte in Seitplank-Position',
          'Strecke den oberen Arm zur Decke',
          'Halte die Position mit gerader Linie',
          'Wechsle zur Hälfte die Seite',
          'Halte die Hüften die ganze Zeit angehoben'
        ],
      ),

      // Legs Exercises
      const Exercise(
        id: 'lunges',
        nameEnglish: 'Lunges',
        nameGerman: 'Ausfallschritte',
        descriptionGerman: 'Unterkörperübung für Quadrizeps, Gesäß und Hamstrings',
        lottieAsset: 'lotties/lunges.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 8,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe mit hüftbreiten Füßen',
          'Mache einen Schritt nach vorn in Ausfallschritt-Position',
          'Senke das hintere Knie zum Boden',
          'Drücke dich zurück zur Ausgangsposition',
          'Wechsle die Beine oder mache erst eine Seite fertig'
        ],
      ),
      const Exercise(
        id: 'step-up',
        nameEnglish: 'Step-ups',
        nameGerman: 'Step-ups',
        descriptionGerman: 'Funktionale Beinübung mit Stufe oder Plattform',
        lottieAsset: 'lotties/step-up.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 9,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Stehe vor einer Stufe oder Plattform',
          'Steige mit einem Fuß auf die Stufe',
          'Bringe den anderen Fuß auf die Plattform',
          'Steige kontrolliert wieder herunter',
          'Wechsle das führende Bein'
        ],
      ),
      const Exercise(
        id: 'split-jump',
        nameEnglish: 'Split Jumps',
        nameGerman: 'Split-Sprünge',
        descriptionGerman: 'Explosive Beinübung mit Ausfallschritten und Sprüngen',
        lottieAsset: 'lotties/split-jump.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 11,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Starte in Ausfallschritt-Position',
          'Springe explosiv hoch',
          'Wechsle die Beinposition in der Luft',
          'Lande sanft im entgegengesetzten Ausfallschritt',
          'Wechsle mit jedem Sprung weiter'
        ],
      ),
      const Exercise(
        id: 'toe-tap',
        nameEnglish: 'Toe Taps',
        nameGerman: 'Zehentippen',
        descriptionGerman: 'Schnelle Cardio-Übung für Beinaktivierung',
        lottieAsset: 'lotties/toe-tap.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 7,
        type: ExerciseType.CARDIO,
        instructionsGerman: [
          'Stehe vor einer Stufe oder Plattform',
          'Tippe schnell mit einem Zeh auf die Plattform',
          'Wechsle die Füße schnell',
          'Halte einen schnellen Rhythmus',
          'Halte den Oberkörper stabil'
        ],
      ),

      // Additional Exercises
      const Exercise(
        id: 'mountain-climbers',
        nameEnglish: 'Mountain Climbers',
        nameGerman: 'Bergsteiger',
        descriptionGerman: 'Dynamische Cardio-Übung in Plank-Position',
        lottieAsset: 'lotties/mountain-climbers.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 10,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Starte in Plank-Position',
          'Bringe abwechselnd die Knie zur Brust',
          'Halte einen schnellen Rhythmus',
          'Halte die Hüften niedrig',
          'Atme gleichmäßig'
        ],
      ),
      const Exercise(
        id: 'wall-sit',
        nameEnglish: 'Wall Sit',
        nameGerman: 'Wandsitzen',
        descriptionGerman: 'Isometrische Beinübung für Quadrizeps-Kraft',
        lottieAsset: 'lotties/wall-sit.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.legs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Lehne dich mit dem Rücken an die Wand',
          'Rutsche herunter bis die Oberschenkel parallel zum Boden sind',
          'Halte die Position',
          'Füße schulterbreit auseinander',
          'Atme ruhig weiter'
        ],
      ),
      const Exercise(
        id: 'tricep-dips',
        nameEnglish: 'Tricep Dips',
        nameGerman: 'Trizeps-Dips',
        descriptionGerman: 'Armkraftübung für Trizeps und Schultern',
        lottieAsset: 'lotties/tricep-dips.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.arms,
        caloriesPerMinute: 6,
        type: ExerciseType.COMPOUND,
        instructionsGerman: [
          'Setze dich auf eine Stufe oder Bank',
          'Lege die Hände neben die Hüften',
          'Rutsche vom Sitz und senke den Körper',
          'Drücke dich wieder hoch',
          'Halte die Ellbogen nah am Körper'
        ],
      ),
      const Exercise(
        id: 'high-knees',
        nameEnglish: 'High Knees',
        nameGerman: 'Knie hoch',
        descriptionGerman: 'Intensive Cardio-Übung auf der Stelle',
        lottieAsset: 'lotties/high-knees.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.cardio,
        caloriesPerMinute: 9,
        type: ExerciseType.CARDIO,
        instructionsGerman: [
          'Laufe auf der Stelle',
          'Bringe die Knie so hoch wie möglich',
          'Pumpe mit den Armen',
          'Halte einen schnellen Rhythmus',
          'Lande auf den Fußballen'
        ],
      ),
      const Exercise(
        id: 'plank',
        nameEnglish: 'Plank',
        nameGerman: 'Plank',
        descriptionGerman: 'Isometrische Core-Übung für Rumpfstabilität',
        lottieAsset: 'lotties/plank.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 4,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Starte in Liegestütz-Position',
          'Halte den Körper in gerader Linie',
          'Spanne Bauch und Gesäß an',
          'Atme gleichmäßig weiter',
          'Halte die Position'
        ],
      ),
      const Exercise(
        id: 'side-plank',
        nameEnglish: 'Side Plank',
        nameGerman: 'Seitlicher Plank',
        descriptionGerman: 'Seitliche Core-Übung für schräge Bauchmuskeln',
        lottieAsset: 'lotties/side-plank.json',
        durationSeconds: 30,
        restSeconds: 10,
        category: ExerciseCategory.abs,
        caloriesPerMinute: 5,
        type: ExerciseType.ISOLATION,
        instructionsGerman: [
          'Liege auf der Seite',
          'Stütze dich auf den Unterarm',
          'Hebe die Hüften vom Boden',
          'Halte den Körper gerade',
          'Wechsle zur Hälfte die Seite'
        ],
      ),
    ];
  }

  static List<Workout> getDefaultWorkouts() {
    final exercises = getDefaultExercises();

    // Helper function to find exercises by ID
    Exercise findExercise(String id) {
      return exercises.firstWhere((e) => e.id == id);
    }

    return [
      // Full Body Workouts
      Workout(
        id: 'full-body-classic',
        name: 'Klassisches 7-Minuten Training',
        category: WorkoutCategory.fullBody,
        exercises: [
          findExercise('jumping-jacks'),
          findExercise('push-up'),
          findExercise('crunches'),
          findExercise('step-up'),
          findExercise('lunges'),
          findExercise('t-plank'),
          findExercise('burpees'),
        ],
        totalDurationMinutes: 7,
        description:
            'Das ursprüngliche 7-Minuten Training für alle wichtigen Muskelgruppen',
      ),
      Workout(
        id: 'full-body-intense',
        name: 'Intensives Ganzkörpertraining',
        category: WorkoutCategory.fullBody,
        exercises: [
          findExercise('burpees'),
          findExercise('mountain-climbers'),
          findExercise('high-knees'),
          findExercise('push-up'),
          findExercise('jumping-jacks'),
          findExercise('plank'),
          findExercise('split-jump'),
        ],
        totalDurationMinutes: 7,
        description:
            'Hochintensives Ganzkörpertraining für maximalen Kalorienverbrauch',
      ),

      // Abs Workouts
      Workout(
        id: 'abs-crusher',
        name: 'Bauch-Crusher',
        category: WorkoutCategory.abs,
        exercises: [
          findExercise('crunches'),
          findExercise('leg-raises'),
          findExercise('t-plank'),
          findExercise('crunches'),
          findExercise('leg-raises'),
          findExercise('t-plank'),
          findExercise('hip-rotation'),
        ],
        totalDurationMinutes: 7,
        description:
            'Fokussiertes Core-Training für stärkere Bauchmuskeln und bessere Stabilität',
      ),
      Workout(
        id: 'core-stability',
        name: 'Core-Stabilität',
        category: WorkoutCategory.abs,
        exercises: [
          findExercise('plank'),
          findExercise('side-plank'),
          findExercise('leg-raises'),
          findExercise('crunches'),
          findExercise('t-plank'),
          findExercise('mountain-climbers'),
          findExercise('plank'),
        ],
        totalDurationMinutes: 7,
        description:
            'Baue Core-Stabilität auf und verbessere deine Haltung mit diesen Übungen',
      ),

      // Legs Workouts
      Workout(
        id: 'leg-power',
        name: 'Beinkraft',
        category: WorkoutCategory.legs,
        exercises: [
          findExercise('lunges'),
          findExercise('step-up'),
          findExercise('split-jump'),
          findExercise('toe-tap'),
          findExercise('lunges'),
          findExercise('step-up'),
          findExercise('split-jump'),
        ],
        totalDurationMinutes: 7,
        description: 'Kraftvolles Beintraining für stärkeren Unterkörper',
      ),
      Workout(
        id: 'leg-endurance',
        name: 'Bein-Ausdauer',
        category: WorkoutCategory.legs,
        exercises: [
          findExercise('wall-sit'),
          findExercise('high-knees'),
          findExercise('lunges'),
          findExercise('step-up'),
          findExercise('toe-tap'),
          findExercise('split-jump'),
          findExercise('wall-sit'),
        ],
        totalDurationMinutes: 7,
        description:
            'Baue Beinausdauer mit diesem anhaltenden Unterkörpertraining auf',
      ),

      // Arms Workout
      Workout(
        id: 'upper-body-strength',
        name: 'Oberkörper-Kraft',
        category: WorkoutCategory.fullBody,
        exercises: [
          findExercise('push-up'),
          findExercise('tricep-dips'),
          findExercise('plank'),
          findExercise('inchworm'),
          findExercise('push-up'),
          findExercise('tricep-dips'),
          findExercise('t-plank'),
        ],
        totalDurationMinutes: 7,
        description:
            'Fokussiertes Oberkörpertraining für Arme, Schultern und Brust',
      ),
    ];
  }
}
