import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';

class BodyVisualization extends StatelessWidget {
  final Map<String, MuscleGroup> muscleGroups;
  final Map<String, MuscleState> muscleStates;

  const BodyVisualization({
    Key? key,
    required this.muscleGroups,
    required this.muscleStates,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 400,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Body outline
          Container(
            width: 200,
            height: 350,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                  color: AppColors.textSecondary.withValues(alpha: 0.3)),
            ),
          ),

          // Muscle group indicators
          ..._buildMuscleIndicators(),
        ],
      ),
    );
  }

  List<Widget> _buildMuscleIndicators() {
    final indicators = <Widget>[];

    // Upper body muscles
    indicators.addAll(_buildUpperBodyIndicators());

    // Lower body muscles
    indicators.addAll(_buildLowerBodyIndicators());

    // Core muscles
    indicators.addAll(_buildCoreIndicators());

    return indicators;
  }

  List<Widget> _buildUpperBodyIndicators() {
    return [
      // Chest
      _buildMuscleIndicator(
        'chest',
        const Offset(0, -80),
        'Brust',
      ),

      // Shoulders
      _buildMuscleIndicator(
        'shoulders',
        const Offset(-60, -100),
        'Schultern',
      ),
      _buildMuscleIndicator(
        'shoulders',
        const Offset(60, -100),
        'Schultern',
        isRight: true,
      ),

      // Arms
      _buildMuscleIndicator(
        'biceps',
        const Offset(-80, -60),
        'Bizeps',
      ),
      _buildMuscleIndicator(
        'biceps',
        const Offset(80, -60),
        'Bizeps',
        isRight: true,
      ),

      _buildMuscleIndicator(
        'triceps',
        const Offset(-90, -40),
        'Trizeps',
      ),
      _buildMuscleIndicator(
        'triceps',
        const Offset(90, -40),
        'Trizeps',
        isRight: true,
      ),

      // Back
      _buildMuscleIndicator(
        'back',
        const Offset(0, -60),
        'Rücken',
      ),
    ];
  }

  List<Widget> _buildLowerBodyIndicators() {
    return [
      // Glutes
      _buildMuscleIndicator(
        'glutes',
        const Offset(0, 40),
        'Gesäß',
      ),

      // Quadriceps
      _buildMuscleIndicator(
        'quadriceps',
        const Offset(-30, 80),
        'Quadrizeps',
      ),
      _buildMuscleIndicator(
        'quadriceps',
        const Offset(30, 80),
        'Quadrizeps',
        isRight: true,
      ),

      // Hamstrings
      _buildMuscleIndicator(
        'hamstrings',
        const Offset(-35, 100),
        'Beinbeuger',
      ),
      _buildMuscleIndicator(
        'hamstrings',
        const Offset(35, 100),
        'Beinbeuger',
        isRight: true,
      ),

      // Calves
      _buildMuscleIndicator(
        'calves',
        const Offset(-25, 140),
        'Waden',
      ),
      _buildMuscleIndicator(
        'calves',
        const Offset(25, 140),
        'Waden',
        isRight: true,
      ),
    ];
  }

  List<Widget> _buildCoreIndicators() {
    return [
      // Abs
      _buildMuscleIndicator(
        'abs',
        const Offset(0, -20),
        'Bauch',
      ),

      // Obliques
      _buildMuscleIndicator(
        'obliques',
        const Offset(-40, -10),
        'Seitl. Bauch',
      ),
      _buildMuscleIndicator(
        'obliques',
        const Offset(40, -10),
        'Seitl. Bauch',
        isRight: true,
      ),

      // Lower back
      _buildMuscleIndicator(
        'lower_back',
        const Offset(0, 10),
        'Unt. Rücken',
      ),
    ];
  }

  Widget _buildMuscleIndicator(
    String muscleId,
    Offset position,
    String label, {
    bool isRight = false,
  }) {
    final muscleGroup = muscleGroups[muscleId];
    final muscleState = muscleStates[muscleId];

    if (muscleGroup == null) return const SizedBox.shrink();

    final readiness = muscleState?.readiness ?? 100;
    final color = _getReadinessColor(readiness);

    return Positioned(
      left: 100 + position.dx - 15,
      top: 175 + position.dy - 15,
      child: GestureDetector(
        onTap: () => _showMuscleDetails(muscleGroup, muscleState),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '${readiness}',
              style: AppTextStyles.caption.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getReadinessColor(int readiness) {
    if (readiness >= 80) return Colors.green;
    if (readiness >= 60) return Colors.yellow[700]!;
    if (readiness >= 40) return Colors.orange;
    return Colors.red;
  }

  void _showMuscleDetails(MuscleGroup muscleGroup, MuscleState? muscleState) {
    // This would show a dialog or bottom sheet with muscle details
    // For now, we'll just print the info
    print(
        'Muscle: ${muscleGroup.name}, Readiness: ${muscleState?.readiness ?? 100}%');
  }
}
