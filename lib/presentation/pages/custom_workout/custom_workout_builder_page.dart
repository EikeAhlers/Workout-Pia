import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';
import '../../../core/services/muscle_tracking_service.dart';

import '../../../domain/entities/exercise.dart';
import '../../../domain/entities/workout.dart';
import '../../../domain/entities/workout_category.dart';
import '../../../domain/repositories/workout_repository.dart';
import '../../../data/data/default_workouts.dart';

import '../../widgets/app_card.dart';
import 'widgets/exercise_library.dart';
import 'widgets/workout_builder_list.dart';
import 'widgets/exercise_preview_dialog.dart';

class CustomWorkoutBuilderPage extends StatefulWidget {
  final Workout? editingWorkout;

  const CustomWorkoutBuilderPage({
    Key? key,
    this.editingWorkout,
  }) : super(key: key);

  @override
  State<CustomWorkoutBuilderPage> createState() =>
      _CustomWorkoutBuilderPageState();
}

class _CustomWorkoutBuilderPageState extends State<CustomWorkoutBuilderPage> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _workoutNameController = TextEditingController();

  List<Exercise> _availableExercises = [];
  List<Exercise> _selectedExercises = [];
  String _searchQuery = '';
  bool _isLoading = true;
  bool _isSaving = false;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _muscleTrackingService = sl<MuscleTrackingService>();
    _loadExercises();
    _initializeEditingWorkout();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _workoutNameController.dispose();
    super.dispose();
  }

  void _loadExercises() {
    setState(() {
      _availableExercises = DefaultWorkouts.getDefaultExercises();
      _isLoading = false;
    });
  }

  void _initializeEditingWorkout() {
    if (widget.editingWorkout != null) {
      _workoutNameController.text = widget.editingWorkout!.name;
      _selectedExercises = List.from(widget.editingWorkout!.exercises);
    } else {
      _workoutNameController.text = 'Mein Workout';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          widget.editingWorkout != null
              ? 'Workout bearbeiten'
              : 'Workout erstellen',
          style: AppTextStyles.headline2,
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        actions: [
          if (_selectedExercises.isNotEmpty)
            TextButton(
              onPressed: _isSaving ? null : _saveWorkout,
              child: _isSaving
                  ? SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    )
                  : Text(
                      'Speichern',
                      style: AppTextStyles.button.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  // Workout Name and Info Section
                  Container(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Workout Name Input
                        TextField(
                          controller: _workoutNameController,
                          decoration: InputDecoration(
                            labelText: 'Workout Name',
                            hintText: 'z.B. Mein Morgen-Workout',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            prefixIcon: Icon(Icons.fitness_center),
                          ),
                          style: AppTextStyles.body1,
                        ),

                        const SizedBox(height: 16),

                        // Workout Info Row
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoCard(
                                'Übungen',
                                '${_selectedExercises.length}',
                                Icons.list,
                                AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInfoCard(
                                'Dauer',
                                '${_calculateTotalDuration()} Min',
                                Icons.timer,
                                AppColors.accent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        // Top 3 Muscle Groups
                        if (_selectedExercises.isNotEmpty) ...[
                          _buildTopMuscleGroupsCard(),
                          const SizedBox(height: 16),
                        ],
                      ],
                    ),
                  ),

                  // Search Bar
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Übungen suchen...',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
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

                  const SizedBox(height: 16),

                  // Exercise Library - Wide List Format
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: ExerciseLibrary(
                        exercises: _availableExercises,
                        searchQuery: _searchQuery,
                        onExerciseSelected: _addExercise,
                        onExercisePreview: _previewExercise,
                        isWideFormat:
                            true, // New parameter for wide list format
                      ),
                    ),
                  ),

                  // Selected Exercises Bottom Sheet (if any selected)
                  if (_selectedExercises.isNotEmpty)
                    Container(
                      height: 140, // Increased height to prevent overflow
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        border: Border(
                          top: BorderSide(
                            color: AppColors.surfaceVariant,
                            width: 1,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Ausgewählte Übungen (${_selectedExercises.length})',
                                  style: AppTextStyles.body1.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const Spacer(),
                                if (_selectedExercises.isNotEmpty)
                                  TextButton(
                                    onPressed: () {
                                      _confirmRemoveAllExercises();
                                    },
                                    child: Text(
                                      'Alle entfernen',
                                      style: AppTextStyles.button.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                                TextButton(
                                  onPressed: () {
                                    _showSelectedExercisesDialog();
                                  },
                                  child: Text(
                                    'Bearbeiten',
                                    style: AppTextStyles.button.copyWith(
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              itemCount: _selectedExercises.length,
                              itemBuilder: (context, index) {
                                final exercise = _selectedExercises[index];
                                return Container(
                                  width: 80,
                                  margin: const EdgeInsets.only(right: 12),
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 60,
                                        height: 60,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.1),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: AppColors.primary,
                                            width: 2,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.fitness_center,
                                          color: AppColors.primary,
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        exercise.name,
                                        style: AppTextStyles.caption,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoCard(
      String label, String value, IconData icon, Color color) {
    return AppCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: AppTextStyles.headline3.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a card showing the top 3 muscle groups trained in the workout
  Widget _buildTopMuscleGroupsCard() {
    final muscleGroups = _getTopMuscleGroups();

    if (muscleGroups.isEmpty) {
      return const SizedBox.shrink();
    }

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top 3 Muskelgruppen',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...muscleGroups.entries.map((entry) {
            final muscleGroup =
                _muscleTrackingService.getMuscleGroup(entry.key);
            final percentage = entry.value;

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  // Muscle group name
                  Expanded(
                    child: Text(
                      muscleGroup?.name ?? entry.key,
                      style: AppTextStyles.body2,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Progress bar
                  Container(
                    width: 80,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: percentage,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Percentage
                  Text(
                    '${(percentage * 100).round()}%',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Gets the top 3 muscle groups trained in the selected exercises
  Map<String, double> _getTopMuscleGroups() {
    final muscleLoadMap = <String, double>{};

    // Calculate total load for each muscle group
    for (final exercise in _selectedExercises) {
      final mapping = _muscleTrackingService.getExerciseMapping(exercise.id);
      if (mapping != null) {
        for (final entry in mapping.muscleWeights.entries) {
          final muscleId = entry.key;
          final weight = entry.value;

          if (muscleLoadMap.containsKey(muscleId)) {
            muscleLoadMap[muscleId] = muscleLoadMap[muscleId]! + weight;
          } else {
            muscleLoadMap[muscleId] = weight;
          }
        }
      }
    }

    // Convert to percentages
    final totalLoad = muscleLoadMap.values.fold(0.0, (a, b) => a + b);
    if (totalLoad == 0) return {};

    final musclePercentageMap = <String, double>{};
    muscleLoadMap.forEach((key, value) {
      musclePercentageMap[key] = value / totalLoad;
    });

    // Sort by percentage and take top 3
    final sortedEntries = musclePercentageMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Map.fromEntries(sortedEntries.take(3));
  }

  Widget _buildEmptyWorkoutState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_circle_outline,
            size: 64,
            color: AppColors.textTertiary,
          ),
          const SizedBox(height: 16),
          Text(
            'Workout ist leer',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Füge Übungen aus der Bibliothek hinzu',
            style: AppTextStyles.body2.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _addExercise(Exercise exercise) {
    setState(() {
      _selectedExercises.add(exercise);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${exercise.name} hinzugefügt'),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.success,
      ),
    );
  }

  void _removeExercise(int index) {
    final exercise = _selectedExercises[index];
    setState(() {
      _selectedExercises.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${exercise.name} entfernt'),
        duration: const Duration(seconds: 1),
        backgroundColor: AppColors.warning,
        action: SnackBarAction(
          label: 'Rückgängig',
          onPressed: () {
            setState(() {
              _selectedExercises.insert(index, exercise);
            });
          },
        ),
      ),
    );
  }

  void _reorderExercises(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final exercise = _selectedExercises.removeAt(oldIndex);
      _selectedExercises.insert(newIndex, exercise);
    });
  }

  void _updateExerciseDuration(int index, int newDuration) {
    setState(() {
      final exercise = _selectedExercises[index];
      _selectedExercises[index] =
          exercise.copyWith(durationSeconds: newDuration);
    });
  }

  void _previewExercise(Exercise exercise) {
    showDialog(
      context: context,
      builder: (context) => ExercisePreviewDialog(exercise: exercise),
    );
  }

  int _calculateTotalDuration() {
    if (_selectedExercises.isEmpty) return 0;

    final exerciseTime = _selectedExercises
        .map((e) => e.durationSeconds)
        .reduce((a, b) => a + b);

    // Add rest time between exercises (10 seconds each)
    final restTime = (_selectedExercises.length - 1) * 10;

    return ((exerciseTime + restTime) / 60).ceil();
  }

  void _showSelectedExercisesDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Ausgewählte Übungen',
          style: AppTextStyles.headline3,
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: _selectedExercises.isEmpty
              ? _buildEmptyWorkoutState()
              : WorkoutBuilderList(
                  exercises: _selectedExercises,
                  onReorder: _reorderExercises,
                  onRemove: _removeExercise,
                  onDurationChange: _updateExerciseDuration,
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Fertig',
              style: AppTextStyles.button.copyWith(
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveWorkout() async {
    if (_selectedExercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Füge mindestens eine Übung hinzu'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_workoutNameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gib einen Workout-Namen ein'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      // Create the workout
      final workout = Workout(
        id: widget.editingWorkout?.id ??
            'custom_${DateTime.now().millisecondsSinceEpoch}',
        name: _workoutNameController.text.trim(),
        category:
            WorkoutCategory.fullBody, // Default category for custom workouts
        exercises: _selectedExercises,
        totalDurationMinutes: _calculateTotalDuration(),
        description: 'Eigenes Workout mit ${_selectedExercises.length} Übungen',
      );

      // Save workout to repository
      final workoutRepository = sl<WorkoutRepository>();
      await workoutRepository.saveCustomWorkout(workout);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.editingWorkout != null
              ? 'Workout aktualisiert!'
              : 'Workout erstellt!'),
          backgroundColor: AppColors.success,
        ),
      );

      // Navigate back
      Navigator.of(context).pop(workout);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Fehler beim Speichern: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  void _confirmRemoveAllExercises() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Alle Übungen entfernen?',
          style: AppTextStyles.headline3,
        ),
        content: Text(
          'Möchtest du wirklich alle ${_selectedExercises.length} Übungen aus diesem Workout entfernen?',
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
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _removeAllExercises();
            },
            child: Text(
              'Entfernen',
              style: AppTextStyles.button.copyWith(
                color: AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _removeAllExercises() {
    final removedCount = _selectedExercises.length;
    setState(() {
      _selectedExercises.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alle $removedCount Übungen entfernt'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.warning,
      ),
    );
  }
}
