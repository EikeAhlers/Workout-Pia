import 'package:flutter/material.dart';
import 'dart:ui' as ui;

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';
import '../../../../domain/entities/gender.dart';
import '../../../../domain/entities/exercise.dart';
import '../../../../domain/entities/exercise_category.dart';
import '../../../../core/services/smart_workout_service.dart';
import '../../../../core/data/exercise_muscle_database.dart';
import '../../../../domain/entities/workout.dart';
import 'body_components/view_toggle_widget.dart';
import 'body_components/stats_overlay_widget.dart';

class BodyAvatar extends StatefulWidget {
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;
  final Function(String muscleGroupId) onMuscleGroupTap;
  final Function(Workout workout)? onWorkoutGenerated;
  final Gender gender;

  const BodyAvatar({
    Key? key,
    required this.muscleStates,
    required this.muscleGroups,
    required this.onMuscleGroupTap,
    this.onWorkoutGenerated,
    required this.gender,
  }) : super(key: key);

  @override
  State<BodyAvatar> createState() => _BodyAvatarState();
}

class _BodyAvatarState extends State<BodyAvatar> with TickerProviderStateMixin {
  bool showBack = false;
  late AnimationController _pulseController;
  late AnimationController _hoverController;
  late AnimationController _colorTransitionController;
  String? _hoveredMuscle;
  String? _tappedMuscle;

  // Add more efficient animation controllers for muscle interactions
  final Map<String, AnimationController> _muscleAnimationControllers = {};
  final Map<String, Animation<double>> _musclePulseAnimations = {};

  @override
  void initState() {
    super.initState();

    // Pulse animation for fresh muscles
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);

    // Hover animation
    _hoverController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    // Color transition animation
    _colorTransitionController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _hoverController.dispose();
    _colorTransitionController.dispose();

    // Dispose muscle-specific animation controllers
    for (var controller in _muscleAnimationControllers.values) {
      controller.dispose();
    }
    _muscleAnimationControllers.clear();
    _musclePulseAnimations.clear();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      label: 'Körperavatar',
      hint:
          'Interaktiver Körperavatar zur Visualisierung der Muskelbereitschaft',
      child: Column(
        children: [
          // View toggle with enhanced styling
          ViewToggleWidget(
            showBack: showBack,
            onFrontViewTap: () => setState(() => showBack = false),
            onBackViewTap: () => setState(() => showBack = true),
          ),

          const SizedBox(height: 32),

          // Enhanced body visualization with proper shadows and depth
          SizedBox(
            height: 550,
            width: 320,
            child: Container(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.8,
                  colors: [
                    isDarkMode
                        ? AppColors.darkSurfaceVariant.withValues(alpha: 0.05)
                        : Colors.white.withValues(alpha: 0.05),
                    isDarkMode ? AppColors.darkBackground : Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Enhanced body outline with depth
                  CustomPaint(
                    size: const Size(320, 550),
                    painter: EnhancedBodyPainter(
                      showBack: showBack,
                      gender: widget.gender,
                    ),
                  ),
                  // Muscle groups visualization
                  _buildMuscleGroups(isDarkMode: isDarkMode),
                  // Enhanced statistics overlay
                  _buildEnhancedStatsOverlay(),
                  // Interaction hints
                  _buildInteractionHints(),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// Builds the muscle groups visualization with interaction
  Widget _buildMuscleGroups({required bool isDarkMode}) {
    final muscleGroups = widget.muscleGroups.entries.toList();

    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Pre-calculate common values
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;
          final size = Size(width, height);

          return Stack(
            children: muscleGroups.map((entry) {
              final muscleId = entry.key;
              final muscleGroup = entry.value;
              final muscleState = widget.muscleStates[muscleId];
              final readiness = muscleState?.readiness ?? 85;

              // Determine if this muscle should be shown based on view
              final isBackMuscle = _isBackMuscle(muscleId);
              if (showBack != isBackMuscle) return const SizedBox.shrink();

              // Get gradient based on readiness
              final gradient = _getReadinessGradient(readiness);

              // Get the appropriate path for this muscle
              final path = _getMusclePath(muscleId);

              // Use RepaintBoundary for better performance
              return RepaintBoundary(
                child: Positioned.fill(
                  child: Semantics(
                    label: '${muscleGroup.name}, Bereitschaft: ${readiness}%',
                    hint: 'Tippen Sie, um Details zu sehen',
                    button: true,
                    enabled: true,
                    child: GestureDetector(
                      onTap: () =>
                          _onMuscleTap(muscleId, muscleGroup.name, readiness),
                      child: MouseRegion(
                        onEnter: (_) => _onMuscleHover(muscleId),
                        onExit: (_) => _onMuscleHoverEnd(muscleId),
                        child: CustomPaint(
                          size: size, // Reuse pre-calculated size
                          painter: MusclePainter(
                            path: path,
                            gradient: gradient,
                            shadowColor: gradient.colors.first.withValues(
                              alpha: _hoveredMuscle == muscleId
                                  ? 0.6
                                  : _tappedMuscle == muscleId
                                      ? 0.8
                                      : 0.3,
                            ),
                            glowIntensity: _hoveredMuscle == muscleId
                                ? 15
                                : _tappedMuscle == muscleId
                                    ? 20
                                    : 8,
                            strokeWidth: 1.5,
                            isHovered: _hoveredMuscle == muscleId,
                            hoverIntensity: _hoverController.value,
                            isDarkMode: isDarkMode,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  /// Gets the path for a specific muscle group
  Path _getMusclePath(String muscleId) {
    switch (muscleId) {
      // Back muscles
      case 'traps':
        return _createTrapsPath();
      case 'rear_delt':
        return _createRearDeltPath();
      case 'lats':
        return _createLatsPath();
      case 'rhomboids':
        return _createRhomboidsPath();
      case 'lower_traps':
        return _createLowerTrapsPath();
      case 'erectors':
        return _createErectorsPath();
      case 'glutes':
        return _createGlutesPath();
      case 'hamstrings':
        return _createHamstringsPath();
      case 'calves_rear':
        return _createCalvesPath();

      // Front muscles
      case 'front_delt':
        return _createFrontDeltPath();
      case 'side_delt':
        return _createSideDeltPath();
      case 'upper_chest':
        return _createUpperChestPath();
      case 'lower_chest':
        return _createLowerChestPath();
      case 'biceps':
        return _createBicepsPath();
      case 'triceps':
        return _createTricepsPath();
      case 'forearms':
        return _createForearmsPath();
      case 'upper_abs':
        return _createUpperAbsPath();
      case 'lower_abs':
        return _createLowerAbsPath();
      case 'obliques':
        return _createObliquesPath();
      case 'hip_flexors':
        return _createHipFlexorsPath();
      case 'adductors':
        return _createAdductorsPath();
      case 'quads':
        return _createQuadsPath();
      case 'calves':
        return _createCalvesPath();

      default:
        // Return a default circular path if muscle not found
        final path = Path();
        path.addOval(Rect.fromCircle(center: const Offset(25, 25), radius: 20));
        return path;
    }
  }

  /// Determines if a muscle group is a back muscle
  bool _isBackMuscle(String muscleId) {
    final backMuscles = {
      'traps',
      'rear_delt',
      'lats',
      'rhomboids',
      'lower_traps',
      'erectors',
      'glutes',
      'hamstrings',
      'calves_rear'
    };
    return backMuscles.contains(muscleId);
  }

  /// Handles muscle tap interaction
  void _onMuscleTap(String muscleId, String muscleName, int readiness) {
    setState(() {
      _tappedMuscle = muscleId;
    });

    // Create specific animation controller for this muscle if it doesn't exist
    if (!_muscleAnimationControllers.containsKey(muscleId)) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 300),
        vsync: this,
      );
      final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOut),
      );
      _muscleAnimationControllers[muscleId] = controller;
      _musclePulseAnimations[muscleId] = animation;
    }

    // Run tap animation
    _muscleAnimationControllers[muscleId]?.forward().then((_) {
      _muscleAnimationControllers[muscleId]?.reverse();
    });

    // Show muscle detail and smart workout options
    _showMuscleInteractionDialog(muscleId, muscleName, readiness);

    // Original muscle tap callback
    widget.onMuscleGroupTap(muscleId);

    // Reset tap state after animation
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _tappedMuscle = null);
    });
  }

  /// Handles muscle hover interaction
  void _onMuscleHover(String muscleId) {
    setState(() {
      _hoveredMuscle = muscleId;
    });
    _hoverController.forward();
  }

  /// Handles muscle hover end interaction
  void _onMuscleHoverEnd(String muscleId) {
    setState(() {
      _hoveredMuscle = null;
    });
    _hoverController.reverse();
  }

  Widget _buildEnhancedStatsOverlay() {
    final freshCount = widget.muscleStates.values
        .where((state) => state.readiness >= 75)
        .length;
    final readyCount = widget.muscleStates.values
        .where((state) => state.readiness >= 45 && state.readiness < 75)
        .length;
    final fatiguedCount = widget.muscleStates.values
        .where((state) => state.readiness < 45)
        .length;

    final totalReadiness = widget.muscleStates.values
        .fold(0, (sum, state) => sum + state.readiness);
    final averageReadiness = widget.muscleStates.isNotEmpty
        ? totalReadiness / widget.muscleStates.length
        : 85.0;

    return Positioned(
      top: 20,
      left: 20,
      right: 20,
      child: StatsOverlayWidget(
        freshMuscles: freshCount,
        readyMuscles: readyCount,
        fatiguedMuscles: fatiguedCount,
        overallReadiness: averageReadiness,
      ),
    );
  }

  Widget _buildInteractionHints() {
    return Positioned(
      bottom: 20,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.touch_app,
              size: 16,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 8),
            Text(
              'Tippe auf Muskeln für Details',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gets gradient based on muscle readiness level
  LinearGradient _getReadinessGradient(int readiness) {
    if (readiness >= 90) {
      // Fresh muscles - vibrant green gradient
      return const LinearGradient(
        colors: [Color(0xFF4CAF50), Color(0xFF81C784), Color(0xFF388E3C)],
        stops: [0.0, 0.5, 1.0],
      );
    } else if (readiness >= 75) {
      // Ready muscles - balanced blue-green gradient
      return const LinearGradient(
        colors: [Color(0xFF2196F3), Color(0xFF64B5F6), Color(0xFF1976D2)],
        stops: [0.0, 0.5, 1.0],
      );
    } else if (readiness >= 45) {
      // Moderate readiness - orange gradient
      return const LinearGradient(
        colors: [Color(0xFFFF9800), Color(0xFFFFB74D), Color(0xFFF57C00)],
        stops: [0.0, 0.5, 1.0],
      );
    } else if (readiness >= 30) {
      // Fatigued muscles - red-orange gradient
      return const LinearGradient(
        colors: [Color(0xFFFF5722), Color(0xFFFF7043), Color(0xFFFF6F00)],
        stops: [0.0, 0.5, 1.0],
      );
    } else {
      // Immediate post-workout - Deep red gradient
      return const LinearGradient(
        colors: [Color(0xFFF44336), Color(0xFFE57373), Color(0xFFD32F2F)],
        stops: [0.0, 0.5, 1.0],
      );
    }
  }

  // Enhanced anatomical muscle shapes - precisely matching reference image
  Path _createTrapsPath() {
    final path = Path();
    // Trapezius - large diamond-shaped muscle covering upper back
    path.moveTo(25, 5);
    path.quadraticBezierTo(12, 3, 3, 12);
    path.quadraticBezierTo(0, 22, 5, 32);
    path.quadraticBezierTo(15, 42, 25, 40);
    path.quadraticBezierTo(35, 42, 45, 32);
    path.quadraticBezierTo(50, 22, 47, 12);
    path.quadraticBezierTo(38, 3, 25, 5);
    path.close();
    return path;
  }

  Path _createRearDeltPath() {
    final path = Path();
    // Rear deltoid - precise shoulder cap shape from reference
    path.moveTo(25, 2);
    path.quadraticBezierTo(38, 0, 45, 8);
    path.quadraticBezierTo(48, 16, 44, 26);
    path.quadraticBezierTo(36, 32, 25, 30);
    path.quadraticBezierTo(14, 32, 6, 26);
    path.quadraticBezierTo(2, 16, 5, 8);
    path.quadraticBezierTo(12, 0, 25, 2);
    path.close();
    return path;
  }

  Path _createLatsPath() {
    final path = Path();
    // Latissimus dorsi - large wing-like muscle, anatomically accurate
    path.moveTo(18, 6);
    path.quadraticBezierTo(32, 2, 45, 12);
    path.quadraticBezierTo(48, 25, 46, 42);
    path.quadraticBezierTo(42, 58, 35, 68);
    path.quadraticBezierTo(25, 72, 15, 68);
    path.quadraticBezierTo(8, 58, 4, 42);
    path.quadraticBezierTo(2, 25, 5, 12);
    path.quadraticBezierTo(10, 4, 18, 6);
    path.close();
    return path;
  }

  Path _createRhomboidsPath() {
    final path = Path();
    path.moveTo(25, 15);
    path.quadraticBezierTo(32, 12, 35, 20);
    path.quadraticBezierTo(32, 28, 25, 25);
    path.quadraticBezierTo(18, 28, 15, 20);
    path.quadraticBezierTo(18, 12, 25, 15);
    path.close();
    return path;
  }

  Path _createLowerTrapsPath() {
    final path = Path();
    path.moveTo(25, 12);
    path.quadraticBezierTo(30, 10, 32, 18);
    path.quadraticBezierTo(28, 25, 25, 22);
    path.quadraticBezierTo(22, 25, 18, 18);
    path.quadraticBezierTo(20, 10, 25, 12);
    path.close();
    return path;
  }

  Path _createTricepsPath() {
    final path = Path();
    path.moveTo(25, 8);
    path.quadraticBezierTo(30, 6, 32, 15);
    path.quadraticBezierTo(30, 35, 25, 38);
    path.quadraticBezierTo(20, 35, 18, 15);
    path.quadraticBezierTo(20, 6, 25, 8);
    path.close();
    return path;
  }

  Path _createForearmsPath() {
    final path = Path();
    path.moveTo(25, 5);
    path.quadraticBezierTo(28, 4, 30, 10);
    path.lineTo(30, 40);
    path.quadraticBezierTo(25, 45, 20, 40);
    path.lineTo(20, 10);
    path.quadraticBezierTo(22, 4, 25, 5);
    path.close();
    return path;
  }

  Path _createErectorsPath() {
    final path = Path();
    path.moveTo(25, 8);
    path.quadraticBezierTo(28, 6, 30, 12);
    path.lineTo(30, 50);
    path.quadraticBezierTo(25, 52, 20, 50);
    path.lineTo(20, 12);
    path.quadraticBezierTo(22, 6, 25, 8);
    path.close();
    return path;
  }

  Path _createGlutesPath() {
    final path = Path();
    path.moveTo(25, 15);
    path.quadraticBezierTo(35, 12, 40, 22);
    path.quadraticBezierTo(38, 35, 30, 40);
    path.quadraticBezierTo(25, 42, 20, 40);
    path.quadraticBezierTo(12, 35, 10, 22);
    path.quadraticBezierTo(15, 12, 25, 15);
    path.close();
    return path;
  }

  Path _createHamstringsPath() {
    final path = Path();
    path.moveTo(25, 8);
    path.quadraticBezierTo(30, 6, 32, 15);
    path.lineTo(30, 50);
    path.quadraticBezierTo(25, 55, 20, 50);
    path.lineTo(18, 15);
    path.quadraticBezierTo(20, 6, 25, 8);
    path.close();
    return path;
  }

  Path _createCalvesPath() {
    final path = Path();
    path.moveTo(25, 5);
    path.quadraticBezierTo(30, 4, 32, 12);
    path.quadraticBezierTo(30, 35, 25, 40);
    path.quadraticBezierTo(20, 35, 18, 12);
    path.quadraticBezierTo(20, 4, 25, 5);
    path.close();
    return path;
  }

  // Front view muscle paths
  Path _createFrontDeltPath() {
    final path = Path();
    path.moveTo(25, 5);
    path.quadraticBezierTo(32, 3, 35, 12);
    path.quadraticBezierTo(32, 22, 25, 20);
    path.quadraticBezierTo(18, 22, 15, 12);
    path.quadraticBezierTo(18, 3, 25, 5);
    path.close();
    return path;
  }

  Path _createSideDeltPath() {
    final path = Path();
    path.moveTo(25, 8);
    path.quadraticBezierTo(30, 6, 32, 15);
    path.quadraticBezierTo(30, 28, 25, 30);
    path.quadraticBezierTo(20, 28, 18, 15);
    path.quadraticBezierTo(20, 6, 25, 8);
    path.close();
    return path;
  }

  Path _createUpperChestPath() {
    final path = Path();
    // Pectoralis major upper - anatomically precise fan shape
    path.moveTo(25, 3);
    path.quadraticBezierTo(40, 1, 47, 10);
    path.quadraticBezierTo(50, 16, 46, 24);
    path.quadraticBezierTo(38, 30, 25, 28);
    path.quadraticBezierTo(12, 30, 4, 24);
    path.quadraticBezierTo(0, 16, 3, 10);
    path.quadraticBezierTo(10, 1, 25, 3);
    path.close();
    return path;
  }

  Path _createLowerChestPath() {
    final path = Path();
    // Pectoralis major lower - broader, more anatomically accurate
    path.moveTo(25, 6);
    path.quadraticBezierTo(42, 4, 50, 12);
    path.quadraticBezierTo(52, 22, 48, 32);
    path.quadraticBezierTo(40, 40, 25, 38);
    path.quadraticBezierTo(10, 40, 2, 32);
    path.quadraticBezierTo(-2, 22, 0, 12);
    path.quadraticBezierTo(8, 4, 25, 6);
    path.close();
    return path;
  }

  Path _createBicepsPath() {
    final path = Path();
    path.moveTo(25, 5);
    path.quadraticBezierTo(30, 4, 32, 12);
    path.quadraticBezierTo(30, 30, 25, 32);
    path.quadraticBezierTo(20, 30, 18, 12);
    path.quadraticBezierTo(20, 4, 25, 5);
    path.close();
    return path;
  }

  Path _createUpperAbsPath() {
    final path = Path();
    // Rectus abdominis upper - anatomically accurate segmented muscle
    path.moveTo(25, 3);
    path.lineTo(38, 6);
    path.lineTo(38, 28);
    path.lineTo(25, 31);
    path.lineTo(12, 28);
    path.lineTo(12, 6);
    path.close();
    // Add anatomical segmentation lines
    path.moveTo(16, 12);
    path.lineTo(34, 12);
    path.moveTo(16, 20);
    path.lineTo(34, 20);
    // Central linea alba
    path.moveTo(25, 6);
    path.lineTo(25, 28);
    return path;
  }

  Path _createLowerAbsPath() {
    final path = Path();
    // Rectus abdominis lower - anatomically accurate with proper taper
    path.moveTo(25, 6);
    path.lineTo(35, 8);
    path.lineTo(32, 35);
    path.lineTo(25, 38);
    path.lineTo(18, 35);
    path.lineTo(15, 8);
    path.close();
    // Add anatomical segmentation
    path.moveTo(18, 16);
    path.lineTo(32, 16);
    path.moveTo(19, 26);
    path.lineTo(31, 26);
    // Central linea alba
    path.moveTo(25, 8);
    path.lineTo(25, 35);
    return path;
  }

  // Enhanced obliques - external oblique muscle
  Path _createObliquesPath() {
    final path = Path();
    path.moveTo(25, 2);
    path.quadraticBezierTo(30, 1, 34, 8);
    path.lineTo(32, 40);
    path.quadraticBezierTo(28, 45, 25, 43);
    path.quadraticBezierTo(22, 45, 18, 40);
    path.lineTo(16, 8);
    path.quadraticBezierTo(20, 1, 25, 2);
    // Add muscle fiber direction lines
    path.moveTo(19, 12);
    path.quadraticBezierTo(22, 18, 29, 15);
    path.moveTo(18, 20);
    path.quadraticBezierTo(21, 26, 30, 23);
    path.moveTo(17, 28);
    path.quadraticBezierTo(20, 34, 31, 31);
    path.close();
    return path;
  }

  // Hip flexors - anatomically precise
  Path _createHipFlexorsPath() {
    final path = Path();
    path.moveTo(25, 6);
    path.quadraticBezierTo(35, 4, 40, 12);
    path.quadraticBezierTo(38, 20, 32, 24);
    path.quadraticBezierTo(25, 26, 18, 24);
    path.quadraticBezierTo(12, 20, 10, 12);
    path.quadraticBezierTo(15, 4, 25, 6);
    path.close();
    return path;
  }

  // Adductors - inner thigh muscles
  Path _createAdductorsPath() {
    final path = Path();
    path.moveTo(25, 5);
    path.quadraticBezierTo(30, 3, 34, 12);
    path.lineTo(32, 45);
    path.quadraticBezierTo(28, 50, 25, 48);
    path.quadraticBezierTo(22, 50, 18, 45);
    path.lineTo(16, 12);
    path.quadraticBezierTo(20, 3, 25, 5);
    path.close();
    return path;
  }

  // Quadriceps - front thigh muscles
  Path _createQuadsPath() {
    final path = Path();
    path.moveTo(25, 5);
    path.quadraticBezierTo(35, 3, 40, 15);
    path.quadraticBezierTo(42, 35, 38, 55);
    path.quadraticBezierTo(30, 65, 25, 62);
    path.quadraticBezierTo(20, 65, 12, 55);
    path.quadraticBezierTo(8, 35, 10, 15);
    path.quadraticBezierTo(15, 3, 25, 5);
    // Add anatomical definition lines
    path.moveTo(18, 12);
    path.lineTo(20, 55);
    path.moveTo(30, 12);
    path.lineTo(28, 55);
    path.moveTo(25, 8);
    path.lineTo(25, 58);
    path.close();
    return path;
  }
}

// Enhanced body painter with better anatomy and depth
class EnhancedBodyPainter extends CustomPainter {
  final Gender gender;
  final bool showBack;

  EnhancedBodyPainter({required this.gender, required this.showBack});

  @override
  void paint(Canvas canvas, Size size) {
    final outlinePaint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final fillPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(size.width, size.height),
        [
          AppColors.surface.withValues(alpha: 0.1),
          AppColors.surface.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        [0.0, 0.7, 1.0],
      )
      ..style = PaintingStyle.fill;

    final shadowPaint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    final innerShadowPaint = Paint()
      ..shader = ui.Gradient.radial(
        Offset(size.width / 2, size.height / 2),
        size.width * 0.3,
        [
          Colors.transparent,
          AppColors.textTertiary.withValues(alpha: 0.05),
        ],
      )
      ..style = PaintingStyle.fill;

    final path = Path();

    if (showBack) {
      _drawEnhancedBackView(path, size);
    } else {
      _drawEnhancedFrontView(path, size);
    }

    // Draw multiple shadow layers for depth
    canvas.save();
    canvas.translate(3, 6);
    canvas.drawPath(path, shadowPaint);
    canvas.restore();

    canvas.save();
    canvas.translate(1, 2);
    final lightShadowPaint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, lightShadowPaint);
    canvas.restore();

    // Draw body fill
    canvas.drawPath(path, fillPaint);

    // Add inner shadow for depth
    canvas.drawPath(path, innerShadowPaint);

    // Draw outline
    canvas.drawPath(path, outlinePaint);
  }

  void _drawEnhancedFrontView(Path path, Size size) {
    final centerX = size.width / 2;

    // Head with better proportions
    path.addOval(Rect.fromCircle(
      center: Offset(centerX, 45),
      radius: 28,
    ));

    // Neck with natural curve
    path.moveTo(centerX - 10, 73);
    path.quadraticBezierTo(centerX - 8, 85, centerX - 12, 95);
    path.quadraticBezierTo(centerX + 12, 95, centerX + 8, 85);
    path.quadraticBezierTo(centerX + 10, 73, centerX + 10, 73);

    // Enhanced torso with anatomical curves
    path.moveTo(centerX - 12, 95);
    path.quadraticBezierTo(
        centerX - 50, 100, centerX - 55, 105); // Left shoulder
    path.quadraticBezierTo(centerX - 60, 130, centerX - 55, 140); // Left armpit
    path.quadraticBezierTo(centerX - 40, 200, centerX - 35, 240); // Left waist
    path.quadraticBezierTo(centerX - 42, 270, centerX - 38, 285); // Left hip

    // Enhanced left leg
    path.quadraticBezierTo(centerX - 40, 350, centerX - 35, 390);
    path.quadraticBezierTo(centerX - 32, 450, centerX - 28, 490);
    path.quadraticBezierTo(centerX - 20, 520, centerX - 15, 530);
    path.quadraticBezierTo(centerX - 8, 520, centerX - 10, 390);

    // Crotch area
    path.quadraticBezierTo(centerX, 385, centerX + 10, 390);

    // Enhanced right leg
    path.quadraticBezierTo(centerX + 8, 520, centerX + 15, 530);
    path.quadraticBezierTo(centerX + 20, 520, centerX + 28, 490);
    path.quadraticBezierTo(centerX + 32, 450, centerX + 35, 390);
    path.quadraticBezierTo(centerX + 40, 350, centerX + 38, 285);

    path.moveTo(centerX + 38, 285);

    // Right side torso
    path.quadraticBezierTo(centerX + 42, 270, centerX + 35, 240); // Right hip
    path.quadraticBezierTo(centerX + 40, 200, centerX + 55, 140); // Right waist
    path.quadraticBezierTo(
        centerX + 60, 130, centerX + 55, 105); // Right armpit
    path.quadraticBezierTo(
        centerX + 50, 100, centerX + 12, 95); // Right shoulder

    // Enhanced arms
    _drawEnhancedArms(path, centerX, false);
  }

  void _drawEnhancedBackView(Path path, Size size) {
    final centerX = size.width / 2;

    // Head (back of head) with better proportions
    path.addOval(Rect.fromCircle(
      center: Offset(centerX, 45),
      radius: 28,
    ));

    // Enhanced neck for back view
    path.moveTo(centerX - 10, 73);
    path.quadraticBezierTo(centerX - 8, 85, centerX - 12, 95);
    path.quadraticBezierTo(centerX + 12, 95, centerX + 8, 85);
    path.quadraticBezierTo(centerX + 10, 73, centerX + 10, 73);

    // Enhanced back torso (broader shoulders for back view)
    path.moveTo(centerX - 12, 95);
    path.quadraticBezierTo(
        centerX - 55, 98, centerX - 60, 105); // Left shoulder
    path.quadraticBezierTo(
        centerX - 65, 125, centerX - 58, 140); // Left lat area
    path.quadraticBezierTo(
        centerX - 38, 200, centerX - 32, 240); // Left waist (narrower)
    path.quadraticBezierTo(centerX - 40, 270, centerX - 36, 285); // Left hip

    // Enhanced left leg (back view)
    path.quadraticBezierTo(centerX - 38, 350, centerX - 33, 390);
    path.quadraticBezierTo(centerX - 30, 450, centerX - 26, 490);
    path.quadraticBezierTo(centerX - 18, 520, centerX - 15, 530);
    path.quadraticBezierTo(centerX - 8, 520, centerX - 10, 390);

    // Crotch area
    path.quadraticBezierTo(centerX, 385, centerX + 10, 390);

    // Enhanced right leg (back view)
    path.quadraticBezierTo(centerX + 8, 520, centerX + 15, 530);
    path.quadraticBezierTo(centerX + 18, 520, centerX + 26, 490);
    path.quadraticBezierTo(centerX + 30, 450, centerX + 33, 390);
    path.quadraticBezierTo(centerX + 38, 350, centerX + 36, 285);
    path.moveTo(centerX + 36, 285);

    // Right side back torso
    path.quadraticBezierTo(centerX + 40, 270, centerX + 32, 240); // Right hip
    path.quadraticBezierTo(centerX + 38, 200, centerX + 58, 140); // Right waist
    path.quadraticBezierTo(
        centerX + 65, 125, centerX + 60, 105); // Right lat area
    path.quadraticBezierTo(
        centerX + 55, 98, centerX + 12, 95); // Right shoulder

    // Enhanced arms for back view
    _drawEnhancedArms(path, centerX, true);
  }

  void _drawEnhancedArms(Path path, double centerX, bool isBack) {
    // Enhanced left arm with anatomical curves
    path.moveTo(centerX - 50, 100);
    path.quadraticBezierTo(centerX - 68, 105, centerX - 72, 115);
    path.quadraticBezierTo(centerX - 75, 135, centerX - 73, 155);
    path.quadraticBezierTo(centerX - 78, 175, centerX - 75, 195);
    path.quadraticBezierTo(centerX - 70, 200, centerX - 65, 195);
    path.quadraticBezierTo(centerX - 60, 180, centerX - 58, 160);
    path.quadraticBezierTo(centerX - 56, 140, centerX - 55, 115);
    path.quadraticBezierTo(centerX - 52, 105, centerX - 50, 100);

    // Enhanced right arm with anatomical curves
    path.moveTo(centerX + 50, 100);
    path.quadraticBezierTo(centerX + 52, 105, centerX + 55, 115);
    path.quadraticBezierTo(centerX + 56, 140, centerX + 58, 160);
    path.quadraticBezierTo(centerX + 60, 180, centerX + 65, 195);
    path.quadraticBezierTo(centerX + 70, 200, centerX + 75, 195);
    path.quadraticBezierTo(centerX + 78, 175, centerX + 73, 155);
    path.quadraticBezierTo(centerX + 75, 135, centerX + 72, 115);
    path.quadraticBezierTo(centerX + 68, 105, centerX + 50, 100);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Custom painter for individual muscle shapes with gradients and effects
class MusclePainter extends CustomPainter {
  final Path path;
  final LinearGradient gradient;
  final Color shadowColor;
  final double glowIntensity;
  final double strokeWidth;
  final bool isHovered;
  final double hoverIntensity;
  final bool isDarkMode;

  // Cache for performance optimization
  Path? _transformedPath;

  MusclePainter({
    required this.path,
    required this.gradient,
    required this.shadowColor,
    required this.glowIntensity,
    required this.strokeWidth,
    required this.isHovered,
    required this.hoverIntensity,
    this.isDarkMode = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Early exit if path is empty
    if (path.getBounds().isEmpty) return;

    // Transform the path to fit the size properly
    final transformedPath = _getTransformedPath(size);

    // Create gradient paint with proper bounds
    final pathBounds = transformedPath.getBounds();
    final fillPaint = Paint()
      ..shader = gradient.createShader(pathBounds)
      ..style = PaintingStyle.fill;

    // Create glow effect with adjusted intensity for dark mode
    final glowPaint = Paint()
      ..color = shadowColor.withValues(
          alpha: isDarkMode ? shadowColor.a * 0.7 : shadowColor.a)
      ..style = PaintingStyle.stroke
      ..strokeWidth = glowIntensity
      ..maskFilter = MaskFilter.blur(BlurStyle.outer, glowIntensity / 2);

    // Create stroke paint with adjusted color for dark mode
    final strokePaint = Paint()
      ..color = gradient.colors.first.withValues(
          alpha: isDarkMode ? 0.6 : 0.8) // Reduced alpha in dark mode
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    // Create hover glow effect with adjusted intensity for dark mode
    if (isHovered) {
      final hoverGlowPaint = Paint()
        ..color = (isDarkMode ? Colors.white : Colors.white)
            .withValues(alpha: 0.3 * hoverIntensity)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * hoverIntensity
        ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 6);
      canvas.drawPath(transformedPath, hoverGlowPaint);
    }

    // Draw glow effect
    if (glowIntensity > 0) {
      canvas.drawPath(transformedPath, glowPaint);
    }

    // Draw main muscle shape
    canvas.drawPath(transformedPath, fillPaint);

    // Draw stroke
    canvas.drawPath(transformedPath, strokePaint);

    // Add inner highlight for depth with adjusted intensity for dark mode
    final highlightPaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(pathBounds.left, pathBounds.top),
        Offset(pathBounds.left + pathBounds.width * 0.3,
            pathBounds.top + pathBounds.height * 0.3),
        [
          (isDarkMode ? Colors.white : Colors.white)
              .withValues(alpha: isDarkMode ? 0.1 : 0.2),
          Colors.transparent,
        ],
      )
      ..style = PaintingStyle.fill;
    canvas.drawPath(transformedPath, highlightPaint);
  }

  // Transform the path to fit the canvas size
  Path _getTransformedPath(Size size) {
    if (_transformedPath != null) {
      return _transformedPath!;
    }

    // Scale factor for better muscle placement
    final scaleX = size.width / 50.0;
    final scaleY = size.height / 550.0;

    // Matrix for transformation
    final matrix4 = Matrix4.identity()..scale(scaleX, scaleY);

    // Create transformed path
    _transformedPath = path.transform(matrix4.storage);
    return _transformedPath!;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    if (oldDelegate is! MusclePainter) return true;

    return oldDelegate.shadowColor != shadowColor ||
        (oldDelegate.glowIntensity - glowIntensity).abs() > 0.1 ||
        oldDelegate.isHovered != isHovered ||
        (oldDelegate.hoverIntensity - hoverIntensity).abs() > 0.01 ||
        oldDelegate.isDarkMode != isDarkMode;
  }

  @override
  bool shouldRebuildSemantics(covariant CustomPainter oldDelegate) => false;
}

// Extension for path comparison (simplified for performance)
extension PathComparison on Path {
  bool equals(Path other) {
    // Simple bounds comparison for performance
    // In a real implementation, you might want more precise comparison
    return getBounds() == other.getBounds();
  }
}

// Smart workout interaction methods
extension BodyAvatarWorkoutMethods on _BodyAvatarState {
  /// Generates a focus workout for specific muscle
  void _generateFocusWorkout(String muscleId) {
    final workout = SmartWorkoutService().generateTargetedWorkout(
      targetMuscles: [muscleId],
      muscleStates: widget.muscleStates,
      workoutType: 'focus',
      exerciseCount: 4,
    );

    widget.onWorkoutGenerated?.call(workout);
    _showWorkoutGeneratedSnackbar('Fokus-Training erstellt!');
  }

  /// Generates a light workout for recovering muscles
  void _generateLightWorkout(String muscleId) {
    final workout = SmartWorkoutService().generateTargetedWorkout(
      targetMuscles: [muscleId],
      muscleStates: widget.muscleStates,
      workoutType: 'light',
      exerciseCount: 3,
    );

    widget.onWorkoutGenerated?.call(workout);
    _showWorkoutGeneratedSnackbar('Leichtes Training erstellt!');
  }

  /// Generates full body workout for all fresh muscles
  void _generateFullBodyWorkout() {
    final freshMuscles = widget.muscleStates.entries
        .where((entry) => entry.value.readiness >= 75)
        .map((entry) => entry.key)
        .toList();

    final workout = SmartWorkoutService().generateTargetedWorkout(
      targetMuscles: freshMuscles,
      muscleStates: widget.muscleStates,
      workoutType: 'fullbody',
      exerciseCount: 8,
    );

    widget.onWorkoutGenerated?.call(workout);
    _showWorkoutGeneratedSnackbar('Ganzkörper-Training erstellt!');
  }

  /// Shows interactive dialog for muscle group with workout options
  void _showMuscleInteractionDialog(
      String muscleId, String muscleName, int readiness) {
    final exerciseDatabase = ExerciseMuscleDatabase();
    final exercises = exerciseDatabase.getExercisesForMuscle(muscleId);
    final muscleState = widget.muscleStates[muscleId];
    final isFresh = readiness >= 75;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildAdvancedMuscleInteractionSheet(
        muscleId,
        muscleName,
        readiness,
        exercises,
        muscleState,
        isFresh,
      ),
    );
  }

  /// Builds recovery tips based on readiness level
  List<String> _getRecoveryTips(int readiness) {
    if (readiness < 30) {
      return [
        'Ausreichend Schlaf (7-9 Stunden) ist essentiell',
        'Proteinreiche Ernährung für Muskelreparatur',
        'Leichte Dehnung oder Yoga zur Durchblutung',
        'Stressreduktion und Entspannungstechniken',
      ];
    } else if (readiness < 60) {
      return [
        'Aktive Erholung mit leichtem Cardio',
        'Massage oder Schaumstoffrolle verwenden',
        'Ausreichende Hydration (2-3 Liter Wasser)',
        'Warmes Bad oder Sauna zur Entspannung',
      ];
    } else {
      return [
        'Leichtes Aufwärmen vor dem Training',
        'Progressive Belastungssteigerung',
        'Gute Regeneration zwischen Trainingseinheiten',
      ];
    }
  }

  /// Builds recovery tips widget
  Widget _buildRecoveryTips(int readiness) {
    final tips = _getRecoveryTips(readiness);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.blue.withValues(alpha: 0.1),
            Colors.blue.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.blue.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa, color: Colors.blue, size: 20),
              const SizedBox(width: 8),
              Text(
                'Erholungs-Tipps',
                style: AppTextStyles.body2.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...tips.map((tip) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 6),
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tip,
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  /// Builds muscle stats section
  Widget _buildMuscleStatsSection(MuscleState? muscleState, int readiness) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatItem('Bereitschaft', '$readiness%'),
              _buildStatItem(
                  'Akute Last',
                  muscleState != null
                      ? '${muscleState.acuteLoad.toStringAsFixed(1)}'
                      : '0.0'),
              _buildStatItem(
                  'Chronische Last',
                  muscleState != null
                      ? '${muscleState.chronicLoad.toStringAsFixed(1)}'
                      : '0.0'),
            ],
          ),
          if (muscleState != null) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatItem(
                    'Schmerz-Level', '${muscleState.manualSoreness}/10'),
                _buildStatItem('Erholung',
                    '${((muscleState.chronicLoad / (muscleState.acuteLoad + 0.1)) * 100).round()}%'),
                _buildStatItem('Trainings-Frequenz',
                    '${_getWeeklyTrainingFrequency(muscleState)}x/Woche'),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  /// Formats the last workout time for display
  String _formatLastWorkout(MuscleState muscleState) {
    // Use lastTrainedAt instead of lastTrainingDate since it doesn't exist
    final lastWorkout = muscleState.lastTrainedAt;
    if (lastWorkout == null) return 'Noch nie trainiert';

    final now = DateTime.now();
    final difference = now.difference(lastWorkout);

    if (difference.inDays >= 7) {
      return '${difference.inDays} Tage';
    } else if (difference.inDays >= 1) {
      return '${difference.inDays} Tag${difference.inDays > 1 ? 'e' : ''}';
    } else if (difference.inHours >= 1) {
      return '${difference.inHours} Stunde${difference.inHours > 1 ? 'n' : ''}';
    } else {
      return 'Vor kurzem';
    }
  }

  /// Builds exercise recommendations section with detailed analysis
  Widget _buildExerciseRecommendations(
      String muscleId, List<Exercise> exercises, int readiness) {
    // Sort exercises by suitability for this muscle's current state
    final sortedExercises = exercises.toList()
      ..sort((a, b) => _compareExercisesBySuitability(a, b, readiness));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Empfohlene Übungen',
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...sortedExercises.take(5).map((exercise) =>
            _buildExerciseRecommendationCard(exercise, muscleId, readiness)),
      ],
    );
  }

  /// Compares exercises by suitability for current muscle state
  int _compareExercisesBySuitability(
      Exercise a, Exercise b, int muscleReadiness) {
    final suitabilityA = _getExerciseSuitability(a, muscleReadiness);
    final suitabilityB = _getExerciseSuitability(b, muscleReadiness);
    return suitabilityB.compareTo(suitabilityA); // Descending order
  }

  /// Builds individual exercise recommendation card
  Widget _buildExerciseRecommendationCard(
      Exercise exercise, String muscleId, int readiness) {
    final database = ExerciseMuscleDatabase();
    final impact = database.getMuscleImpactWeight(exercise.id, muscleId);
    final suitability = _getExerciseSuitability(exercise, readiness);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.05),
            AppColors.primary.withValues(alpha: 0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getDifficultyColor(_getExerciseDifficulty(exercise)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              _getExerciseIcon(exercise.category),
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  exercise.description,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    _buildExerciseMetric(
                        'Impact', '${(impact * 100).round()}%'),
                    const SizedBox(width: 16),
                    _buildExerciseMetric(
                        'Dauer', '${exercise.durationSeconds}s'),
                    const SizedBox(width: 16),
                    _buildExerciseMetric('Level',
                        _getDifficultyText(_getExerciseDifficulty(exercise))),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getSuitabilityColor(suitability).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _getSuitabilityText(suitability),
              style: AppTextStyles.caption.copyWith(
                color: _getSuitabilityColor(suitability),
                fontWeight: FontWeight.w600,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExerciseMetric(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.caption.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 10,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: AppColors.textSecondary,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  /// Shows snackbar when workout is generated
  void _showWorkoutGeneratedSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Text(message),
          ],
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  /// Builds the advanced muscle interaction bottom sheet with detailed recommendations
  Widget _buildAdvancedMuscleInteractionSheet(
    String muscleId,
    String muscleName,
    int readiness,
    List<Exercise> exercises,
    MuscleState? muscleState,
    bool isFresh,
  ) {
    final gradient = _getReadinessGradient(readiness);
    // Get recent workout sessions for this muscle group
    final recentWorkouts = _getRecentWorkoutsForMuscle(muscleId);
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Colors.white,
                Colors.white.withValues(alpha: 0.95),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 10,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with muscle info
              Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      gradient: gradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: gradient.colors.first.withValues(alpha: 0.3),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$readiness%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Icon(
                            isFresh
                                ? Icons.flash_on
                                : readiness >= 45
                                    ? Icons.refresh
                                    : Icons.schedule,
                            color: Colors.white,
                            size: 14,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          muscleName,
                          style: AppTextStyles.headline3.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          isFresh
                              ? 'Vollständig erholt - bereit für intensives Training'
                              : readiness >= 60
                                  ? 'Gute Bereitschaft - moderates Training möglich'
                                  : readiness >= 30
                                      ? 'In aktiver Erholung - Ruhe empfohlen'
                                      : 'Stark ermüdet - intensive Erholung nötig',
                          style: AppTextStyles.caption.copyWith(
                            color: gradient.colors.first,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (muscleState != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Letztes Training: ${_formatLastWorkout(muscleState)}',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Detailed Stats Section
              _buildMuscleStatsSection(muscleState, readiness),

              const SizedBox(height: 20),

              // Action buttons
              if (isFresh) ...[
                _buildActionButton(
                  'Fokus-Training starten',
                  'Speziell für $muscleName optimiert (4-6 Übungen)',
                  Icons.fitness_center,
                  AppColors.primary,
                  () => _generateFocusWorkout(muscleId),
                ),
                const SizedBox(height: 12),
                _buildActionButton(
                  'Ganzkörper-Training',
                  'Training für alle erholten Muskeln (8-10 Übungen)',
                  Icons.sports_gymnastics,
                  Colors.orange,
                  () => _generateFullBodyWorkout(),
                ),
              ] else if (readiness >= 45) ...[
                _buildActionButton(
                  'Leichtes Training',
                  'Sanfte Übungen für moderate Belastung',
                  Icons.self_improvement,
                  Colors.green,
                  () => _generateLightWorkout(muscleId),
                ),
                const SizedBox(height: 12),
                _buildRecoveryTips(readiness),
              ] else ...[
                _buildRecoveryTips(readiness),
              ],

              const SizedBox(height: 20),

              // Exercise Recommendations Section
              if (exercises.isNotEmpty)
                _buildExerciseRecommendations(muscleId, exercises, readiness),

              const SizedBox(height: 20),

              // Recent Workout History
              if (recentWorkouts.isNotEmpty)
                _buildRecentWorkoutHistory(recentWorkouts),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  /// Gets recent workout sessions for a specific muscle group
  List<Map<String, dynamic>> _getRecentWorkoutsForMuscle(String muscleId) {
    // In a real implementation, this would retrieve actual workout data
    // For now, we'll return mock data to demonstrate the UI
    // A real implementation would:
    // 1. Access workout session repository
    // 2. Filter sessions by exercises that target this muscle
    // 3. Return structured workout data

    // Mock data for demonstration
    return [
      {
        'date': DateTime.now().subtract(const Duration(days: 2)),
        'intensity': 'Moderate',
        'sets': 3,
      },
      {
        'date': DateTime.now().subtract(const Duration(days: 5)),
        'intensity': 'High',
        'sets': 4,
      },
      {
        'date': DateTime.now().subtract(const Duration(days: 8)),
        'intensity': 'Light',
        'sets': 2,
      },
    ];
  }

  /// Builds action button for workout generation
  Widget _buildActionButton(
    String title,
    String description,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              color.withValues(alpha: 0.1),
              color.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    description,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  /// Builds recent workout history section
  Widget _buildRecentWorkoutHistory(List<dynamic> recentWorkouts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.history, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              'Letzte Trainings (7 Tage)',
              style: AppTextStyles.body2.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: recentWorkouts
                .take(3)
                .map<Widget>(
                  (workout) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Training vom ${_formatWorkoutDate(workout)}',
                                style: AppTextStyles.caption.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                              Text(
                                '${_getWorkoutIntensity(workout)} Intensität',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '${_getWorkoutSets(workout)} Sets',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }

  /// Gets exercise suitability score based on readiness
  double _getExerciseSuitability(Exercise exercise, int readiness) {
    // Base score from difficulty match
    double score = 0.0;

    if (readiness >= 75) {
      // Fresh muscle - prefer compound and challenging exercises
      score = _getExerciseDifficulty(exercise) >= 2 ? 1.0 : 0.6;
    } else if (readiness >= 45) {
      // Recovering muscle - prefer lighter exercises
      score = _getExerciseDifficulty(exercise) <= 2 ? 0.8 : 0.4;
    } else {
      // Fatigued muscle - only light exercises
      score = _getExerciseDifficulty(exercise) == 1 ? 0.6 : 0.2;
    }

    // Bonus for shorter duration if muscle is not fresh
    if (readiness < 75 && exercise.durationSeconds <= 30) {
      score += 0.2;
    }

    return score;
  }

  /// Gets weekly training frequency estimate
  int _getWeeklyTrainingFrequency(MuscleState muscleState) {
    // Simple estimation based on chronic load relative to typical values
    final chronicLoad = muscleState.chronicLoad;
    if (chronicLoad >= 8.0) return 4;
    if (chronicLoad >= 6.0) return 3;
    if (chronicLoad >= 3.0) return 2;
    if (chronicLoad >= 1.0) return 1;
    return 0;
  }

  /// Formats workout date for display
  String _formatWorkoutDate(dynamic workout) {
    final date = workout['date'] as DateTime;
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Heute';
    } else if (difference.inDays == 1) {
      return 'Gestern';
    } else if (difference.inDays < 7) {
      return 'Vor ${difference.inDays} Tagen';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }

  /// Gets workout intensity description
  String _getWorkoutIntensity(dynamic workout) {
    return workout['intensity'] as String? ?? 'Unbekannt';
  }

  /// Gets number of sets from workout
  int _getWorkoutSets(dynamic workout) {
    return workout['sets'] as int? ?? 0;
  }

  /// Gets difficulty color for exercise cards
  Color _getDifficultyColor(int difficulty) {
    switch (difficulty) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  /// Gets difficulty text for display
  String _getDifficultyText(int difficulty) {
    switch (difficulty) {
      case 1:
        return 'Leicht';
      case 2:
        return 'Mittel';
      case 3:
        return 'Schwer';
      default:
        return 'Unbekannt';
    }
  }

  /// Gets exercise difficulty based on duration and category
  int _getExerciseDifficulty(Exercise exercise) {
    // Calculate difficulty based on duration and category
    if (exercise.category == ExerciseCategory.cardio) {
      if (exercise.durationSeconds >= 60) return 3;
      if (exercise.durationSeconds >= 45) return 2;
      return 1;
    } else {
      if (exercise.durationSeconds >= 60) return 3;
      if (exercise.durationSeconds >= 45) return 2;
      return 1;
    }
  }

  /// Gets exercise icon based on category
  IconData _getExerciseIcon(ExerciseCategory category) {
    switch (category) {
      case ExerciseCategory.fullBody:
        return Icons.sports_gymnastics;
      case ExerciseCategory.cardio:
        return Icons.directions_run;
      case ExerciseCategory.abs:
        return Icons.sports_martial_arts;
      case ExerciseCategory.legs:
        return Icons.directions_walk;
      case ExerciseCategory.arms:
        return Icons.sports_handball;
    }
  }

  /// Gets suitability color for exercise recommendations
  Color _getSuitabilityColor(double suitability) {
    if (suitability >= 0.8) return Colors.green;
    if (suitability >= 0.6) return Colors.orange;
    return Colors.red;
  }

  /// Gets suitability text for display
  String _getSuitabilityText(double suitability) {
    if (suitability >= 0.8) return 'Optimal';
    if (suitability >= 0.6) return 'Geeignet';
    return 'Vorsicht';
  }
}
