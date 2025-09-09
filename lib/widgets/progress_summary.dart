import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';

class ProgressSummary extends StatelessWidget {
  const ProgressSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (context, habitProvider, child) {
        final todayHabits = habitProvider.todayHabits;

        return Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.getSurfaceColor(Theme.of(context).brightness),
                  AppTheme.mutedNavyColor,
                ],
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
                        color: AppTheme.primaryColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(
                          AppTheme.smallRadius,
                        ),
                      ),
                      child: const Icon(
                        Icons.trending_up_rounded,
                        color: AppTheme.primaryColor,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppTheme.mediumSpacing),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Today\'s Progress',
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
                            'Keep up the great work!',
                            style: Theme.of(
                              context,
                            ).textTheme.bodyMedium?.copyWith(
                              color: AppTheme.getTextSecondaryColor(
                                Theme.of(context).brightness,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTheme.mediumSpacing),
                FutureBuilder<int>(
                  future: _getCompletedCount(habitProvider),
                  builder: (context, snapshot) {
                    final completed = snapshot.data ?? 0;
                    final total = todayHabits.length;
                    final percentage = total > 0 ? (completed / total) : 0.0;

                    return Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '$completed of $total completed',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(
                                color: AppTheme.getTextColor(
                                  Theme.of(context).brightness,
                                ),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${(percentage * 100).toInt()}%',
                              style: Theme.of(
                                context,
                              ).textTheme.titleMedium?.copyWith(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppTheme.smallSpacing),
                        LinearProgressIndicator(
                          value: percentage,
                          backgroundColor: AppTheme.getTextSecondaryColor(
                            Theme.of(context).brightness,
                          ).withValues(alpha: 0.2),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            percentage == 1.0
                                ? Colors.green
                                : AppTheme.primaryColor,
                          ),
                          minHeight: 8,
                        ),
                        if (percentage == 1.0) ...[
                          const SizedBox(height: AppTheme.smallSpacing),
                          Row(
                            children: [
                              const Icon(
                                Icons.celebration_rounded,
                                color: Colors.green,
                                size: 20,
                              ),
                              const SizedBox(width: AppTheme.smallSpacing / 2),
                              Text(
                                'All habits completed! 🎉',
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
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

  Future<int> _getCompletedCount(HabitProvider habitProvider) async {
    int completed = 0;
    for (final habit in habitProvider.todayHabits) {
      if (await habitProvider.isHabitCompletedToday(habit.id!)) {
        completed++;
      }
    }
    return completed;
  }
}
