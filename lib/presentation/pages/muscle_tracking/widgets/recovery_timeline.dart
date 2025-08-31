import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../domain/entities/muscle_group.dart';
import '../../../../domain/entities/muscle_state.dart';

class RecoveryTimeline extends StatelessWidget {
  final Map<String, MuscleState> muscleStates;
  final Map<String, MuscleGroup> muscleGroups;

  const RecoveryTimeline({
    Key? key,
    required this.muscleStates,
    required this.muscleGroups,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final sortedMuscles = _getSortedMusclesByRecovery();

    if (sortedMuscles.isEmpty) {
      return Center(
        child: Column(
          children: [
            Icon(
              Icons.timeline,
              size: 48,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'Keine Erholungsdaten verfügbar',
              style: AppTextStyles.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Timeline header
        Row(
          children: [
            Text(
              'Nächste 48 Stunden',
              style: AppTextStyles.headline4,
            ),
            const Spacer(),
            Text(
              'Jetzt',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Timeline
        Container(
          height: 300,
          child: ListView.builder(
            itemCount: sortedMuscles.length,
            itemBuilder: (context, index) {
              final entry = sortedMuscles[index];
              return _buildTimelineItem(entry.key, entry.value, index == 0);
            },
          ),
        ),
      ],
    );
  }

  List<MapEntry<String, MuscleState>> _getSortedMusclesByRecovery() {
    final musclesWithStates = muscleStates.entries
        .where((entry) => entry.value.lastTrainedAt != null)
        .toList();

    // Sort by recovery time (soonest first)
    musclesWithStates.sort((a, b) {
      final aRecoveryTime = _getFullRecoveryTime(a.key, a.value);
      final bRecoveryTime = _getFullRecoveryTime(b.key, b.value);
      return aRecoveryTime.compareTo(bRecoveryTime);
    });

    return musclesWithStates;
  }

  DateTime _getFullRecoveryTime(String muscleId, MuscleState muscleState) {
    final muscleGroup = muscleGroups[muscleId];
    if (muscleGroup == null || muscleState.lastTrainedAt == null) {
      return DateTime.now();
    }

    return muscleState.lastTrainedAt!
        .add(Duration(hours: muscleGroup.recoveryHours));
  }

  Widget _buildTimelineItem(
      String muscleId, MuscleState muscleState, bool isFirst) {
    final muscleGroup = muscleGroups[muscleId];
    if (muscleGroup == null) return const SizedBox.shrink();

    final now = DateTime.now();
    final fullRecoveryTime = _getFullRecoveryTime(muscleId, muscleState);
    final isRecovered = now.isAfter(fullRecoveryTime);
    final hoursUntilRecovery = fullRecoveryTime.difference(now).inHours;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: isRecovered
                      ? Colors.green
                      : _getReadinessColor(muscleState.readiness),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
              if (!isFirst)
                Container(
                  width: 2,
                  height: 40,
                  color: AppColors.textSecondary.withValues(alpha: 0.3),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Muscle info
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isRecovered
                      ? Colors.green.withValues(alpha: 0.3)
                      : _getReadinessColor(muscleState.readiness)
                          .withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        muscleGroup.name,
                        style: AppTextStyles.headline4,
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isRecovered
                              ? Colors.green
                              : _getReadinessColor(muscleState.readiness),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isRecovered ? 'Erholt' : '${muscleState.readiness}%',
                          style: AppTextStyles.caption
                              .copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isRecovered) ...[
                    Text(
                      'Vollständig erholt',
                      style: AppTextStyles.body2.copyWith(color: Colors.green),
                    ),
                  ] else ...[
                    Text(
                      hoursUntilRecovery > 0
                          ? 'Erholt in ${hoursUntilRecovery}h'
                          : 'Bald erholt',
                      style: AppTextStyles.body2.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Letztes Training: ${_formatDateTime(muscleState.lastTrainedAt!)}',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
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

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return 'vor ${difference.inDays} Tag${difference.inDays == 1 ? '' : 'en'}';
    } else if (difference.inHours > 0) {
      return 'vor ${difference.inHours} Stunde${difference.inHours == 1 ? '' : 'n'}';
    } else {
      return 'vor ${difference.inMinutes} Minute${difference.inMinutes == 1 ? '' : 'n'}';
    }
  }
}
