import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_category.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../widgets/cached_lottie.dart';
import '../../../widgets/app_card.dart';

class ExerciseLibrary extends StatefulWidget {
  final List<Exercise> exercises;
  final Function(Exercise)? onExerciseSelected;
  final Function(Exercise)? onExercisePreview;
  final String? searchQuery;
  final bool isWideFormat;

  const ExerciseLibrary({
    Key? key,
    required this.exercises,
    this.onExerciseSelected,
    this.onExercisePreview,
    this.searchQuery,
    this.isWideFormat = false,
  }) : super(key: key);

  @override
  State<ExerciseLibrary> createState() => _ExerciseLibraryState();
}

class _ExerciseLibraryState extends State<ExerciseLibrary>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final List<ExerciseCategory> _categories = ExerciseCategory.values;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _muscleTrackingService = GetIt.instance<MuscleTrackingService>();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Category Tabs
        Container(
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
              return Tab(
                text: _getCategoryDisplayName(category),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 16),

        // Exercise Grid per Category
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: _categories.map((category) {
              final categoryExercises = _getExercisesForCategory(category);

              if (categoryExercises.isEmpty) {
                return _buildEmptyState(category);
              }

              return _buildExerciseGrid(categoryExercises);
            }).toList(),
          ),
        ),
      ],
    );
  }

  List<Exercise> _getExercisesForCategory(ExerciseCategory category) {
    var exercises = widget.exercises
        .where((exercise) => exercise.category == category)
        .toList();

    // Apply search filter if provided
    if (widget.searchQuery != null && widget.searchQuery!.isNotEmpty) {
      final query = widget.searchQuery!.toLowerCase();
      exercises = exercises.where((exercise) {
        return exercise.name.toLowerCase().contains(query) ||
            exercise.description.toLowerCase().contains(query);
      }).toList();
    }

    return exercises;
  }

  Widget _buildExerciseGrid(List<Exercise> exercises) {
    if (widget.isWideFormat) {
      // Wide list format
      return ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildWideExerciseCard(exercises[index]),
          );
        },
      );
    } else {
      // Grid format with fixed aspect ratio
      return GridView.builder(
        padding: const EdgeInsets.all(8),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 200, // Maximum width for each card
          mainAxisExtent: 230, // Fixed height to match our card height
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          return _buildExerciseCard(exercises[index]);
        },
      );
    }
  }

  Widget _buildWideExerciseCard(Exercise exercise) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(exercise.id);

    return SizedBox(
      height: 120, // Fixed height to prevent overflow
      child: AppCard(
        onTap: () => widget.onExerciseSelected?.call(exercise),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise Animation Preview with fixed size
            Container(
              width: 80,
              height: 80,
              margin: const EdgeInsets.all(8.0),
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

            // Exercise Details with fixed layout
            Expanded(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Clearly visible muscle groups trained
                    _buildTargetMuscleGroups(exerciseMapping),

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

                        const SizedBox(width: 16),

                        // Calories
                        Icon(
                          Icons.local_fire_department,
                          size: 14,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${exercise.caloriesPerMinute}/min',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Action Buttons with fixed width
            SizedBox(
              width: 44,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Preview Button
                    GestureDetector(
                      onTap: () => widget.onExercisePreview?.call(exercise),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.play_arrow,
                          size: 16,
                          color: AppColors.accent,
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Add Button
                    GestureDetector(
                      onTap: () => widget.onExerciseSelected?.call(exercise),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.add,
                          size: 16,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseCard(Exercise exercise) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(exercise.id);

    return SizedBox(
      height: 230, // Fixed height to prevent overflow
      child: AppCard(
        onTap: () => widget.onExerciseSelected?.call(exercise),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise Animation Preview
            SizedBox(
              height: 90, // Fixed height for animation
              width: double.infinity,
              child: Container(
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

            // Fixed height content area
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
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
                      maxLines: 3, // Changed from 2 to 3
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 4),

                    // Clearly visible muscle groups trained
                    _buildTargetMuscleGroups(exerciseMapping),

                    const Spacer(),

                    // Exercise Info Row - bottom aligned
                    SizedBox(
                      height: 24, // Fixed height for bottom row
                      child: Row(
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

                          // Action Buttons
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Preview Button
                              GestureDetector(
                                onTap: () =>
                                    widget.onExercisePreview?.call(exercise),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.accent.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(
                                    Icons.play_arrow,
                                    size: 16,
                                    color: AppColors.accent,
                                  ),
                                ),
                              ),

                              const SizedBox(width: 6),

                              // Add Button
                              GestureDetector(
                                onTap: () =>
                                    widget.onExerciseSelected?.call(exercise),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    size: 16,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // New method to clearly show targeted muscle groups
  Widget _buildTargetMuscleGroups(ExerciseMuscleMapping? mapping) {
    if (mapping == null || mapping.muscleWeights.isEmpty) {
      return const SizedBox(height: 24); // Maintain layout even when no muscles
    }

    // Get the top 2 muscle groups (to save space)
    final sortedMuscles = mapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final primaryMuscles = sortedMuscles.take(2).toList();

    return SizedBox(
      height: 24, // Fixed height for muscle groups
      child: Row(
        children: primaryMuscles.map((entry) {
          final muscleId = entry.key;
          final muscleGroup = _muscleTrackingService.getMuscleGroup(muscleId);
          final impactValue = entry.value;

          // Determine color based on impact level
          Color tagColor;
          if (impactValue >= 0.7) {
            tagColor = AppColors.primary; // High impact
          } else if (impactValue >= 0.4) {
            tagColor = AppColors.accent; // Medium impact
          } else {
            tagColor = AppColors.success; // Low impact
          }

          return Flexible(
            child: Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: tagColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: tagColor.withValues(alpha: 0.3)),
                ),
                child: Text(
                  muscleGroup?.name ?? muscleId,
                  style: AppTextStyles.caption.copyWith(
                    color: tagColor,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
            Icons.fitness_center,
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
            widget.searchQuery != null && widget.searchQuery!.isNotEmpty
                ? 'Versuche einen anderen Suchbegriff'
                : 'Keine Übungen in dieser Kategorie verfügbar',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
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
