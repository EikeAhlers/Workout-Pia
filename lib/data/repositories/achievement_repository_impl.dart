import '../../domain/entities/achievement.dart';
import '../../domain/repositories/achievement_repository.dart';
import '../datasources/local_storage_datasource.dart';

class AchievementRepositoryImpl implements AchievementRepository {
  final LocalStorageDataSource _localDataSource;
  static const String _achievementsKey = 'achievements';
  static const String _recentlyUnlockedKey = 'recently_unlocked_achievements';

  AchievementRepositoryImpl(this._localDataSource);

  @override
  Future<List<Achievement>> getAllAchievements() async {
    try {
      final achievementsData = await _localDataSource.getList(_achievementsKey);

      if (achievementsData.isEmpty) {
        // Initialize with default achievements if none exist
        final defaultAchievements = Achievement.getDefaultAchievements();
        await _saveAchievements(defaultAchievements);
        return defaultAchievements;
      }

      return achievementsData
          .map((data) =>
              Achievement.fromJson(Map<String, dynamic>.from(data as Map)))
          .toList();
    } catch (e) {
      // Fallback to default achievements on error
      final defaultAchievements = Achievement.getDefaultAchievements();
      await _saveAchievements(defaultAchievements);
      return defaultAchievements;
    }
  }

  @override
  Future<List<Achievement>> getUnlockedAchievements() async {
    final allAchievements = await getAllAchievements();
    return allAchievements
        .where((achievement) => achievement.isUnlocked)
        .toList();
  }

  @override
  Future<List<Achievement>> getAchievementsByCategory(
      AchievementCategory category) async {
    final allAchievements = await getAllAchievements();
    return allAchievements
        .where((achievement) => achievement.category == category)
        .toList();
  }

  @override
  Future<void> updateAchievementProgress(
      String achievementId, int progress) async {
    final achievements = await getAllAchievements();
    final achievementIndex =
        achievements.indexWhere((a) => a.id == achievementId);

    if (achievementIndex != -1) {
      final achievement = achievements[achievementIndex];
      final updatedAchievement = achievement.copyWith(
        currentProgress: progress,
      );

      achievements[achievementIndex] = updatedAchievement;
      await _saveAchievements(achievements);
    }
  }

  @override
  Future<void> unlockAchievement(String achievementId) async {
    final achievements = await getAllAchievements();
    final achievementIndex =
        achievements.indexWhere((a) => a.id == achievementId);

    if (achievementIndex != -1) {
      final achievement = achievements[achievementIndex];

      if (!achievement.isUnlocked) {
        final unlockedAchievement = achievement.copyWith(
          isUnlocked: true,
          unlockedAt: DateTime.now(),
          currentProgress:
              achievement.targetValue, // Ensure progress matches target
        );

        achievements[achievementIndex] = unlockedAchievement;
        await _saveAchievements(achievements);

        // Add to recently unlocked for notifications
        await _addToRecentlyUnlocked(unlockedAchievement);
      }
    }
  }

  @override
  Future<Achievement?> getAchievementById(String achievementId) async {
    final achievements = await getAllAchievements();
    try {
      return achievements.firstWhere((a) => a.id == achievementId);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<int> getTotalPoints() async {
    final unlockedAchievements = await getUnlockedAchievements();
    return unlockedAchievements.fold<int>(
        0, (total, achievement) => total + achievement.points);
  }

  @override
  Future<List<Achievement>> getRecentlyUnlockedAchievements() async {
    try {
      final recentlyUnlockedData =
          await _localDataSource.getList(_recentlyUnlockedKey);
      return recentlyUnlockedData
          .map((data) =>
              Achievement.fromJson(Map<String, dynamic>.from(data as Map)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  @override
  Future<void> markAchievementsAsSeen(List<String> achievementIds) async {
    final recentlyUnlocked = await getRecentlyUnlockedAchievements();
    final filteredAchievements = recentlyUnlocked
        .where((achievement) => !achievementIds.contains(achievement.id))
        .toList();

    await _localDataSource.saveList(
      _recentlyUnlockedKey,
      filteredAchievements.map((a) => a.toJson()).toList(),
    );
  }

  @override
  Future<void> resetAllAchievements() async {
    final defaultAchievements = Achievement.getDefaultAchievements();
    await _saveAchievements(defaultAchievements);
    await _localDataSource.delete(_recentlyUnlockedKey);
  }

  /// Save achievements to local storage
  Future<void> _saveAchievements(List<Achievement> achievements) async {
    await _localDataSource.saveList(
      _achievementsKey,
      achievements.map((a) => a.toJson()).toList(),
    );
  }

  /// Add achievement to recently unlocked list
  Future<void> _addToRecentlyUnlocked(Achievement achievement) async {
    final recentlyUnlocked = await getRecentlyUnlockedAchievements();

    // Avoid duplicates
    if (!recentlyUnlocked.any((a) => a.id == achievement.id)) {
      recentlyUnlocked.add(achievement);

      // Keep only last 10 recently unlocked achievements
      if (recentlyUnlocked.length > 10) {
        recentlyUnlocked.removeAt(0);
      }

      await _localDataSource.saveList(
        _recentlyUnlockedKey,
        recentlyUnlocked.map((a) => a.toJson()).toList(),
      );
    }
  }
}
