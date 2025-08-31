import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/services/advanced_recovery_timer_service.dart';
import '../../../widgets/app_card.dart';

class WorkoutStatisticsCard extends StatelessWidget {
  final AdvancedRecoveryTimerService recoveryService;
  final VoidCallback? onViewDetails;

  const WorkoutStatisticsCard({
    Key? key,
    required this.recoveryService,
    this.onViewDetails,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final weeklyAnalysis = recoveryService.getWeeklyAnalysis();

    return AppCard(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primary.withValues(alpha: 0.8)
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.analytics,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wöchentliche Statistiken',
                        style: AppTextStyles.headline3.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Trainingsbalance & Fortschritt',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onViewDetails != null)
                  GestureDetector(
                    onTap: onViewDetails,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 24),

            // Overall Balance Score
            _buildBalanceScore(weeklyAnalysis.overallBalance),

            const SizedBox(height: 24),

            // Muscle Groups Statistics
            _buildMuscleGroupStats(weeklyAnalysis.muscleData),

            const SizedBox(height: 20),

            // Recommendations
            if (weeklyAnalysis.recommendations.isNotEmpty)
              _buildRecommendations(weeklyAnalysis.recommendations),
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceScore(double balance) {
    final balanceColor = _getBalanceColor(balance);
    final balanceText = _getBalanceText(balance);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            balanceColor.withValues(alpha: 0.1),
            balanceColor.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: balanceColor.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          // Balance Circle
          Container(
            width: 60,
            height: 60,
            child: Stack(
              children: [
                // Background circle
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey.withValues(alpha: 0.2),
                  ),
                ),
                // Progress circle
                CustomPaint(
                  size: const Size(60, 60),
                  painter: CircularProgressPainter(
                    progress: balance / 100,
                    color: balanceColor,
                    strokeWidth: 6,
                  ),
                ),
                // Percentage text
                Center(
                  child: Text(
                    '${balance.round()}%',
                    style: AppTextStyles.body2.copyWith(
                      fontWeight: FontWeight.bold,
                      color: balanceColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Trainingsbalance',
                  style: AppTextStyles.body2.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  balanceText,
                  style: AppTextStyles.caption.copyWith(
                    color: balanceColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Gleichmäßige Verteilung der Trainingslasten',
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMuscleGroupStats(Map<String, MuscleWeeklyData> muscleData) {
    if (muscleData.isEmpty) {
      return _buildEmptyState();
    }

    // Sort muscles by recovery score
    final sortedMuscles = muscleData.entries.toList()
      ..sort((a, b) => b.value.recoveryScore.compareTo(a.value.recoveryScore));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Muskelgruppen Übersicht',
          style: AppTextStyles.body2.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        ...sortedMuscles
            .take(5)
            .map((entry) => _buildMuscleStatRow(entry.key, entry.value)),
        if (sortedMuscles.length > 5)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '+${sortedMuscles.length - 5} weitere Muskeln',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMuscleStatRow(String muscleId, MuscleWeeklyData data) {
    final recoveryColor = _getRecoveryColor(data.recoveryScore);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          // Muscle indicator
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: recoveryColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),

          // Muscle name
          Expanded(
            flex: 2,
            child: Text(
              _getMuscleDisplayName(muscleId),
              style: AppTextStyles.caption.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          // Sets
          Expanded(
            child: Text(
              '${data.totalSets} Sets',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          // Recovery score
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: recoveryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${data.recoveryScore.round()}%',
              style: AppTextStyles.caption.copyWith(
                color: recoveryColor,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendations(List<String> recommendations) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 16,
              color: Colors.orange,
            ),
            const SizedBox(width: 6),
            Text(
              'Empfehlungen',
              style: AppTextStyles.body2.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.orange,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...recommendations.map(
          (recommendation) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 6),
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    recommendation,
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.fitness_center,
            size: 48,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Keine Trainingsdaten',
            style: AppTextStyles.body2.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Starte dein erstes Training für Statistiken',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Color _getBalanceColor(double balance) {
    if (balance >= 80) return Colors.green;
    if (balance >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getBalanceText(double balance) {
    if (balance >= 80) return 'Ausgezeichnet';
    if (balance >= 60) return 'Verbesserbar';
    return 'Unausgewogen';
  }

  Color _getRecoveryColor(double recovery) {
    if (recovery >= 80) return Colors.green;
    if (recovery >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getMuscleDisplayName(String muscleId) {
    // Map muscle IDs to display names
    final muscleNames = {
      'chest_upper': 'Obere Brust',
      'chest_lower': 'Untere Brust',
      'delts_anterior': 'Vordere Schulter',
      'delts_lateral': 'Seitliche Schulter',
      'delts_posterior': 'Hintere Schulter',
      'biceps': 'Bizeps',
      'triceps_long': 'Trizeps',
      'lats': 'Latissimus',
      'mid_traps': 'Trapezius',
      'abs_upper': 'Oberer Bauch',
      'abs_lower': 'Unterer Bauch',
      'obliques': 'Seitlicher Bauch',
      'quads': 'Quadrizeps',
      'hamstrings': 'Beinbeuger',
      'glutes': 'Gesäß',
      'calves': 'Waden',
    };
    return muscleNames[muscleId] ?? muscleId;
  }
}

// Custom painter for circular progress
class CircularProgressPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  CircularProgressPainter({
    required this.progress,
    required this.color,
    this.strokeWidth = 4.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * 3.14159 * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2, // Start from top
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => true;
}
