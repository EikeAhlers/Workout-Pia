import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/exercise_category.dart';
import '../../../data/data/default_workouts.dart';
import '../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../core/services/muscle_tracking_service.dart';
import '../../widgets/app_card.dart';
import '../../widgets/cached_lottie.dart';
import '../../widgets/enhanced_muscle_display.dart';
import '../custom_workout/widgets/exercise_preview_dialog.dart';

class ExerciseLibraryPage extends StatefulWidget {
  const ExerciseLibraryPage({Key? key}) : super(key: key);

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  List<Exercise> _allExercises = [];
  String _searchQuery = '';
  final List<ExerciseCategory> _categories = ExerciseCategory.values;
  bool _isLoading = true;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    _loadExercises();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadExercises() {
    setState(() {
      _allExercises = DefaultWorkouts.getDefaultExercises();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Übungs-Bibliothek',
          style: AppTextStyles.headline2,
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search Bar
                Container(
                  padding: const EdgeInsets.all(20),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Übungen suchen...',
                      prefixIcon: Icon(
                        Icons.search,
                        color: AppColors.textSecondary,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.clear,
                                color: AppColors.textSecondary,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.surfaceVariant,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),

                // Exercise Count Info
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_getFilteredExercises().length} von ${_allExercises.length} Übungen',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Category Tabs
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      tabAlignment: TabAlignment.start,
                      indicator: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      labelColor: Colors.white,
                      unselectedLabelColor: AppColors.textSecondary,
                      labelStyle: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      unselectedLabelStyle: AppTextStyles.caption,
                      tabs: _categories.map((category) {
                        final count = _getExercisesForCategory(category).length;
                        return Tab(
                          text: '${_getCategoryDisplayName(category)} ($count)',
                        );
                      }).toList(),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Exercise Grid per Category
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: _categories.map((category) {
                      final categoryExercises =
                          _getExercisesForCategory(category);

                      if (categoryExercises.isEmpty) {
                        return _buildEmptyState(category);
                      }

                      return _buildExerciseGrid(categoryExercises);
                    }).toList(),
                  ),
                ),
              ],
            ),
    );
  }

  List<Exercise> _getFilteredExercises() {
    if (_searchQuery.isEmpty) return _allExercises;

    final query = _searchQuery.toLowerCase();
    return _allExercises.where((exercise) {
      return exercise.name.toLowerCase().contains(query) ||
          exercise.description.toLowerCase().contains(query) ||
          exercise.instructions
              .any((instruction) => instruction.toLowerCase().contains(query));
    }).toList();
  }

  List<Exercise> _getExercisesForCategory(ExerciseCategory category) {
    return _getFilteredExercises()
        .where((exercise) => exercise.category == category)
        .toList();
  }

  Widget _buildExerciseGrid(List<Exercise> exercises) {
    return GridView.builder(
      padding: const EdgeInsets.all(20),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: exercises.length,
      itemBuilder: (context, index) {
        return _buildExerciseCard(exercises[index]);
      },
    );
  }

  Widget _buildExerciseCard(Exercise exercise) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(exercise.id);

    return AppCard(
      onTap: () => _showExerciseDetails(exercise),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Exercise Animation Preview
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: CachedLottie(
                  asset: exercise.lottieAsset,
                  fit: BoxFit.contain,
                  repeat: true,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Exercise Details
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Exercise Name
                Text(
                  exercise.name,
                  style: AppTextStyles.body1.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 4),

                // Exercise Description
                Text(
                  exercise.description,
                  style: AppTextStyles.caption,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),

                const SizedBox(height: 8),

                // Muscle Tags (New)
                MuscleTagsDisplay(
                  exerciseId: exercise.id,
                  maxTags: 2,
                ),

                const SizedBox(height: 8),

                // Muscle Impact Visualization (New)
                if (exerciseMapping != null) ...[
                  _buildMuscleImpactBar(exerciseMapping),
                  const SizedBox(height: 8),
                ],

                const Spacer(),

                // Exercise Info Row
                Row(
                  children: [
                    // Duration
                    Icon(
                      Icons.timer,
                      size: 14,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${exercise.durationSeconds}s',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),

                    const Spacer(),

                    // Calories
                    Icon(
                      Icons.local_fire_department,
                      size: 14,
                      color: AppColors.accent,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${exercise.caloriesPerMinute}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // New method to build muscle impact visualization bar
  Widget _buildMuscleImpactBar(ExerciseMuscleMapping mapping) {
    // Get primary muscles (highest impact)
    final sortedMuscles = mapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final primaryMuscles = sortedMuscles.take(3).toList();

    return Container(
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: primaryMuscles.asMap().entries.map((entry) {
          final index = entry.key;
          final muscleEntry = entry.value;
          final impactValue = muscleEntry.value;

          // Convert 0.0-1.0 scale to 1-10 point system
          final impactPoints = (impactValue * 10).round().clamp(1, 10);

          // Calculate width based on impact (minimum 20% for visibility)
          final widthPercentage = (0.2 + (impactValue * 0.8)).clamp(0.2, 1.0);

          // Determine color based on impact level
          Color impactColor;
          if (impactPoints >= 7) {
            impactColor = AppColors.primary; // High impact
          } else if (impactPoints >= 4) {
            impactColor = AppColors.accent; // Medium impact
          } else {
            impactColor = AppColors.success; // Low impact
          }

          return Expanded(
            flex: (widthPercentage * 100).round(),
            child: Container(
              margin: EdgeInsets.only(
                left: index == 0 ? 0 : 2,
                right: index == primaryMuscles.length - 1 ? 0 : 2,
              ),
              decoration: BoxDecoration(
                color: impactColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '$impactPoints',
                  style: AppTextStyles.caption.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState(ExerciseCategory category) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Keine Übungen gefunden',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? 'Versuche einen anderen Suchbegriff'
                : 'Keine Übungen in dieser Kategorie verfügbar',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (_searchQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
              child: Text(
                'Suche zurücksetzen',
                style: AppTextStyles.button.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showExerciseDetails(Exercise exercise) {
    showDialog(
      context: context,
      builder: (context) => ExercisePreviewDialog(exercise: exercise),
    );
  }

  String _getCategoryDisplayName(ExerciseCategory category) {
    switch (category) {
      case ExerciseCategory.fullBody:
        return 'Ganzkörper';
      case ExerciseCategory.abs:
        return 'Bauch';
      case ExerciseCategory.legs:
        return 'Beine';
      case ExerciseCategory.arms:
        return 'Arme';
      case ExerciseCategory.cardio:
        return 'Cardio';
    }
  }
}
