import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../screens/add_edit_habit_screen.dart';

class HabitCard extends StatefulWidget {
  final Habit habit;

  const HabitCard({super.key, required this.habit});

  @override
  State<HabitCard> createState() => _HabitCardState();
}

class _HabitCardState extends State<HabitCard> with TickerProviderStateMixin {
  late AnimationController _checkController;
  late AnimationController _pulseController;
  late Animation<double> _checkAnimation;
  late Animation<double> _pulseAnimation;
  bool _isCompleted = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkController = AnimationController(
      duration: AppTheme.shortAnimation,
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _checkAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.elasticOut),
    );

    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _loadCompletionStatus();
  }

  @override
  void dispose() {
    _checkController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadCompletionStatus() async {
    final isCompleted = await context
        .read<HabitProvider>()
        .isHabitCompletedToday(widget.habit.id!);
    if (mounted) {
      setState(() {
        _isCompleted = isCompleted;
      });
    }
  }

  Future<void> _toggleCompletion() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newStatus = !_isCompleted;
      await context.read<HabitProvider>().toggleHabitCompletion(
        widget.habit.id!,
        newStatus,
      );

      if (mounted) {
        setState(() {
          _isCompleted = newStatus;
        });

        if (newStatus) {
          _checkController.forward();
          _pulseController.repeat(reverse: true);

          // Show success feedback
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Great job! ${widget.habit.name} completed! 🎉'),
              backgroundColor: AppTheme.primaryColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.smallRadius),
              ),
            ),
          );
        } else {
          _checkController.reverse();
          _pulseController.stop();
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update habit: ${e.toString()}'),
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
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _isCompleted ? _pulseAnimation.value : 1.0,
          child: Card(
            elevation: _isCompleted ? 8 : 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                gradient:
                    _isCompleted
                        ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppTheme.primaryColor,
                            AppTheme.secondaryColor,
                          ],
                        )
                        : null,
                color:
                    _isCompleted
                        ? null
                        : AppTheme.getSurfaceColor(
                          Theme.of(context).brightness,
                        ),
              ),
              child: InkWell(
                onTap: _toggleCompletion,
                onLongPress: () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder:
                          (context, animation, secondaryAnimation) =>
                              AddEditHabitScreen(habit: widget.habit),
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
                      transitionDuration: AppTheme.mediumAnimation,
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                  child: Row(
                    children: [
                      // Checkbox
                      AnimatedBuilder(
                        animation: _checkAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: 1.0 + (_checkAnimation.value * 0.2),
                            child: Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      _isCompleted
                                          ? AppTheme.getTextColor(
                                            Theme.of(context).brightness,
                                          )
                                          : AppTheme.primaryColor,
                                  width: 2,
                                ),
                                color:
                                    _isCompleted
                                        ? AppTheme.getTextColor(
                                          Theme.of(context).brightness,
                                        )
                                        : Colors.transparent,
                              ),
                              child:
                                  _isCompleted
                                      ? Icon(
                                        Icons.check_rounded,
                                        size: 16,
                                        color: AppTheme.primaryColor,
                                      )
                                      : null,
                            ),
                          );
                        },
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
                                color:
                                    _isCompleted
                                        ? AppTheme.getTextColor(
                                          Theme.of(context).brightness,
                                        )
                                        : AppTheme.getTextColor(
                                          Theme.of(context).brightness,
                                        ),
                                fontWeight: FontWeight.bold,
                                decoration:
                                    _isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                              ),
                            ),
                            if (widget.habit.description != null) ...[
                              const SizedBox(height: AppTheme.smallSpacing / 2),
                              Text(
                                widget.habit.description!,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  color:
                                      _isCompleted
                                          ? AppTheme.getTextColor(
                                            Theme.of(context).brightness,
                                          ).withValues(alpha: 0.8)
                                          : AppTheme.getTextSecondaryColor(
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
                                  color:
                                      _isCompleted
                                          ? AppTheme.getTextColor(
                                            Theme.of(context).brightness,
                                          ).withValues(alpha: 0.7)
                                          : AppTheme.getTextSecondaryColor(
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
                                    color:
                                        _isCompleted
                                            ? AppTheme.getTextColor(
                                              Theme.of(context).brightness,
                                            ).withValues(alpha: 0.7)
                                            : AppTheme.getTextSecondaryColor(
                                              Theme.of(context).brightness,
                                            ),
                                  ),
                                ),
                                const Spacer(),
                                if (widget.habit.reminderTime != null) ...[
                                  Icon(
                                    Icons.notifications_rounded,
                                    size: 16,
                                    color:
                                        _isCompleted
                                            ? AppTheme.getTextColor(
                                              Theme.of(context).brightness,
                                            ).withValues(alpha: 0.7)
                                            : AppTheme.getTextSecondaryColor(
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
                                      color:
                                          _isCompleted
                                              ? AppTheme.getTextColor(
                                                Theme.of(context).brightness,
                                              ).withValues(alpha: 0.7)
                                              : AppTheme.getTextSecondaryColor(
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

                      // Loading indicator
                      if (_isLoading)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppTheme.primaryColor,
                          ),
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
