import 'package:hive/hive.dart';
import '../../domain/entities/gender.dart';

class SettingsService {
  static const String _boxName = 'settings';
  static const String _exerciseDurationKey = 'exercise_duration';
  static const String _restDurationKey = 'rest_duration';
  static const String _soundEnabledKey = 'sound_enabled';
  static const String _streakStartDateKey = 'streak_start_date';
  static const String _performanceModeKey = 'performance_mode';
  static const String _reducedAnimationsKey = 'reduced_animations';
  static const String _simplifiedGradientsKey = 'simplified_gradients';
  static const String _genderKey = 'gender';
  static const String _darkModeKey = 'dark_mode';

  // Callback for settings changes
  final List<Function()> _listeners = [];

  late Box _settingsBox;

  // Singleton pattern
  static final SettingsService _instance = SettingsService._internal();
  factory SettingsService() => _instance;
  SettingsService._internal();

  Future<void> initialize() async {
    _settingsBox = await Hive.openBox(_boxName);
  }

  // Add a listener for settings changes
  void addSettingsListener(Function() listener) {
    _listeners.add(listener);
  }

  // Remove a listener
  void removeSettingsListener(Function() listener) {
    _listeners.remove(listener);
  }

  // Notify all listeners
  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  // Exercise duration (default: 30 seconds)
  int get exerciseDuration =>
      _settingsBox.get(_exerciseDurationKey, defaultValue: 30);

  Future<void> setExerciseDuration(int duration) async {
    await _settingsBox.put(_exerciseDurationKey, duration);
    _notifyListeners();
  }

  // Rest duration (default: 10 seconds)
  int get restDuration => _settingsBox.get(_restDurationKey, defaultValue: 10);

  Future<void> setRestDuration(int duration) async {
    await _settingsBox.put(_restDurationKey, duration);
    _notifyListeners();
  }

  // Sound enabled (default: true)
  bool get soundEnabled =>
      _settingsBox.get(_soundEnabledKey, defaultValue: true);

  Future<void> setSoundEnabled(bool enabled) async {
    await _settingsBox.put(_soundEnabledKey, enabled);
    _notifyListeners();
  }

  // Streak start date (default: today)
  DateTime get streakStartDate {
    final savedDate = _settingsBox.get(_streakStartDateKey);
    return savedDate != null
        ? DateTime.parse(savedDate)
        : DateTime.now().subtract(const Duration(days: 1));
  }

  Future<void> setStreakStartDate(DateTime date) async {
    await _settingsBox.put(_streakStartDateKey, date.toIso8601String());
    _notifyListeners();
  }

  // Performance mode (default: false)
  bool get performanceModeEnabled =>
      _settingsBox.get(_performanceModeKey, defaultValue: false);

  Future<void> setPerformanceModeEnabled(bool enabled) async {
    await _settingsBox.put(_performanceModeKey, enabled);
    _notifyListeners();
  }

  // Reduced animations (default: false)
  bool get reducedAnimationsEnabled =>
      _settingsBox.get(_reducedAnimationsKey, defaultValue: false);

  Future<void> setReducedAnimationsEnabled(bool enabled) async {
    await _settingsBox.put(_reducedAnimationsKey, enabled);
    _notifyListeners();
  }

  // Simplified gradients (default: false)
  bool get simplifiedGradientsEnabled =>
      _settingsBox.get(_simplifiedGradientsKey, defaultValue: false);

  Future<void> setSimplifiedGradientsEnabled(bool enabled) async {
    await _settingsBox.put(_simplifiedGradientsKey, enabled);
    _notifyListeners();
  }

  // Gender selection (default: male)
  Gender get selectedGender {
    final genderString = _settingsBox.get(_genderKey, defaultValue: 'male');
    return Gender.values.firstWhere(
      (gender) => gender.toString().split('.').last == genderString,
      orElse: () => Gender.male,
    );
  }

  Future<void> setSelectedGender(Gender gender) async {
    await _settingsBox.put(_genderKey, gender.toString().split('.').last);
    _notifyListeners();
  }

  // Dark mode (default: false - light mode)
  bool get darkModeEnabled =>
      _settingsBox.get(_darkModeKey, defaultValue: false);

  Future<void> setDarkModeEnabled(bool enabled) async {
    await _settingsBox.put(_darkModeKey, enabled);
    _notifyListeners();
  }

  // Auto-detect performance mode based on device capabilities
  bool shouldUsePerformanceMode() {
    // If manually enabled, always use it
    if (performanceModeEnabled) return true;

    // Auto-detection logic could be added here
    // For now, just return the manual setting
    return false;
  }

  // Get all settings as a map
  Map<String, dynamic> getAllSettings() {
    return {
      'exerciseDuration': exerciseDuration,
      'restDuration': restDuration,
      'soundEnabled': soundEnabled,
      'streakStartDate': streakStartDate.toIso8601String(),
      'performanceModeEnabled': performanceModeEnabled,
      'reducedAnimationsEnabled': reducedAnimationsEnabled,
      'simplifiedGradientsEnabled': simplifiedGradientsEnabled,
      'selectedGender': selectedGender.toString().split('.').last,
      'darkModeEnabled': darkModeEnabled,
    };
  }
}
