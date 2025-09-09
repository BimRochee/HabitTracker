import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/database_helper.dart';
import '../services/notification_service.dart';
import '../services/log_service.dart';

class HabitProvider with ChangeNotifier {
  final DatabaseHelper _databaseHelper = DatabaseHelper();

  List<Habit> _habits = [];
  List<HabitCompletion> _todayCompletions = [];
  bool _isLoading = false;
  String? _error;

  List<Habit> get habits => _habits;
  List<HabitCompletion> get todayCompletions => _todayCompletions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Get habits for today
  List<Habit> get todayHabits {
    final today = DateTime.now();
    return _habits.where((habit) {
      switch (habit.frequency) {
        case HabitFrequency.daily:
          return true;
        case HabitFrequency.weekly:
          return today.weekday == 1; // Monday
        case HabitFrequency.monthly:
          return today.day == 1; // First day of month
      }
    }).toList();
  }

  Future<void> loadHabits() async {
    try {
      _setLoading(true);
      _clearError();

      _habits = await _databaseHelper.getAllHabits();
      await _loadTodayCompletions();

      LogService.info('Loaded ${_habits.length} habits');
      notifyListeners();
    } catch (e) {
      _setError('Failed to load habits: ${e.toString()}');
      LogService.error('Failed to load habits', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadTodayCompletions() async {
    try {
      final today = DateTime.now();
      final newCompletions = <HabitCompletion>[];

      for (final habit in todayHabits) {
        final completions = await _databaseHelper.getHabitCompletions(
          habit.id!,
          today,
        );
        newCompletions.addAll(completions);
      }

      _todayCompletions = newCompletions;
    } catch (e) {
      LogService.error('Failed to load today completions', e);
    }
  }

  Future<void> addHabit(Habit habit) async {
    try {
      _setLoading(true);
      _clearError();

      final id = await _databaseHelper.insertHabit(habit);
      final newHabit = habit.copyWith(id: id);
      _habits.insert(0, newHabit);

      // Schedule notification if reminder time is set
      if (habit.reminderTime != null) {
        await NotificationService.scheduleHabitReminder(
          habitId: id,
          habitName: habit.name,
          reminderTime: habit.reminderTime!,
        );
      }

      LogService.info('Added habit: ${habit.name}');
      notifyListeners();
    } catch (e) {
      _setError('Failed to add habit: ${e.toString()}');
      LogService.error('Failed to add habit', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateHabit(Habit habit) async {
    try {
      _setLoading(true);
      _clearError();

      await _databaseHelper.updateHabit(habit);
      final index = _habits.indexWhere((h) => h.id == habit.id);
      if (index != -1) {
        _habits[index] = habit;
      }

      // Update notification
      if (habit.reminderTime != null) {
        await NotificationService.scheduleHabitReminder(
          habitId: habit.id!,
          habitName: habit.name,
          reminderTime: habit.reminderTime!,
        );
      } else {
        await NotificationService.cancelHabitReminder(habit.id!);
      }

      LogService.info('Updated habit: ${habit.name}');
      notifyListeners();
    } catch (e) {
      _setError('Failed to update habit: ${e.toString()}');
      LogService.error('Failed to update habit', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteHabit(int habitId) async {
    try {
      _setLoading(true);
      _clearError();

      await _databaseHelper.deleteHabit(habitId);
      _habits.removeWhere((habit) => habit.id == habitId);

      // Cancel notification
      await NotificationService.cancelHabitReminder(habitId);

      LogService.info('Deleted habit with ID: $habitId');
      notifyListeners();
    } catch (e) {
      _setError('Failed to delete habit: ${e.toString()}');
      LogService.error('Failed to delete habit', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleHabitCompletion(int habitId, bool isCompleted) async {
    try {
      final today = DateTime.now();
      final completion = HabitCompletion(
        habitId: habitId,
        completedAt: today,
        isCompleted: isCompleted,
      );

      await _databaseHelper.insertHabitCompletion(completion);
      await _loadTodayCompletions();

      LogService.info('Toggled habit completion: $habitId = $isCompleted');
      notifyListeners();
    } catch (e) {
      _setError('Failed to toggle habit completion: ${e.toString()}');
      LogService.error('Failed to toggle habit completion', e);
    }
  }

  Future<bool> isHabitCompletedToday(int habitId) async {
    try {
      return await _databaseHelper.isHabitCompletedToday(habitId);
    } catch (e) {
      LogService.error('Failed to check habit completion', e);
      return false;
    }
  }

  Future<int> getHabitStreak(int habitId) async {
    try {
      return await _databaseHelper.getHabitStreak(habitId);
    } catch (e) {
      LogService.error('Failed to get habit streak', e);
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> getHabitProgress(
    int habitId,
    int days,
  ) async {
    try {
      return await _databaseHelper.getHabitProgress(habitId, days);
    } catch (e) {
      LogService.error('Failed to get habit progress', e);
      return [];
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
