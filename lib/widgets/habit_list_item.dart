import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../screens/add_edit_habit_screen.dart';

class HabitListItem extends StatefulWidget {
  final Habit habit;

  const HabitListItem({super.key, required this.habit});

  @override
  State<HabitListItem> createState() => _HabitListItemState();
}

class _HabitListItemState extends State<HabitListItem>
    with TickerProviderStateMixin {
  late AnimationController _deleteController;
  late Animation<double> _deleteAnimation;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _deleteController = AnimationController(
      duration: AppTheme.mediumAnimation,
      vsync: this,
    );
    _deleteAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _deleteController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _deleteController.dispose();
    super.dispose();
  }

  Future<void> _deleteHabit() async {
    if (_isDeleting) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await _deleteController.forward();
      if (!mounted) return;
      await context.read<HabitProvider>().deleteHabit(widget.habit.id!);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${widget.habit.name} deleted'),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.smallRadius),
            ),
            action: SnackBarAction(
              label: 'Undo',
              textColor: AppTheme.getTextColor(Theme.of(context).brightness),
              onPressed: () {
                // Re-add the deleted habit
                context.read<HabitProvider>().addHabit(widget.habit);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to delete habit: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.smallRadius),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  void _editHabit() {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder:
            (context, animation, secondaryAnimation) =>
                AddEditHabitScreen(habit: widget.habit),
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
    return AnimatedBuilder(
      animation: _deleteAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _deleteAnimation.value,
          child: Opacity(
            opacity: _deleteAnimation.value,
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
              ),
              child: InkWell(
                onTap: _editHabit,
                borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                  child: Row(
                    children: [
                      // Habit Icon
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                            AppTheme.smallRadius,
                          ),
                        ),
                        child: Icon(
                          _getFrequencyIcon(widget.habit.frequency),
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                      ),

                      const SizedBox(width: AppTheme.mediumSpacing),

                      // Habit Info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.habit.name,
                              style: Theme.of(
                                context,
                              ).textTheme.titleLarge?.copyWith(
                                color: AppTheme.getTextColor(
                                  Theme.of(context).brightness,
                                ),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (widget.habit.description != null) ...[
                              const SizedBox(height: AppTheme.smallSpacing / 2),
                              Text(
                                widget.habit.description!,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.getTextSecondaryColor(
                                    Theme.of(context).brightness,
                                  ),
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: AppTheme.smallSpacing),
                            Row(
                              children: [
                                Icon(
                                  _getFrequencyIcon(widget.habit.frequency),
                                  size: 16,
                                  color: AppTheme.getTextSecondaryColor(
                                    Theme.of(context).brightness,
                                  ),
                                ),
                                const SizedBox(
                                  width: AppTheme.smallSpacing / 2,
                                ),
                                Text(
                                  _getFrequencyText(widget.habit.frequency),
                                  style: Theme.of(
                                    context,
                                  ).textTheme.bodySmall?.copyWith(
                                    color: AppTheme.getTextSecondaryColor(
                                      Theme.of(context).brightness,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppTheme.mediumSpacing),
                                if (widget.habit.reminderTime != null) ...[
                                  Icon(
                                    Icons.notifications_rounded,
                                    size: 16,
                                    color: AppTheme.getTextSecondaryColor(
                                      Theme.of(context).brightness,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: AppTheme.smallSpacing / 2,
                                  ),
                                  Text(
                                    widget.habit.reminderTime!,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall?.copyWith(
                                      color: AppTheme.getTextSecondaryColor(
                                        Theme.of(context).brightness,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Actions
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Edit button
                          IconButton(
                            onPressed: _editHabit,
                            icon: const Icon(
                              Icons.edit_rounded,
                              color: AppTheme.primaryColor,
                            ),
                            tooltip: 'Edit habit',
                          ),

                          // Delete button
                          IconButton(
                            onPressed: _isDeleting ? null : _deleteHabit,
                            icon:
                                _isDeleting
                                    ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.red,
                                      ),
                                    )
                                    : const Icon(
                                      Icons.delete_rounded,
                                      color: Colors.red,
                                    ),
                            tooltip: 'Delete habit',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _getFrequencyIcon(HabitFrequency frequency) {
    switch (frequency) {
      case HabitFrequency.daily:
        return Icons.today_rounded;
      case HabitFrequency.weekly:
        return Icons.date_range_rounded;
      case HabitFrequency.monthly:
        return Icons.calendar_month_rounded;
    }
  }

  String _getFrequencyText(HabitFrequency frequency) {
    switch (frequency) {
      case HabitFrequency.daily:
        return 'Daily';
      case HabitFrequency.weekly:
        return 'Weekly';
      case HabitFrequency.monthly:
        return 'Monthly';
    }
  }
}
