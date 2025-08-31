import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/services/settings_service.dart';
import '../../../core/di/injection_container.dart' as di;
import '../../../domain/repositories/progress_repository.dart';
import '../../../domain/entities/gender.dart';
import '../../widgets/app_card.dart';
import '../../widgets/app_button.dart';
import '../exercise_library/exercise_library_page.dart';
import '../custom_workout/custom_workout_builder_page.dart';
import '../achievements/achievements_page.dart';
import 'widgets/streak_adjustment_dialog.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late SettingsService _settingsService;
  bool _soundEnabled = true;
  int _exerciseDuration = 30;
  int _restDuration = 10;
  bool _performanceModeEnabled = false;
  bool _reducedAnimationsEnabled = false;
  bool _darkModeEnabled = false;
  Gender _selectedGender = Gender.male;

  @override
  void initState() {
    super.initState();
    _settingsService = di.sl<SettingsService>();
    _loadSettings();
  }

  void _loadSettings() {
    setState(() {
      _soundEnabled = _settingsService.soundEnabled;
      _exerciseDuration = _settingsService.exerciseDuration;
      _restDuration = _settingsService.restDuration;
      _performanceModeEnabled = _settingsService.performanceModeEnabled;
      _reducedAnimationsEnabled = _settingsService.reducedAnimationsEnabled;
      _darkModeEnabled = _settingsService.darkModeEnabled;
      _selectedGender = _settingsService.selectedGender;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload settings when returning to this page
    _loadSettings();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Einstellungen',
          style: AppTextStyles.headline2,
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Training',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildExerciseDurationSetting(),
                const SizedBox(height: 12),
                _buildRestDurationSetting(),
                const SizedBox(height: 24),
                Text(
                  'Audio',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildSoundSetting(),
                const SizedBox(height: 24),
                Text(
                  'Avatar',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildGenderSetting(),
                const SizedBox(height: 24),
                Text(
                  'Workouts',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildWorkoutSettings(),
                const SizedBox(height: 24),
                Text(
                  'Fortschritt',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildProgressSettings(),
                const SizedBox(height: 24),
                Text(
                  'Performance',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildPerformanceSettings(),
                const SizedBox(height: 24),
                Text(
                  'Daten',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildDataSettings(),
                const SizedBox(height: 24),
                Text(
                  'Unterstützung',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildSupportSection(),
                const SizedBox(height: 24),
                Text(
                  'Über die App',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 12),
                _buildAboutSection(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseDurationSetting() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Übungsdauer',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${_exerciseDuration}s',
                style: AppTextStyles.body1.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _exerciseDuration.toDouble(),
            min: 15,
            max: 60,
            divisions: 9,
            activeColor: AppColors.primary,
            onChanged: (value) {
              setState(() {
                _exerciseDuration = value.round();
              });
              _settingsService.setExerciseDuration(_exerciseDuration);

              // Show feedback
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Übungsdauer: ${_exerciseDuration}s'),
                  duration: const Duration(milliseconds: 800),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
          Text(
            'Dauer jeder Übung in Sekunden',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildRestDurationSetting() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Pausendauer',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${_restDuration}s',
                style: AppTextStyles.body1.copyWith(
                  color: AppColors.accent,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: _restDuration.toDouble(),
            min: 5,
            max: 30,
            divisions: 5,
            activeColor: AppColors.accent,
            onChanged: (value) {
              setState(() {
                _restDuration = value.round();
              });
              _settingsService.setRestDuration(_restDuration);

              // Show feedback
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Pausendauer: ${_restDuration}s'),
                  duration: const Duration(milliseconds: 800),
                  backgroundColor: AppColors.accent,
                ),
              );
            },
          ),
          Text(
            'Pause zwischen den Übungen in Sekunden',
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  Widget _buildSoundSetting() {
    return AppCard(
      child: Row(
        children: [
          Icon(
            _soundEnabled ? Icons.volume_up : Icons.volume_off,
            color: _soundEnabled ? AppColors.primary : AppColors.textTertiary,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ton aktiviert',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Audio-Hinweise während des Trainings',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Switch(
            value: _soundEnabled,
            onChanged: (value) {
              setState(() {
                _soundEnabled = value;
              });
              _settingsService.setSoundEnabled(_soundEnabled);

              // Show feedback
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(_soundEnabled ? 'Ton aktiviert' : 'Ton deaktiviert'),
                  duration: const Duration(milliseconds: 800),
                  backgroundColor: _soundEnabled
                      ? AppColors.success
                      : AppColors.textSecondary,
                ),
              );
            },
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutSettings() {
    return Column(
      children: [
        AppCard(
          child: Row(
            children: [
              Icon(
                Icons.fitness_center,
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Eigenes Workout erstellen',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Erstelle personalisierte Trainings',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          onTap: _openCustomWorkoutBuilder,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Row(
            children: [
              Icon(
                Icons.library_books,
                color: AppColors.accent,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Übungs-Bibliothek',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Entdecke alle verfügbaren Übungen',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          onTap: _openExerciseLibrary,
        ),
      ],
    );
  }

  Widget _buildProgressSettings() {
    return AppCard(
      child: Row(
        children: [
          Icon(
            Icons.trending_up,
            color: AppColors.accent,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Streak anpassen',
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'Startdatum der aktuellen Serie festlegen',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: AppColors.textTertiary,
          ),
        ],
      ),
      onTap: _adjustStreak,
    );
  }

  Widget _buildPerformanceSettings() {
    return Column(
      children: [
        // Performance Mode Toggle
        AppCard(
          child: Row(
            children: [
              Icon(
                _performanceModeEnabled ? Icons.speed : Icons.speed_outlined,
                color: _performanceModeEnabled
                    ? AppColors.primary
                    : AppColors.textTertiary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Performance Modus',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Optimiert für ältere Geräte',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Switch(
                value: _performanceModeEnabled,
                onChanged: (value) {
                  setState(() {
                    _performanceModeEnabled = value;
                  });
                  _settingsService
                      .setPerformanceModeEnabled(_performanceModeEnabled);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_performanceModeEnabled
                          ? 'Performance Modus aktiviert'
                          : 'Performance Modus deaktiviert'),
                      duration: const Duration(milliseconds: 800),
                      backgroundColor: _performanceModeEnabled
                          ? AppColors.success
                          : AppColors.textSecondary,
                    ),
                  );
                },
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Reduced Animations
        AppCard(
          child: Row(
            children: [
              Icon(
                _reducedAnimationsEnabled
                    ? Icons.animation
                    : Icons.animation_outlined,
                color: _reducedAnimationsEnabled
                    ? AppColors.accent
                    : AppColors.textTertiary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Reduzierte Animationen',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Weniger Animationen für bessere Performance',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Switch(
                value: _reducedAnimationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _reducedAnimationsEnabled = value;
                  });
                  _settingsService
                      .setReducedAnimationsEnabled(_reducedAnimationsEnabled);
                },
                activeColor: AppColors.accent,
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Dark Mode
        AppCard(
          child: Row(
            children: [
              Icon(
                _darkModeEnabled ? Icons.dark_mode : Icons.light_mode,
                color: _darkModeEnabled
                    ? AppColors.primary
                    : AppColors.textTertiary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dunkles Design',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Dunkler Modus für bessere Sichtbarkeit bei schwachem Licht',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Switch(
                value: _darkModeEnabled,
                onChanged: (value) {
                  setState(() {
                    _darkModeEnabled = value;
                  });
                  _settingsService.setDarkModeEnabled(_darkModeEnabled);

                  // Show feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_darkModeEnabled
                          ? 'Dunkles Design aktiviert'
                          : 'Helles Design aktiviert'),
                      duration: const Duration(milliseconds: 800),
                      backgroundColor: _darkModeEnabled
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  );
                },
                activeColor: AppColors.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDataSettings() {
    return Column(
      children: [
        AppCard(
          child: Row(
            children: [
              Icon(
                Icons.delete_outline,
                color: AppColors.error,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Fortschritt zurücksetzen',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.error,
                      ),
                    ),
                    Text(
                      'Alle Trainingsdaten löschen',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          onTap: _resetProgress,
        ),
      ],
    );
  }

  Widget _buildSupportSection() {
    return Column(
      children: [
        AppCard(
          child: Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: AppColors.accent,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Erfolge',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Deine Achievements und Fortschritte',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          onTap: _openAchievements,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Row(
            children: [
              Icon(
                Icons.library_books,
                color: AppColors.primary,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Übungs-Bibliothek',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Alle verfügbaren Übungen ansehen',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          onTap: _openExerciseLibrary,
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _buildAboutSection() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'FreeFitness - 7-Minuten Training',
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'Version 1.0.0',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'FreeFitness ist eine moderne, offline-first Fitness-App für schnelle und effektive 7-Minuten Workouts. Trainiere überall und jederzeit ohne Internetverbindung mit professionellen Animationen und personalisierten Einstellungen.',
            style: AppTextStyles.body2,
          ),
        ],
      ),
    );
  }

  void _resetProgress() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Fortschritt zurücksetzen?',
          style: AppTextStyles.headline3,
        ),
        content: Text(
          'Alle deine Trainingsdaten werden unwiderruflich gelöscht. Diese Aktion kann nicht rückgängig gemacht werden.',
          style: AppTextStyles.body1,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Abbrechen',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          AppButton(
            text: 'Zurücksetzen',
            onPressed: () async {
              Navigator.of(context).pop();

              try {
                // Reset streak to now
                final progressRepo = di.sl<ProgressRepository>();
                await progressRepo.adjustStreak(
                    DateTime.now(), 0); // Reset streak
                Navigator.of(context).pop();

                // Show success
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Fortschritt wurde zurückgesetzt'),
                    backgroundColor: AppColors.success,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Fehler beim Zurücksetzen: $e'),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
            },
            type: AppButtonType.outline,
            width: 120,
            height: 36,
          ),
        ],
      ),
    );
  }

  void _openCustomWorkoutBuilder() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const CustomWorkoutBuilderPage(),
      ),
    );
  }

  void _openExerciseLibrary() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExerciseLibraryPage(),
      ),
    );
  }

  void _openAchievements() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AchievementsPage(),
      ),
    );
  }

  void _adjustStreak() {
    showDialog(
      context: context,
      builder: (context) => StreakAdjustmentDialog(),
    );
  }

  Widget _buildGenderSetting() {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Geschlecht auswählen',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Bestimmt die Darstellung des Avatars',
            style: AppTextStyles.caption,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedGender = Gender.male;
                    });
                    _settingsService.setSelectedGender(Gender.male);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Männlicher Avatar ausgewählt'),
                        duration: Duration(milliseconds: 800),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _selectedGender == Gender.male
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.surfaceVariant,
                      border: Border.all(
                        color: _selectedGender == Gender.male
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person,
                          color: _selectedGender == Gender.male
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Männlich',
                          style: AppTextStyles.body1.copyWith(
                            color: _selectedGender == Gender.male
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: _selectedGender == Gender.male
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedGender = Gender.female;
                    });
                    _settingsService.setSelectedGender(Gender.female);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Weiblicher Avatar ausgewählt'),
                        duration: Duration(milliseconds: 800),
                        backgroundColor: AppColors.primary,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 16),
                    decoration: BoxDecoration(
                      color: _selectedGender == Gender.female
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : AppColors.surfaceVariant,
                      border: Border.all(
                        color: _selectedGender == Gender.female
                            ? AppColors.primary
                            : AppColors.textTertiary,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_outline,
                          color: _selectedGender == Gender.female
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Weiblich',
                          style: AppTextStyles.body1.copyWith(
                            color: _selectedGender == Gender.female
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: _selectedGender == Gender.female
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
