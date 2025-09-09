import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/progress_chart.dart';
import '../widgets/streak_widget.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().loadHabits();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshProgress() async {
    await context.read<HabitProvider>().loadHabits();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(
        Theme.of(context).brightness,
      ),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.mediumSpacing),
              child: Row(
                children: [
                  Text(
                    'Progress',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.getTextColor(
                        Theme.of(context).brightness,
                      ),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _refreshProgress,
                    icon: const Icon(
                      Icons.refresh_rounded,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          Consumer<HabitProvider>(
            builder: (context, habitProvider, child) {
              if (habitProvider.isLoading) {
                return const SliverFillRemaining(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                );
              }

              if (habitProvider.error != null) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline_rounded,
                          size: 64,
                          color: AppTheme.getTextSecondaryColor(
                            Theme.of(context).brightness,
                          ),
                        ),
                        const SizedBox(height: AppTheme.mediumSpacing),
                        Text(
                          'Something went wrong',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.getTextColor(
                              Theme.of(context).brightness,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.smallSpacing),
                        Text(
                          habitProvider.error!,
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.getTextSecondaryColor(
                              Theme.of(context).brightness,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTheme.mediumSpacing),
                        ElevatedButton(
                          onPressed: () => habitProvider.loadHabits(),
                          child: const Text('Try Again'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final habits = habitProvider.habits;

              if (habits.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.analytics_rounded,
                          size: 80,
                          color: AppTheme.getTextSecondaryColor(
                            Theme.of(context).brightness,
                          ).withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppTheme.mediumSpacing),
                        Text(
                          'No progress data',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.getTextColor(
                              Theme.of(context).brightness,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppTheme.smallSpacing),
                        Text(
                          'Create some habits to see your progress!',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.getTextSecondaryColor(
                              Theme.of(context).brightness,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // Streak Widget
                    AnimationLimiter(
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: AppTheme.mediumAnimation,
                          childAnimationBuilder:
                              (widget) => SlideAnimation(
                                horizontalOffset: 50.0,
                                child: FadeInAnimation(child: widget),
                              ),
                          children: <Widget>[
                            const StreakWidget(),
                            const SizedBox(height: AppTheme.largeSpacing),
                          ],
                        ),
                      ),
                    ),

                    // Timeframe Tabs
                    AnimationLimiter(
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: AppTheme.mediumAnimation,
                          childAnimationBuilder:
                              (widget) => SlideAnimation(
                                horizontalOffset: 50.0,
                                child: FadeInAnimation(child: widget),
                              ),
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.getSurfaceColor(
                                  Theme.of(context).brightness,
                                ),
                                borderRadius: BorderRadius.circular(
                                  AppTheme.mediumRadius,
                                ),
                              ),
                              child: TabBar(
                                controller: _tabController,
                                indicator: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  borderRadius: BorderRadius.circular(
                                    AppTheme.mediumRadius,
                                  ),
                                ),
                                labelColor: AppTheme.getTextColor(
                                  Theme.of(context).brightness,
                                ),
                                unselectedLabelColor:
                                    AppTheme.getTextSecondaryColor(
                                      Theme.of(context).brightness,
                                    ),
                                tabs: const [
                                  Tab(text: '7 Days'),
                                  Tab(text: '30 Days'),
                                  Tab(text: '90 Days'),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppTheme.largeSpacing),
                          ],
                        ),
                      ),
                    ),

                    // Progress Charts
                    AnimationLimiter(
                      child: Column(
                        children: AnimationConfiguration.toStaggeredList(
                          duration: AppTheme.mediumAnimation,
                          childAnimationBuilder:
                              (widget) => SlideAnimation(
                                horizontalOffset: 50.0,
                                child: FadeInAnimation(child: widget),
                              ),
                          children: <Widget>[
                            SizedBox(
                              height: 400,
                              child: TabBarView(
                                controller: _tabController,
                                children: [
                                  ProgressChart(
                                    habits: habits,
                                    days: 7,
                                    title: 'Last 7 Days',
                                  ),
                                  ProgressChart(
                                    habits: habits,
                                    days: 30,
                                    title: 'Last 30 Days',
                                  ),
                                  ProgressChart(
                                    habits: habits,
                                    days: 90,
                                    title: 'Last 90 Days',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppTheme.largeSpacing),
                          ],
                        ),
                      ),
                    ),

                    // Habit Statistics
                    Column(
                      children: [
                        Text(
                          'Habit Statistics',
                          style: Theme.of(
                            context,
                          ).textTheme.headlineSmall?.copyWith(
                            color: AppTheme.getTextColor(
                              Theme.of(context).brightness,
                            ),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: AppTheme.mediumSpacing),
                        ...habits.map<Widget>((habit) {
                          return Card(
                            margin: const EdgeInsets.only(
                              bottom: AppTheme.mediumSpacing,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(
                                AppTheme.mediumSpacing,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryColor
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            AppTheme.smallRadius,
                                          ),
                                        ),
                                        child: Icon(
                                          _getFrequencyIcon(habit.frequency),
                                          color: AppTheme.primaryColor,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: AppTheme.mediumSpacing,
                                      ),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              habit.name,
                                              style: Theme.of(
                                                context,
                                              ).textTheme.titleLarge?.copyWith(
                                                color: AppTheme.getTextColor(
                                                  Theme.of(context).brightness,
                                                ),
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              _getFrequencyText(
                                                habit.frequency,
                                              ),
                                              style: Theme.of(
                                                context,
                                              ).textTheme.bodyMedium?.copyWith(
                                                color:
                                                    AppTheme.getTextSecondaryColor(
                                                      Theme.of(
                                                        context,
                                                      ).brightness,
                                                    ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      FutureBuilder<int>(
                                        future: context
                                            .read<HabitProvider>()
                                            .getHabitStreak(habit.id!),
                                        builder: (context, snapshot) {
                                          final streak = snapshot.data ?? 0;
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: AppTheme.smallSpacing,
                                              vertical:
                                                  AppTheme.smallSpacing / 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryColor
                                                  .withValues(alpha: 0.1),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    AppTheme.smallRadius,
                                                  ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .local_fire_department_rounded,
                                                  color: AppTheme.primaryColor,
                                                  size: 16,
                                                ),
                                                const SizedBox(
                                                  width:
                                                      AppTheme.smallSpacing / 2,
                                                ),
                                                Text(
                                                  '$streak days',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color:
                                                            AppTheme
                                                                .primaryColor,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ]),
                ),
              );
            },
          ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  IconData _getFrequencyIcon(dynamic frequency) {
    switch (frequency.toString()) {
      case 'HabitFrequency.daily':
        return Icons.today_rounded;
      case 'HabitFrequency.weekly':
        return Icons.date_range_rounded;
      case 'HabitFrequency.monthly':
        return Icons.calendar_month_rounded;
      default:
        return Icons.track_changes_rounded;
    }
  }

  String _getFrequencyText(dynamic frequency) {
    switch (frequency.toString()) {
      case 'HabitFrequency.daily':
        return 'Daily';
      case 'HabitFrequency.weekly':
        return 'Weekly';
      case 'HabitFrequency.monthly':
        return 'Monthly';
      default:
        return 'Unknown';
    }
  }
}
