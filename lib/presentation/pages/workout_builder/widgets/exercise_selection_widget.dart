import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_category.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/cached_lottie.dart';
import '../../../widgets/enhanced_muscle_display.dart';

class ExerciseSelectionWidget extends StatefulWidget {
  final List<Exercise> exercises;
  final List<Exercise> selectedExercises;
  final Function(Exercise) onExerciseToggle;

  const ExerciseSelectionWidget({
    Key? key,
    required this.exercises,
    required this.selectedExercises,
    required this.onExerciseToggle,
  }) : super(key: key);

  @override
  State<ExerciseSelectionWidget> createState() =>
      _ExerciseSelectionWidgetState();
}

class _ExerciseSelectionWidgetState extends State<ExerciseSelectionWidget> {
  ExerciseCategory? _selectedCategory;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search and Filter Bar
        Container(
          padding: const EdgeInsets.all(16),
          color: AppColors.surface,
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Übungen suchen...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.toLowerCase();
                  });
                },
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildCategoryChip('Alle', null),
                    const SizedBox(width: 8),
                    ...ExerciseCategory.values.map(
                      (category) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildCategoryChip(
                            _getCategoryName(category), category),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Exercise List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _filteredExercises.length,
            itemBuilder: (context, index) {
              final exercise = _filteredExercises[index];
              final isSelected =
                  widget.selectedExercises.any((e) => e.id == exercise.id);

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildExerciseCard(exercise, isSelected),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Exercise> get _filteredExercises {
    var filtered = widget.exercises;

    // Filter by category
    if (_selectedCategory != null) {
      filtered =
          filtered.where((e) => e.category == _selectedCategory).toList();
    }

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where((e) =>
              e.name.toLowerCase().contains(_searchQuery) ||
              e.description.toLowerCase().contains(_searchQuery))
          .toList();
    }

    return filtered;
  }

  Widget _buildCategoryChip(String label, ExerciseCategory? category) {
    final isSelected = _selectedCategory == category;

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedCategory = selected ? category : null;
        });
      },
      selectedColor: AppColors.primary.withValues(alpha: 0.2),
      checkmarkColor: AppColors.primary,
    );
  }

  Widget _buildExerciseCard(Exercise exercise, bool isSelected) {
    return AppCard(
      backgroundColor:
          isSelected ? AppColors.primary.withValues(alpha: 0.1) : null,
      onTap: () => widget.onExerciseToggle(exercise),
      child: Row(
        children: [
          // Exercise Animation
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedLottie(
                asset: exercise.lottieAsset,
                fit: BoxFit.cover,
                width: 80,
                height: 80,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Exercise Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 4),
                Text(
                  exercise.description,
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                // Muscle Tags
                MuscleTagsDisplay(
                  exerciseId: exercise.id,
                  maxTags: 2,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildInfoChip(
                      Icons.timer,
                      '${exercise.durationSeconds}s',
                    ),
                    const SizedBox(width: 8),
                    _buildInfoChip(
                      Icons.local_fire_department,
                      '${exercise.caloriesPerMinute} kcal/min',
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Selection Indicator
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? AppColors.primary : Colors.transparent,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                width: 2,
              ),
            ),
            child: isSelected
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 16,
                  )
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.caption,
          ),
        ],
      ),
    );
  }

  String _getCategoryName(ExerciseCategory category) {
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
