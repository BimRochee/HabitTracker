import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/habit_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/habit_card.dart';
import '../widgets/streak_widget.dart';
import '../widgets/progress_summary.dart';
import 'add_edit_habit_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with TickerProviderStateMixin {
  late AnimationController _refreshController;

  @override
  void initState() {
    super.initState();
    _refreshController = AnimationController(
      duration: AppTheme.mediumAnimation,
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().loadHabits();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _refreshHabits() async {
    _refreshController.forward().then((_) {
      _refreshController.reset();
    });
    await context.read<HabitProvider>().loadHabits();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Scaffold(
          backgroundColor: AppTheme.getBackgroundColor(
            themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
          ),
          body: RefreshIndicator(
            onRefresh: _refreshHabits,
            color: AppTheme.primaryColor,
            backgroundColor: AppTheme.getSurfaceColor(
              themeProvider.isDarkMode ? Brightness.dark : Brightness.light,
            ),
            child: CustomScrollView(
              slivers: [
                // Header
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                    child: Row(children: [const Spacer()]),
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
                                  themeProvider.isDarkMode
                                      ? Brightness.dark
                                      : Brightness.light,
                                ),
                              ),
                              const SizedBox(height: AppTheme.mediumSpacing),
                              Text(
                                'Something went wrong',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.getTextColor(
                                    themeProvider.isDarkMode
                                        ? Brightness.dark
                                        : Brightness.light,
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
                                    themeProvider.isDarkMode
                                        ? Brightness.dark
                                        : Brightness.light,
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

                    final todayHabits = habitProvider.todayHabits;

                    if (todayHabits.isEmpty) {
                      return SliverFillRemaining(
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.track_changes_rounded,
                                size: 80,
                                color: AppTheme.getTextSecondaryColor(
                                  themeProvider.isDarkMode
                                      ? Brightness.dark
                                      : Brightness.light,
                                ).withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: AppTheme.mediumSpacing),
                              Text(
                                'No habits for today',
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall?.copyWith(
                                  color: AppTheme.getTextColor(
                                    themeProvider.isDarkMode
                                        ? Brightness.dark
                                        : Brightness.light,
                                  ),
                                ),
                              ),
                              const SizedBox(height: AppTheme.smallSpacing),
                              Text(
                                'Add your first habit to get started!',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.getTextSecondaryColor(
                                    themeProvider.isDarkMode
                                        ? Brightness.dark
                                        : Brightness.light,
                                  ),
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppTheme.largeSpacing),
                              ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.of(context).push(
                                    PageRouteBuilder(
                                      pageBuilder:
                                          (
                                            context,
                                            animation,
                                            secondaryAnimation,
                                          ) => const AddEditHabitScreen(),
                                      transitionsBuilder: (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                        child,
                                      ) {
                                        return SlideTransition(
                                          position: Tween<Offset>(
                                            begin: const Offset(1.0, 0.0),
                                            end: Offset.zero,
                                          ).animate(
                                            CurvedAnimation(
                                              parent: animation,
                                              curve: Curves.easeInOut,
                                            ),
                                          ),
                                          child: child,
                                        );
                                      },
                                      transitionDuration:
                                          AppTheme.mediumAnimation,
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add_rounded),
                                label: const Text('Add Habit'),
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
                          // Progress Summary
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
                                  const ProgressSummary(),
                                  const SizedBox(height: AppTheme.largeSpacing),
                                  const StreakWidget(),
                                  const SizedBox(height: AppTheme.largeSpacing),
                                ],
                              ),
                            ),
                          ),

                          // Today's Habits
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
                                  Row(
                                    children: [
                                      Text(
                                        'Today\'s Habits',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.headlineSmall?.copyWith(
                                          color: AppTheme.getTextColor(
                                            themeProvider.isDarkMode
                                                ? Brightness.dark
                                                : Brightness.light,
                                          ),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${todayHabits.length} habits',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodyMedium?.copyWith(
                                          color: AppTheme.getTextSecondaryColor(
                                            themeProvider.isDarkMode
                                                ? Brightness.dark
                                                : Brightness.light,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: AppTheme.mediumSpacing,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ]),
                      ),
                    );
                  },
                ),

                // Habits List
                Consumer<HabitProvider>(
                  builder: (context, habitProvider, child) {
                    if (habitProvider.isLoading ||
                        habitProvider.todayHabits.isEmpty) {
                      return const SliverToBoxAdapter(child: SizedBox.shrink());
                    }

                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTheme.mediumSpacing,
                      ),
                      sliver: AnimationLimiter(
                        child: SliverList(
                          delegate: SliverChildBuilderDelegate((
                            context,
                            index,
                          ) {
                            final habit = habitProvider.todayHabits[index];
                            return AnimationConfiguration.staggeredList(
                              position: index,
                              duration: AppTheme.mediumAnimation,
                              child: SlideAnimation(
                                horizontalOffset: 50.0,
                                child: FadeInAnimation(
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: AppTheme.mediumSpacing,
                                    ),
                                    child: HabitCard(habit: habit),
                                  ),
                                ),
                              ),
                            );
                          }, childCount: habitProvider.todayHabits.length),
                        ),
                      ),
                    );
                  },
                ),

                // Bottom padding
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
        );
      },
    );
  }
}
