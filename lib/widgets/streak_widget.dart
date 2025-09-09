import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';

class StreakWidget extends StatelessWidget {
  const StreakWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, habitProvider, child) {
        return Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppTheme.chartAccentColor, AppTheme.primaryColor],
              ),
            ),
            padding: const EdgeInsets.all(AppTheme.mediumSpacing),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppTheme.smallSpacing),
                      decoration: BoxDecoration(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(
                          AppTheme.smallRadius,
                        ),
                      ),
                      child: Icon(
                        Icons.local_fire_department_rounded,
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppTheme.mediumSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Current Streak',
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
                            'Your longest running streak',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.getTextColor(
                                Theme.of(context).brightness,
                              ).withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.mediumSpacing),
                FutureBuilder<int>(
                  future: _getLongestStreak(habitProvider),
                  builder: (context, snapshot) {
                    final longestStreak = snapshot.data ?? 0;

                    return Row(
                      children: [
                        Text(
                          '$longestStreak',
                          style: Theme.of(
                            context,
                          ).textTheme.displayLarge?.copyWith(
                            color: AppTheme.getTextColor(
                              Theme.of(context).brightness,
                            ),
                            fontWeight: FontWeight.bold,
                            fontSize: 48,
                          ),
                        ),
                        const SizedBox(width: AppTheme.smallSpacing),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'days',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(
                                color: AppTheme.getTextColor(
                                  Theme.of(context).brightness,
                                ).withValues(alpha: 0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (longestStreak > 0) ...[
                              Text(
                                _getStreakMessage(longestStreak),
                                style: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.copyWith(
                                  color: AppTheme.getTextColor(
                                    Theme.of(context).brightness,
                                  ).withValues(alpha: 0.7),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const Spacer(),
                        if (longestStreak > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppTheme.smallSpacing,
                              vertical: AppTheme.smallSpacing / 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.getTextColor(
                                Theme.of(context).brightness,
                              ).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(
                                AppTheme.smallRadius,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.emoji_events_rounded,
                                  color: AppTheme.getTextColor(
                                    Theme.of(context).brightness,
                                  ),
                                  size: 16,
                                ),
                                const SizedBox(
                                  width: AppTheme.smallSpacing / 2,
                                ),
                                Text(
                                  _getStreakLevel(longestStreak),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.getTextColor(
                                      Theme.of(context).brightness,
                                    ),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<int> _getLongestStreak(HabitProvider habitProvider) async {
    int longestStreak = 0;
    for (final habit in habitProvider.habits) {
      final streak = await habitProvider.getHabitStreak(habit.id!);
      if (streak > longestStreak) {
        longestStreak = streak;
      }
    }
    return longestStreak;
  }

  String _getStreakMessage(int streak) {
    if (streak >= 30) {
      return 'Incredible!';
    } else if (streak >= 14) {
      return 'Amazing!';
    } else if (streak >= 7) {
      return 'Great job!';
    } else if (streak >= 3) {
      return 'Keep it up!';
    } else {
      return 'Getting started!';
    }
  }

  String _getStreakLevel(int streak) {
    if (streak >= 30) {
      return 'Master';
    } else if (streak >= 14) {
      return 'Expert';
    } else if (streak >= 7) {
      return 'Advanced';
    } else if (streak >= 3) {
      return 'Intermediate';
    } else {
      return 'Beginner';
    }
  }
}
