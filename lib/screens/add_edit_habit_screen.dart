import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../services/log_service.dart';

class AddEditHabitScreen extends StatefulWidget {
  final Habit? habit;

  const AddEditHabitScreen({super.key, this.habit});

  @override
  State<AddEditHabitScreen> createState() => _AddEditHabitScreenState();
}

class _AddEditHabitScreenState extends State<AddEditHabitScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _goalDurationController = TextEditingController();
  final _reminderTimeController = TextEditingController();

  HabitFrequency _selectedFrequency = HabitFrequency.daily;
  TimeOfDay? _selectedReminderTime;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.habit != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final habit = widget.habit!;
    _nameController.text = habit.name;
    _descriptionController.text = habit.description ?? '';
    _goalDurationController.text = habit.goalDuration.toString();
    _selectedFrequency = habit.frequency;

    if (habit.reminderTime != null) {
      final timeParts = habit.reminderTime!.split(':');
      _selectedReminderTime = TimeOfDay(
        hour: int.parse(timeParts[0]),
        minute: int.parse(timeParts[1]),
      );
      _reminderTimeController.text = habit.reminderTime!;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _goalDurationController.dispose();
    _reminderTimeController.dispose();
    super.dispose();
  }

  Future<void> _selectReminderTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedReminderTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedReminderTime = picked;
        _reminderTimeController.text = picked.format(context);
      });
    }
  }

  Future<void> _saveHabit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final now = DateTime.now();
      final habit = Habit(
        id: widget.habit?.id,
        name: _nameController.text.trim(),
        description:
            _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
        frequency: _selectedFrequency,
        goalDuration: int.parse(_goalDurationController.text),
        reminderTime: _selectedReminderTime?.format(context),
        createdAt: widget.habit?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.habit != null) {
        await context.read<HabitProvider>().updateHabit(habit);
        LogService.info('Updated habit: ${habit.name}');
      } else {
        await context.read<HabitProvider>().addHabit(habit);
        LogService.info('Added habit: ${habit.name}');
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.habit != null
                  ? 'Habit updated successfully!'
                  : 'Habit created successfully!',
            ),
            backgroundColor: AppTheme.primaryColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.smallRadius),
            ),
          ),
        );
      }
    } catch (e) {
      LogService.error('Failed to save habit', e);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save habit: ${e.toString()}'),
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
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(
        Theme.of(context).brightness,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(AppTheme.mediumSpacing),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      widget.habit != null ? 'Edit Habit' : 'Add Habit',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  TextButton(
                    onPressed: _isLoading ? null : _saveHabit,
                    child:
                        _isLoading
                            ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primaryColor,
                              ),
                            )
                            : Text(
                              'Save',
                              style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Habit Name
                    Text(
                      'Habit Name',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.smallSpacing),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter habit name',
                        prefixIcon: Icon(Icons.track_changes_rounded),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a habit name';
                        }
                        return null;
                      },
                      textCapitalization: TextCapitalization.words,
                    ),

                    const SizedBox(height: AppTheme.largeSpacing),

                    // Description
                    Text(
                      'Description (Optional)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.smallSpacing),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        hintText: 'Enter habit description',
                        prefixIcon: Icon(Icons.description_rounded),
                      ),
                      maxLines: 3,
                      textCapitalization: TextCapitalization.sentences,
                    ),

                    const SizedBox(height: AppTheme.largeSpacing),

                    // Frequency
                    Text(
                      'Frequency',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.smallSpacing),
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.getSurfaceColor(
                          Theme.of(context).brightness,
                        ),
                        borderRadius: BorderRadius.circular(
                          AppTheme.smallRadius,
                        ),
                      ),
                      child: Column(
                        children:
                            HabitFrequency.values.map((frequency) {
                              return RadioListTile<HabitFrequency>(
                                title: Text(
                                  _getFrequencyText(frequency),
                                  style: TextStyle(
                                    color: AppTheme.getTextColor(
                                      Theme.of(context).brightness,
                                    ),
                                  ),
                                ),
                                subtitle: Text(
                                  _getFrequencyDescription(frequency),
                                  style: TextStyle(
                                    color: AppTheme.getTextSecondaryColor(
                                      Theme.of(context).brightness,
                                    ),
                                  ),
                                ),
                                value: frequency,
                                groupValue: _selectedFrequency,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedFrequency = value!;
                                  });
                                },
                                activeColor: AppTheme.primaryColor,
                              );
                            }).toList(),
                      ),
                    ),

                    const SizedBox(height: AppTheme.largeSpacing),

                    // Goal Duration
                    Text(
                      'Goal Duration (Days)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.smallSpacing),
                    TextFormField(
                      controller: _goalDurationController,
                      decoration: const InputDecoration(
                        hintText: 'Enter goal duration in days',
                        prefixIcon: Icon(Icons.flag_rounded),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter goal duration';
                        }
                        final duration = int.tryParse(value);
                        if (duration == null || duration <= 0) {
                          return 'Please enter a valid duration';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: AppTheme.largeSpacing),

                    // Reminder Time
                    Text(
                      'Reminder Time (Optional)',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppTheme.getTextColor(
                          Theme.of(context).brightness,
                        ),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: AppTheme.smallSpacing),
                    InkWell(
                      onTap: _selectReminderTime,
                      child: Container(
                        padding: const EdgeInsets.all(AppTheme.mediumSpacing),
                        decoration: BoxDecoration(
                          color: AppTheme.getSurfaceColor(
                            Theme.of(context).brightness,
                          ),
                          borderRadius: BorderRadius.circular(
                            AppTheme.smallRadius,
                          ),
                          border: Border.all(
                            color: AppTheme.getTextSecondaryColor(
                              Theme.of(context).brightness,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.notifications_rounded,
                              color: AppTheme.primaryColor,
                            ),
                            const SizedBox(width: AppTheme.mediumSpacing),
                            Expanded(
                              child: Text(
                                _selectedReminderTime != null
                                    ? _reminderTimeController.text
                                    : 'Select reminder time',
                                style: TextStyle(
                                  color:
                                      _selectedReminderTime != null
                                          ? AppTheme.getTextColor(
                                            Theme.of(context).brightness,
                                          )
                                          : AppTheme.getTextSecondaryColor(
                                            Theme.of(context).brightness,
                                          ),
                                ),
                              ),
                            ),
                            if (_selectedReminderTime != null)
                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedReminderTime = null;
                                    _reminderTimeController.clear();
                                  });
                                },
                                icon: Icon(
                                  Icons.clear_rounded,
                                  color: AppTheme.getTextSecondaryColor(
                                    Theme.of(context).brightness,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: AppTheme.extraLargeSpacing),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveHabit,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.mediumSpacing,
                          ),
                        ),
                        child:
                            _isLoading
                                ? CircularProgressIndicator(
                                  color: AppTheme.getTextColor(
                                    Theme.of(context).brightness,
                                  ),
                                )
                                : Text(
                                  widget.habit != null
                                      ? 'Update Habit'
                                      : 'Create Habit',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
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

  String _getFrequencyDescription(HabitFrequency frequency) {
    switch (frequency) {
      case HabitFrequency.daily:
        return 'Every day';
      case HabitFrequency.weekly:
        return 'Once a week';
      case HabitFrequency.monthly:
        return 'Once a month';
    }
  }
}
