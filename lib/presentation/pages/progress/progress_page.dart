import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';
import '../../../domain/entities/user_progress.dart';
import '../../../domain/entities/workout_session.dart';
import '../../widgets/app_card.dart';
import '../../widgets/progress_ring.dart';
import 'bloc/progress_bloc.dart';
import 'bloc/progress_event.dart';
import 'bloc/progress_state.dart';
import 'widgets/workout_calendar.dart';
import 'widgets/day_detail_dialog.dart';

class ProgressPage extends StatelessWidget {
  const ProgressPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ProgressBloc(
        getUserProgress: sl(),
      )..add(LoadProgressData()),
      child: const ProgressView(),
    );
  }
}

class ProgressView extends StatelessWidget {
  const ProgressView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Fortschritt',
          style: AppTextStyles.headline2,
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
      ),
      body: BlocBuilder<ProgressBloc, ProgressState>(
        builder: (context, state) {
          if (state is ProgressLoading) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            );
          }

          if (state is ProgressLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<ProgressBloc>().add(LoadProgressData());
              },
              color: AppColors.primary,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _buildOverviewSection(state.userProgress),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _buildStatsSection(state.userProgress),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _buildStreakSection(state.userProgress),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _buildRecentWorkoutsSection(state.userProgress),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: _buildCalendarSection(context, state.userProgress),
                    ),
                  ),

                  // Bottom safe area padding
                  const SliverPadding(
                    padding: EdgeInsets.only(bottom: 100),
                  ),
                ],
              ),
            );
          }

          if (state is ProgressError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Fehler beim Laden',
                    style: AppTextStyles.headline2,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    state.message,
                    style: AppTextStyles.body2,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildOverviewSection(UserProgress progress) {
    return AppCard(
      child: Row(
        children: [
          ProgressRing(
            progress: progress.currentStreak > 0
                ? (progress.currentStreak / 30).clamp(0.0, 1.0)
                : 0.0,
            size: 100,
            strokeWidth: 8,
            progressColor: AppColors.accent,
            centerText: '${progress.currentStreak}',
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aktuelle Serie',
                  style: AppTextStyles.body2,
                ),
                const SizedBox(height: 4),
                Text(
                  '${progress.currentStreak} ${progress.currentStreak == 1 ? 'Tag' : 'Tage'}',
                  style: AppTextStyles.headline2.copyWith(
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Beste Serie: ${progress.longestStreak} ${progress.longestStreak == 1 ? 'Tag' : 'Tage'}',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(UserProgress progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Statistiken',
          style: AppTextStyles.headline2,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.fitness_center,
                      size: 32,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${progress.totalWorkouts}',
                      style: AppTextStyles.headline1.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      'Trainings gesamt',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 32,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${progress.totalWorkouts}',
                      style: AppTextStyles.headline1.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                    Text(
                      'Trainings absolviert',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 32,
                      color: AppColors.secondary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${progress.workoutsThisWeek}',
                      style: AppTextStyles.headline1.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    Text(
                      'Diese Woche',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.trending_up,
                      size: 32,
                      color: AppColors.success,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${progress.workoutsThisMonth}',
                      style: AppTextStyles.headline1.copyWith(
                        color: AppColors.success,
                      ),
                    ),
                    Text(
                      'Diesen Monat',
                      style: AppTextStyles.caption,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStreakSection(UserProgress progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Serien-Verlauf',
          style: AppTextStyles.headline2,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Aktuelle Serie',
                    style: AppTextStyles.body1,
                  ),
                  Text(
                    '${progress.currentStreak} ${progress.currentStreak == 1 ? 'Tag' : 'Tage'}',
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.accent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Beste Serie',
                    style: AppTextStyles.body1,
                  ),
                  Text(
                    '${progress.longestStreak} ${progress.longestStreak == 1 ? 'Tag' : 'Tage'}',
                    style: AppTextStyles.body1.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              if (progress.lastWorkoutDate != null) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Letztes Training',
                      style: AppTextStyles.body1,
                    ),
                    Text(
                      _formatDate(progress.lastWorkoutDate!),
                      style: AppTextStyles.body1.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecentWorkoutsSection(UserProgress progress) {
    if (progress.recentSessions.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Letzte Trainings',
            style: AppTextStyles.headline2,
          ),
          const SizedBox(height: 12),
          AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.fitness_center,
                  size: 48,
                  color: AppColors.textTertiary,
                ),
                const SizedBox(height: 12),
                Text(
                  'Noch keine Trainings',
                  style: AppTextStyles.body1,
                ),
                Text(
                  'Starte dein erstes Training!',
                  style: AppTextStyles.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Letzte Trainings',
          style: AppTextStyles.headline2,
        ),
        const SizedBox(height: 12),
        ...progress.recentSessions
            .take(5)
            .map(
              (session) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: session.completed
                              ? AppColors.success
                              : AppColors.warning,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatDate(session.startTime),
                              style: AppTextStyles.body1.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${session.duration.inMinutes} Min Training',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      if (session.completed)
                        Icon(
                          Icons.check_circle,
                          color: AppColors.success,
                          size: 20,
                        ),
                    ],
                  ),
                ),
              ),
            )
            .toList(),
      ],
    );
  }

  Widget _buildCalendarSection(BuildContext context, UserProgress progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trainings-Kalender',
          style: AppTextStyles.headline2,
        ),
        const SizedBox(height: 12),
        WorkoutCalendar(
          workoutCalendar: progress.workoutCalendar,
          recentSessions: progress.recentSessions,
          onDayTapped: (date) =>
              _showDayDetail(context, date, progress.recentSessions),
        ),
      ],
    );
  }

  void _showDayDetail(
      BuildContext context, DateTime date, List<WorkoutSession> sessions) {
    showDialog(
      context: context,
      builder: (context) => DayDetailDialog(
        date: date,
        sessions: sessions,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Heute';
    } else if (difference == 1) {
      return 'Gestern';
    } else if (difference < 7) {
      return '$difference Tage her';
    } else {
      return '${date.day}.${date.month}.${date.year}';
    }
  }
}
