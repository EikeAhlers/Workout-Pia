import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

import '../../../../domain/entities/muscle_group.dart';

class MuscleGroupFilter extends StatelessWidget {
  final String? selectedMuscleGroup;
  final Map<String, MuscleGroup> muscleGroups;
  final ValueChanged<String?> onMuscleGroupChanged;

  const MuscleGroupFilter({
    Key? key,
    required this.selectedMuscleGroup,
    required this.muscleGroups,
    required this.onMuscleGroupChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get main muscle groups (those without parents)
    final mainMuscleGroups = muscleGroups.values
        .where((group) => group.parentId == null)
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return DropdownButtonFormField<String?>(
      value: selectedMuscleGroup,
      decoration: InputDecoration(
        labelText: 'Muskelgruppe',
        prefixIcon: const Icon(Icons.accessibility),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: AppColors.background,
      ),
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Alle Muskeln'),
        ),
        ...mainMuscleGroups.map((group) {
          return DropdownMenuItem<String?>(
            value: group.id,
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _getMuscleGroupColor(group.id),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    group.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ],
      onChanged: onMuscleGroupChanged,
    );
  }

  Color _getMuscleGroupColor(String muscleGroupId) {
    // Assign colors based on muscle group type
    switch (muscleGroupId) {
      case 'upper_body':
        return Colors.blue;
      case 'lower_body':
        return Colors.green;
      case 'core':
        return Colors.orange;
      case 'chest':
        return Colors.red;
      case 'back':
        return Colors.purple;
      case 'shoulders':
        return Colors.cyan;
      case 'arms':
        return Colors.pink;
      case 'legs':
        return Colors.teal;
      case 'glutes':
        return Colors.amber;
      default:
        return AppColors.primary;
    }
  }
}
