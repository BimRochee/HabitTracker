import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/habit_list_item.dart';
import 'add_edit_habit_screen.dart';

class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen>
    with TickerProviderStateMixin {
  late AnimationController _fabController;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      duration: AppTheme.mediumAnimation,
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HabitProvider>().loadHabits();
    });
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  Future<void> _refreshHabits() async {
    await context.read<HabitProvider>().loadHabits();
  }

  void _navigateToAddHabit() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                const AddEditHabitScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeInOut),
            ),
            child: child,
          );
        },
        transitionDuration: AppTheme.mediumAnimation,
      ),
    );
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
                    'All Habits',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.getTextColor(
                        Theme.of(context).brightness,
                      ),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _refreshHabits,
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
                          Icons.list_alt_rounded,
                          size: 80,
                          color: AppTheme.getTextSecondaryColor(
                            Theme.of(context).brightness,
                          ).withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: AppTheme.mediumSpacing),
                        Text(
                          'No habits yet',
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
                          'Create your first habit to start tracking!',
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.getTextSecondaryColor(
                              Theme.of(context).brightness,
                            ),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: AppTheme.largeSpacing),
                        ElevatedButton.icon(
                          onPressed: _navigateToAddHabit,
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Create Habit'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                sliver: AnimationLimiter(
                  child: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final habit = habits[index];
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
                              child: HabitListItem(habit: habit),
                            ),
                          ),
                        ),
                      );
                    }, childCount: habits.length),
                  ),
                ),
              );
            },
          ),

          // Bottom padding
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabController,
        builder: (context, child) {
          return Transform.scale(
            scale: 1.0 + (_fabController.value * 0.1),
            child: FloatingActionButton.extended(
              onPressed: () {
                _fabController.forward().then((_) {
                  _fabController.reverse();
                });
                _navigateToAddHabit();
              },
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: AppTheme.getTextColor(
                Theme.of(context).brightness,
              ),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add Habit'),
              elevation: 6,
            ),
          );
        },
      ),
    );
  }
}
