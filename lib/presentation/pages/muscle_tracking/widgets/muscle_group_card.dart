import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';

class MuscleGroupCard extends StatelessWidget {
  final MuscleGroup muscleGroup;
  final MuscleState? muscleState;
  final Function(int) onSorenessUpdate;

  const MuscleGroupCard({
    Key? key,
    required this.muscleGroup,
    this.muscleState,
    required this.onSorenessUpdate,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final readiness = muscleState?.readiness ?? 100;
    final soreness = muscleState?.manualSoreness ?? 0;
    final lastWorked = muscleState?.lastTrainedAt;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getReadinessColor(readiness).withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      muscleGroup.name,
                      style: AppTextStyles.headline4,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      muscleGroup.description,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getReadinessColor(readiness),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '${readiness}%',
                  style: AppTextStyles.button.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Readiness Bar
          Row(
            children: [
              Text(
                'Bereitschaft:',
                style: AppTextStyles.caption,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: readiness / 100,
                  backgroundColor: AppColors.surface,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getReadinessColor(readiness),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _getReadinessText(readiness),
                style: AppTextStyles.caption.copyWith(
                  color: _getReadinessColor(readiness),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Soreness Selector
          Row(
            children: [
              Text(
                'Muskelkater:',
                style: AppTextStyles.caption,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Row(
                  children: List.generate(5, (index) {
                    final level = index + 1;
                    final isSelected = soreness >= level;

                    return GestureDetector(
                      onTap: () => onSorenessUpdate(level),
                      child: Container(
                        margin: const EdgeInsets.only(right: 4),
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? _getSorenessColor(level)
                              : AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _getSorenessColor(level),
                            width: 1,
                          ),
                        ),
                        child: isSelected
                            ? const Icon(
                                Icons.fitness_center,
                                size: 12,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),

          if (lastWorked != null) ...[
            const SizedBox(height: 8),
            Text(
              'Letztes Training: ${_formatLastWorked(lastWorked)}',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _getReadinessColor(int readiness) {
    if (readiness >= 80) return Colors.green;
    if (readiness >= 60) return Colors.yellow[700]!;
    if (readiness >= 40) return Colors.orange;
    return Colors.red;
  }

  String _getReadinessText(int readiness) {
    if (readiness >= 80) return 'Bereit';
    if (readiness >= 60) return 'Gut';
    if (readiness >= 40) return 'Müde';
    return 'Erschöpft';
  }

  Color _getSorenessColor(int level) {
    switch (level) {
      case 1:
        return Colors.green;
      case 2:
        return Colors.yellow[700]!;
      case 3:
        return Colors.orange;
      case 4:
        return Colors.red;
      case 5:
        return Colors.red[900]!;
      default:
        return Colors.grey;
    }
  }

  String _formatLastWorked(DateTime lastWorked) {
    final now = DateTime.now();
    final difference = now.difference(lastWorked);

    if (difference.inDays > 0) {
      return 'vor ${difference.inDays} Tag${difference.inDays == 1 ? '' : 'en'}';
    } else if (difference.inHours > 0) {
      return 'vor ${difference.inHours} Stunde${difference.inHours == 1 ? '' : 'n'}';
    } else {
      return 'vor ${difference.inMinutes} Minute${difference.inMinutes == 1 ? '' : 'n'}';
    }
  }
}
