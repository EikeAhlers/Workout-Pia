import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_muscle_mapping.dart';
import '../../../../core/services/muscle_tracking_service.dart';
import '../../../widgets/cached_lottie.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/muscle_visualization.dart';
import '../../../widgets/enhanced_muscle_display.dart';

class ExerciseDetailView extends StatefulWidget {
  final Exercise exercise;

  const ExerciseDetailView({
    Key? key,
    required this.exercise,
  }) : super(key: key);

  @override
  State<ExerciseDetailView> createState() => _ExerciseDetailViewState();
}

class _ExerciseDetailViewState extends State<ExerciseDetailView> {
  bool _isPlaying = true;
  late MuscleTrackingService _muscleTrackingService;

  @override
  void initState() {
    super.initState();
    _muscleTrackingService = GetIt.instance<MuscleTrackingService>();
  }

  @override
  Widget build(BuildContext context) {
    // Get muscle mapping for this exercise
    final exerciseMapping =
        _muscleTrackingService.getExerciseMapping(widget.exercise.id);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300, // Height of the animation
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                widget.exercise.name,
                style:
                    AppTextStyles.headline2.copyWith(color: AppColors.surface),
              ),
              centerTitle: true,
              background: Container(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius:
                      BorderRadius.circular(0), // No border radius for app bar
                  child: CachedLottie(
                    asset: widget.exercise.lottieAsset,
                    fit: BoxFit.contain,
                    repeat: true,
                    isPaused: !_isPlaying,
                  ),
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(_isPlaying ? Icons.pause : Icons.play_arrow),
                onPressed: () {
                  setState(() {
                    _isPlaying = !_isPlaying;
                  });
                },
                tooltip: _isPlaying ? 'Pausieren' : 'Abspielen',
              ),
            ],
          ),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      // Basic Info Card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Übungs-Details',
                              style: AppTextStyles.headline3,
                            ),
                            const SizedBox(height: 12),

                            Text(
                              widget.exercise.description,
                              style: AppTextStyles.body1,
                              maxLines: 5,
                              overflow: TextOverflow.ellipsis,
                            ),

                            const SizedBox(height: 16),

                            // Stats Row
                            Row(
                              children: [
                                Expanded(
                                  child: _buildStatItem(
                                    Icons.timer,
                                    'Dauer',
                                    '${widget.exercise.durationSeconds}s',
                                    AppColors.primary,
                                  ),
                                ),
                                Expanded(
                                  child: _buildStatItem(
                                    Icons.local_fire_department,
                                    'Kalorien',
                                    '${widget.exercise.caloriesPerMinute}/min',
                                    AppColors.accent,
                                  ),
                                ),
                                Expanded(
                                  child: _buildStatItem(
                                    Icons.category,
                                    'Kategorie',
                                    _getCategoryName(widget.exercise.category),
                                    AppColors.success,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Muscle Visualization Card (New)
                      if (exerciseMapping != null) ...[
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.fitness_center,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Muskelvisualisierung',
                                    style: AppTextStyles.headline3,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              // Add the muscle visualization component
                              Center(
                                child: MuscleVisualization(
                                  exerciseId: widget.exercise.id,
                                  height: 250,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Enhanced Muscle Display Card
                        EnhancedMuscleDisplay(
                          exerciseId: widget.exercise.id,
                          showIntensity: true,
                        ),

                        const SizedBox(height: 16),

                        // Muscle Impact Card
                        AppCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.fitness_center,
                                    color: AppColors.primary,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Muskelbeanspruchung (1-10)',
                                    style: AppTextStyles.headline3,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              _buildMuscleImpactSection(exerciseMapping),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // Instructions Card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.list_alt,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Schritt-für-Schritt Anleitung',
                                  style: AppTextStyles.headline3,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            ...widget.exercise.instructions
                                .asMap()
                                .entries
                                .map((entry) {
                              final index = entry.key;
                              final instruction = entry.value;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Step Number
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          '${index + 1}',
                                          style: AppTextStyles.caption.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),

                                    // Instruction Text
                                    Expanded(
                                      child: Text(
                                        instruction,
                                        style: AppTextStyles.body1,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Tips Card
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.lightbulb_outline,
                                  color: AppColors.accent,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Tipps & Hinweise',
                                  style: AppTextStyles.headline3,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildTipItem(
                                '💪', 'Führe die Bewegung kontrolliert aus'),
                            _buildTipItem('🫁', 'Vergiss nicht zu atmen'),
                            _buildTipItem('⚡', 'Qualität vor Geschwindigkeit'),
                            _buildTipItem('🎯',
                                'Konzentriere dich auf die Zielmuskulatur'),
                            if (widget.exercise.caloriesPerMinute > 8)
                              _buildTipItem('🔥',
                                  'Hochintensive Übung - perfekt für Cardio'),
                          ],
                        ),
                      ),

                      const SizedBox(
                          height: 100), // Bottom padding for navigation
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Add to workout functionality
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${widget.exercise.name} zu Workout hinzugefügt'),
              backgroundColor: AppColors.success,
              action: SnackBarAction(
                label: 'Workout erstellen',
                onPressed: () {
                  Navigator.of(context).pushNamed('/custom-workout-builder');
                },
              ),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          'Zu Workout hinzufügen',
          style: AppTextStyles.button.copyWith(color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildStatItem(
      IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(
          icon,
          color: color,
          size: 24,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.body1.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 1, // Added
          overflow: TextOverflow.ellipsis, // Added
        ),
        Text(
          label,
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
          maxLines: 1, // Added
          overflow: TextOverflow.ellipsis, // Added
        ),
      ],
    );
  }

  Widget _buildTipItem(String emoji, String tip) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: AppTextStyles.body2,
              maxLines: 2, // Added
              overflow: TextOverflow.ellipsis, // Added
            ),
          ),
        ],
      ),
    );
  }

  // New method to build muscle impact section
  Widget _buildMuscleImpactSection(ExerciseMuscleMapping mapping) {
    // Get all muscles sorted by impact (highest first)
    final sortedMuscles = mapping.muscleWeights.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Separate into primary, secondary, and stabilizer muscles
    final primaryMuscles =
        sortedMuscles.where((entry) => entry.value >= 0.7).toList();
    final secondaryMuscles = sortedMuscles
        .where((entry) => entry.value >= 0.4 && entry.value < 0.7)
        .toList();
    final stabilizerMuscles =
        sortedMuscles.where((entry) => entry.value < 0.4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Primary Muscles (7-10 points)
        if (primaryMuscles.isNotEmpty) ...[
          Text(
            'Primäre Muskeln',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          _buildMuscleList(primaryMuscles),
          const SizedBox(height: 12),
        ],

        // Secondary Muscles (4-6 points)
        if (secondaryMuscles.isNotEmpty) ...[
          Text(
            'Sekundäre Muskeln',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 8),
          _buildMuscleList(secondaryMuscles),
          const SizedBox(height: 12),
        ],

        // Stabilizer Muscles (1-3 points)
        if (stabilizerMuscles.isNotEmpty) ...[
          Text(
            'Stabilisatoren',
            style: AppTextStyles.body1.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: 8),
          _buildMuscleList(stabilizerMuscles),
        ],
      ],
    );
  }

  // Helper method to build a list of muscles with their impact values
  Widget _buildMuscleList(List<MapEntry<String, double>> muscles) {
    final muscleTrackingService = GetIt.instance<MuscleTrackingService>();
    final muscleGroups = muscleTrackingService.getAllMuscleGroups();

    return Column(
      children: muscles.map((entry) {
        final muscleId = entry.key;
        final impactValue = entry.value;
        final muscleGroup = muscleGroups[muscleId];
        final muscleName = muscleGroup?.name ?? muscleId;

        // Convert 0.0-1.0 scale to 1-10 point system
        final impactPoints = (impactValue * 10).round().clamp(1, 10);

        // Determine color based on impact level
        Color impactColor;
        if (impactPoints >= 7) {
          impactColor = AppColors.primary; // High impact
        } else if (impactPoints >= 4) {
          impactColor = AppColors.accent; // Medium impact
        } else {
          impactColor = AppColors.success; // Low impact
        }

        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              // Muscle name
              Expanded(
                flex: 3,
                child: Text(
                  muscleName,
                  style: AppTextStyles.body2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              // Impact visualization
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    // Numeric value
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: impactColor,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '$impactPoints',
                          style: AppTextStyles.caption.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Visual bar representation
                    Expanded(
                      child: LinearProgressIndicator(
                        value: impactValue,
                        backgroundColor: AppColors.surface,
                        color: impactColor,
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _getCategoryName(category) {
    switch (category.toString()) {
      case 'ExerciseCategory.fullBody':
        return 'Ganzkörper';
      case 'ExerciseCategory.abs':
        return 'Bauch';
      case 'ExerciseCategory.legs':
        return 'Beine';
      case 'ExerciseCategory.arms':
        return 'Arme';
      case 'ExerciseCategory.cardio':
        return 'Cardio';
      default:
        return 'Unbekannt';
    }
  }
}
