import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../../domain/entities/workout_category.dart';

class WorkoutFilterWidget extends StatelessWidget {
  final WorkoutCategory? selectedCategory;
  final ValueChanged<WorkoutCategory?> onCategoryChanged;

  const WorkoutFilterWidget({
    Key? key,
    required this.selectedCategory,
    required this.onCategoryChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<WorkoutCategory?>(
      value: selectedCategory,
      decoration: InputDecoration(
        labelText: 'Kategorie',
        prefixIcon: const Icon(Icons.category),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      items: [
        const DropdownMenuItem<WorkoutCategory?>(
          value: null,
          child: Text('Alle Kategorien'),
        ),
        ...WorkoutCategory.values.map((category) {
          return DropdownMenuItem<WorkoutCategory?>(
            value: category,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(_getCategoryName(category)),
              ],
            ),
          );
        }).toList(),
      ],
      onChanged: onCategoryChanged,
    );
  }

  String _getCategoryName(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return 'Ganzkörper';
      case WorkoutCategory.abs:
        return 'Bauch';
      case WorkoutCategory.legs:
        return 'Beine';
      case WorkoutCategory.random:
        return 'Zufällig';
    }
  }

  Color _getCategoryColor(WorkoutCategory category) {
    switch (category) {
      case WorkoutCategory.fullBody:
        return AppColors.primary;
      case WorkoutCategory.abs:
        return Colors.orange;
      case WorkoutCategory.legs:
        return Colors.green;
      case WorkoutCategory.random:
        return Colors.purple;
    }
  }
}
