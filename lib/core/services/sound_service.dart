import 'package:flutter/services.dart';
import 'settings_service.dart';

class SoundService {
  final SettingsService _settingsService;

  SoundService(this._settingsService);

  // Singleton pattern
  static SoundService? _instance;
  static SoundService getInstance(SettingsService settingsService) {
    _instance ??= SoundService(settingsService);
    return _instance!;
  }

  Future<void> playWorkoutStart() async {
    if (!_settingsService.soundEnabled) return;

    try {
      // Use system sound for now - in a real app you'd use audio files
      await SystemSound.play(SystemSoundType.click);
    } catch (e) {
      print('Error playing workout start sound: $e');
    }
  }

  Future<void> playExerciseTransition() async {
    if (!_settingsService.soundEnabled) return;

    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (e) {
      print('Error playing exercise transition sound: $e');
    }
  }

  Future<void> playRestStart() async {
    if (!_settingsService.soundEnabled) return;

    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (e) {
      print('Error playing rest start sound: $e');
    }
  }

  Future<void> playWorkoutComplete() async {
    if (!_settingsService.soundEnabled) return;

    try {
      // Use a different system sound for completion
      await SystemSound.play(SystemSoundType.click);
      // Play it twice for emphasis
      await Future.delayed(const Duration(milliseconds: 200));
      await SystemSound.play(SystemSoundType.click);
    } catch (e) {
      print('Error playing workout complete sound: $e');
    }
  }

  Future<void> playCountdown() async {
    if (!_settingsService.soundEnabled) return;

    try {
      await SystemSound.play(SystemSoundType.click);
    } catch (e) {
      print('Error playing countdown sound: $e');
    }
  }
}
