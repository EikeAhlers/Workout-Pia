import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/exercise.dart';
import '../../../data/data/default_workouts.dart';
import '../../widgets/app_button.dart';
import 'widgets/exercise_library.dart';
import 'widgets/exercise_detail_view.dart';
import 'widgets/exercise_preview_dialog.dart';

class ExerciseLibraryPage extends StatefulWidget {
  const ExerciseLibraryPage({Key? key}) : super(key: key);

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage> {
  final TextEditingController _searchController = TextEditingController();
  List<Exercise> _exercises = [];
  String _searchQuery = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadExercises();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _loadExercises() {
    setState(() {
      _exercises = DefaultWorkouts.getDefaultExercises();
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
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showLibraryInfo,
            tooltip: 'Bibliothek Info',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Search and Stats Section
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Übungen durchsuchen...',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear),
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

                      const SizedBox(height: 16),

                      // Library Stats
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              'Gesamt',
                              '${_exercises.length}',
                              Icons.fitness_center,
                              AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Kategorien',
                              '5',
                              Icons.category,
                              AppColors.accent,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildStatCard(
                              'Gefunden',
                              '${_getFilteredExercises().length}',
                              Icons.search,
                              AppColors.success,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Exercise Library
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ExerciseLibrary(
                      exercises: _exercises,
                      searchQuery: _searchQuery,
                      onExerciseSelected: _showExerciseDetail,
                      onExercisePreview: _previewExercise,
                    ),
                  ),
                ),

                // Bottom Actions
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton(
                          text: 'Workout erstellen',
                          onPressed: () {
                            Navigator.of(context)
                                .pushNamed('/custom-workout-builder');
                          },
                          icon: const Icon(Icons.add, size: 18),
                          type: AppButtonType.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.headline3.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  List<Exercise> _getFilteredExercises() {
    if (_searchQuery.isEmpty) return _exercises;

    return _exercises.where((exercise) {
      final query = _searchQuery.toLowerCase();
      return exercise.name.toLowerCase().contains(query) ||
          exercise.description.toLowerCase().contains(query);
    }).toList();
  }

  void _showExerciseDetail(Exercise exercise) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExerciseDetailView(exercise: exercise),
      ),
    );
  }

  void _previewExercise(Exercise exercise) {
    showDialog(
      context: context,
      builder: (context) => ExercisePreviewDialog(exercise: exercise),
    );
  }

  void _showLibraryInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Übungs-Bibliothek',
          style: AppTextStyles.headline3,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Entdecke alle verfügbaren Übungen in FreeFitness:',
              style: AppTextStyles.body1,
            ),
            const SizedBox(height: 12),
            _buildInfoItem('🏋️', 'Ganzkörper-Übungen für komplettes Training'),
            _buildInfoItem('💪', 'Arm-Übungen für Oberkörper-Kraft'),
            _buildInfoItem('🦵', 'Bein-Übungen für Unterkörper-Power'),
            _buildInfoItem('🔥', 'Bauch-Übungen für Core-Stabilität'),
            _buildInfoItem('❤️', 'Cardio-Übungen für Ausdauer'),
            const SizedBox(height: 12),
            Text(
              'Tippe auf eine Übung für Details oder verwende die Vorschau-Funktion.',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        actions: [
          AppButton(
            text: 'Verstanden',
            onPressed: () => Navigator.of(context).pop(),
            type: AppButtonType.primary,
            height: 36,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String emoji, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.body2,
            ),
          ),
        ],
      ),
    );
  }
}
