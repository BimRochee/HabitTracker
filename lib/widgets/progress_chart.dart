import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';

class ProgressChart extends StatefulWidget {
  final List<Habit> habits;
  final int days;
  final String title;

  const ProgressChart({
    super.key,
    required this.habits,
    required this.days,
    required this.title,
  });

  @override
  State<ProgressChart> createState() => _ProgressChartState();
}

class _ProgressChartState extends State<ProgressChart>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppTheme.longAnimation,
      vsync: this,
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                    color: AppTheme.chartAccentColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppTheme.smallRadius),
                  ),
                  child: const Icon(
                    Icons.bar_chart_rounded,
                    color: AppTheme.chartAccentColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppTheme.mediumSpacing),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.getTextColor(
                            Theme.of(context).brightness,
                          ),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Completion rate over time',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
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
            const SizedBox(height: AppTheme.largeSpacing),
            SizedBox(
              height: 200,
              child: AnimatedBuilder(
                animation: _animation,
                builder: (context, child) {
                  return FutureBuilder<List<Map<String, dynamic>>>(
                    future: _getChartData(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.primaryColor,
                          ),
                        );
                      }

                      if (snapshot.hasError || !snapshot.hasData) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline_rounded,
                                color: AppTheme.getTextSecondaryColor(
                                  Theme.of(context).brightness,
                                ),
                                size: 48,
                              ),
                              const SizedBox(height: AppTheme.smallSpacing),
                              Text(
                                'No data available',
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
                        );
                      }

                      final data = snapshot.data!;
                      if (data.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.analytics_rounded,
                                color: AppTheme.getTextSecondaryColor(
                                  Theme.of(context).brightness,
                                ),
                                size: 48,
                              ),
                              const SizedBox(height: AppTheme.smallSpacing),
                              Text(
                                'Start completing habits to see progress!',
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
                        );
                      }

                      return BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceAround,
                          maxY: 100,
                          barTouchData: BarTouchData(
                            enabled: true,
                            touchTooltipData: BarTouchTooltipData(
                              tooltipRoundedRadius: AppTheme.smallRadius,
                              getTooltipItem: (
                                group,
                                groupIndex,
                                rod,
                                rodIndex,
                              ) {
                                return BarTooltipItem(
                                  '${rod.toY.toInt()}%',
                                  TextStyle(
                                    color: AppTheme.getTextColor(
                                      Theme.of(context).brightness,
                                    ),
                                    fontWeight: FontWeight.bold,
                                  ),
                                );
                              },
                            ),
                          ),
                          titlesData: FlTitlesData(
                            show: true,
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  if (value.toInt() >= data.length) {
                                    return const SizedBox();
                                  }
                                  final date = DateTime.parse(
                                    data[value.toInt()]['date'],
                                  );
                                  return Text(
                                    '${date.day}/${date.month}',
                                    style: TextStyle(
                                      color: AppTheme.getTextSecondaryColor(
                                        Theme.of(context).brightness,
                                      ),
                                      fontSize: 12,
                                    ),
                                  );
                                },
                                reservedSize: 30,
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 40,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '${value.toInt()}%',
                                    style: TextStyle(
                                      color: AppTheme.getTextSecondaryColor(
                                        Theme.of(context).brightness,
                                      ),
                                      fontSize: 12,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          barGroups:
                              data.asMap().entries.map((entry) {
                                final index = entry.key;
                                final item = entry.value;
                                final completionRate =
                                    (item['completions'] /
                                        widget.habits.length *
                                        100) *
                                    _animation.value;

                                return BarChartGroupData(
                                  x: index,
                                  barRods: [
                                    BarChartRodData(
                                      toY: completionRate,
                                      color: _getBarColor(completionRate),
                                      width: 20,
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(4),
                                        topRight: Radius.circular(4),
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _getChartData() async {
    if (widget.habits.isEmpty) return [];

    // Get data for the first habit as a sample
    // In a real app, you might want to aggregate data from all habits
    final habit = widget.habits.first;
    return await context.read<HabitProvider>().getHabitProgress(
      habit.id!,
      widget.days,
    );
  }

  Color _getBarColor(double value) {
    if (value >= 80) {
      return Colors.green;
    } else if (value >= 60) {
      return AppTheme.primaryColor;
    } else if (value >= 40) {
      return AppTheme.chartAccentColor;
    } else {
      return Colors.orange;
    }
  }
}
