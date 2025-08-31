import '../entities/achievement.dart';

abstract class AchievementRepository {
  /// Get all achievements with current progress
  Future<List<Achievement>> getAllAchievements();

  /// Get unlocked achievements only
  Future<List<Achievement>> getUnlockedAchievements();

  /// Get achievements by category
  Future<List<Achievement>> getAchievementsByCategory(
      AchievementCategory category);

  /// Update achievement progress
  Future<void> updateAchievementProgress(String achievementId, int progress);

  /// Unlock an achievement
  Future<void> unlockAchievement(String achievementId);

  /// Get achievement by ID
  Future<Achievement?> getAchievementById(String achievementId);

  /// Get total achievement points earned
  Future<int> getTotalPoints();

  /// Get achievements that were recently unlocked (for notifications)
  Future<List<Achievement>> getRecentlyUnlockedAchievements();

  /// Mark achievements as seen (clear notification flag)
  Future<void> markAchievementsAsSeen(List<String> achievementIds);

  /// Reset all achievement progress (for testing/debugging)
  Future<void> resetAllAchievements();
}
