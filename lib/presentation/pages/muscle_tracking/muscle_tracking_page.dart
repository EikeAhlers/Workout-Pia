import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/di/injection_container.dart';
import '../../../domain/entities/muscle_group.dart';
import '../../widgets/app_card.dart';
import 'bloc/muscle_tracking_bloc.dart';
import 'bloc/muscle_tracking_event.dart';
import 'bloc/muscle_tracking_state.dart';
import 'widgets/muscle_group_card.dart';
import 'widgets/body_visualization.dart';
import 'widgets/recovery_timeline.dart';

class MuscleTrackingPage extends StatelessWidget {
  const MuscleTrackingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MuscleTrackingBloc(
        muscleTrackingService: sl(),
      )..add(LoadMuscleData()),
      child: const MuscleTrackingView(),
    );
  }
}

class MuscleTrackingView extends StatefulWidget {
  const MuscleTrackingView({Key? key}) : super(key: key);

  @override
  State<MuscleTrackingView> createState() => _MuscleTrackingViewState();
}

class _MuscleTrackingViewState extends State<MuscleTrackingView>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          'Muskel-Tracking',
          style: AppTextStyles.headline2.copyWith(color: AppColors.textPrimary),
        ),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<MuscleTrackingBloc>().add(RefreshMuscleData());
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          tabs: const [
            Tab(text: 'Übersicht', icon: Icon(Icons.dashboard)),
            Tab(text: 'Körper', icon: Icon(Icons.accessibility)),
            Tab(text: 'Verlauf', icon: Icon(Icons.timeline)),
          ],
        ),
      ),
      body: BlocConsumer<MuscleTrackingBloc, MuscleTrackingState>(
        listener: (context, state) {
          if (state is MuscleTrackingError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is MuscleTrackingLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is MuscleTrackingError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(
                    'Fehler beim Laden',
                    style: AppTextStyles.headline3,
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

          if (state is MuscleTrackingLoaded) {
            return TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(state),
                _buildBodyVisualizationTab(state),
                _buildTimelineTab(state),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildOverviewTab(MuscleTrackingLoaded state) {
    final groupedMuscles = _groupMusclesByCategory(state.muscleGroups);
    final overallReadiness = _calculateOverallReadiness(state);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Overall Readiness Card
        AppCard(
          child: Column(
            children: [
              Text(
                'Gesamtbereitschaft',
                style: AppTextStyles.headline3,
              ),
              const SizedBox(height: 16),
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                      value: overallReadiness / 100,
                      strokeWidth: 12,
                      backgroundColor: AppColors.surface,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _getReadinessColor(overallReadiness),
                      ),
                    ),
                  ),
                  Column(
                    children: [
                      Text(
                        '${overallReadiness.round()}%',
                        style: AppTextStyles.headline1.copyWith(
                          color: _getReadinessColor(overallReadiness),
                        ),
                      ),
                      Text(
                        _getReadinessText(overallReadiness),
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _getReadinessAdvice(overallReadiness),
                style: AppTextStyles.body2,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Muscle Groups by Category
        ...groupedMuscles.entries.map(
            (entry) => _buildCategorySection(entry.key, entry.value, state)),
      ],
    );
  }

  Widget _buildBodyVisualizationTab(MuscleTrackingLoaded state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AppCard(
            child: Column(
              children: [
                Text(
                  'Körper-Visualisierung',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 16),
                BodyVisualization(
                  muscleGroups: state.muscleGroups,
                  muscleStates: state.muscleStates,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Legende',
                  style: AppTextStyles.headline4,
                ),
                const SizedBox(height: 12),
                _buildLegendItem('Bereit (80-100%)', Colors.green),
                _buildLegendItem('Gut (60-79%)', Colors.yellow[700]!),
                _buildLegendItem('Müde (40-59%)', Colors.orange),
                _buildLegendItem('Erschöpft (0-39%)', Colors.red),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineTab(MuscleTrackingLoaded state) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Erholungsverlauf',
                  style: AppTextStyles.headline3,
                ),
                const SizedBox(height: 16),
                RecoveryTimeline(
                  muscleStates: state.muscleStates,
                  muscleGroups: state.muscleGroups,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    MuscleGroupCategory category,
    List<MuscleGroup> muscles,
    MuscleTrackingLoaded state,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: _getCategoryColor(category),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  _getCategoryName(category),
                  style: AppTextStyles.headline4,
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...muscles.map((muscle) {
              final muscleState = state.muscleStates[muscle.id];
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: MuscleGroupCard(
                  muscleGroup: muscle,
                  muscleState: muscleState,
                  onSorenessUpdate: (soreness) {
                    context.read<MuscleTrackingBloc>().add(
                          UpdateMusclesoreness(muscle.id, soreness),
                        );
                  },
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Text(text, style: AppTextStyles.body2),
        ],
      ),
    );
  }

  Map<MuscleGroupCategory, List<MuscleGroup>> _groupMusclesByCategory(
    Map<String, MuscleGroup> muscleGroups,
  ) {
    final grouped = <MuscleGroupCategory, List<MuscleGroup>>{};

    for (final muscle in muscleGroups.values) {
      grouped.putIfAbsent(muscle.category, () => []).add(muscle);
    }

    return grouped;
  }

  double _calculateOverallReadiness(MuscleTrackingLoaded state) {
    if (state.muscleStates.isEmpty) return 100.0;

    final readinessValues = state.muscleStates.values
        .map((state) => state.readiness.toDouble())
        .toList();

    return readinessValues.reduce((a, b) => a + b) / readinessValues.length;
  }

  Color _getReadinessColor(double readiness) {
    if (readiness >= 80) return Colors.green;
    if (readiness >= 60) return Colors.yellow[700]!;
    if (readiness >= 40) return Colors.orange;
    return Colors.red;
  }

  String _getReadinessText(double readiness) {
    if (readiness >= 80) return 'Bereit';
    if (readiness >= 60) return 'Gut';
    if (readiness >= 40) return 'Müde';
    return 'Erschöpft';
  }

  String _getReadinessAdvice(double readiness) {
    if (readiness >= 80) {
      return 'Perfekt! Du bist bereit für ein intensives Training.';
    } else if (readiness >= 60) {
      return 'Gute Verfassung. Ein moderates Training ist empfehlenswert.';
    } else if (readiness >= 40) {
      return 'Du bist etwas müde. Leichtes Training oder Erholung.';
    } else {
      return 'Deine Muskeln brauchen Erholung. Pausiere oder mache nur sehr leichte Übungen.';
    }
  }

  Color _getCategoryColor(MuscleGroupCategory category) {
    switch (category) {
      case MuscleGroupCategory.upperBody:
        return Colors.blue;
      case MuscleGroupCategory.lowerBody:
        return Colors.green;
      case MuscleGroupCategory.core:
        return Colors.orange;
    }
  }

  String _getCategoryName(MuscleGroupCategory category) {
    switch (category) {
      case MuscleGroupCategory.upperBody:
        return 'Oberkörper';
      case MuscleGroupCategory.lowerBody:
        return 'Unterkörper';
      case MuscleGroupCategory.core:
        return 'Core';
    }
  }
}
