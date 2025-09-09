import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/habit.dart';
import 'log_service.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'habits.db');
      LogService.info('Initializing database at: $path');

      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e) {
      LogService.error('Failed to initialize database', e);
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    try {
      LogService.info('Creating database tables');

      // Create habits table
      await db.execute('''
        CREATE TABLE habits(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT,
          frequency TEXT NOT NULL,
          goalDuration INTEGER NOT NULL,
          reminderTime TEXT,
          createdAt TEXT NOT NULL,
          updatedAt TEXT NOT NULL
        )
      ''');

      // Create habit_completions table
      await db.execute('''
        CREATE TABLE habit_completions(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          habitId INTEGER NOT NULL,
          completedAt TEXT NOT NULL,
          isCompleted INTEGER NOT NULL,
          FOREIGN KEY (habitId) REFERENCES habits (id) ON DELETE CASCADE
        )
      ''');

      // Create indexes for better performance
      await db.execute(
        'CREATE INDEX idx_habit_completions_habit_id ON habit_completions(habitId)',
      );
      await db.execute(
        'CREATE INDEX idx_habit_completions_date ON habit_completions(completedAt)',
      );

      LogService.info('Database tables created successfully');
    } catch (e) {
      LogService.error('Failed to create database tables', e);
      rethrow;
    }
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    LogService.info(
      'Upgrading database from version $oldVersion to $newVersion',
    );
    // Handle database upgrades here
  }

  // Habit CRUD operations
  Future<int> insertHabit(Habit habit) async {
    try {
      final db = await database;
      final id = await db.insert('habits', habit.toMap());
      LogService.info('Habit inserted with ID: $id');
      return id;
    } catch (e) {
      LogService.error('Failed to insert habit', e);
      rethrow;
    }
  }

  Future<List<Habit>> getAllHabits() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'habits',
        orderBy: 'createdAt DESC',
      );
      LogService.info('Retrieved ${maps.length} habits');
      return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
    } catch (e) {
      LogService.error('Failed to get all habits', e);
      rethrow;
    }
  }

  Future<Habit?> getHabit(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'habits',
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        LogService.info('Retrieved habit with ID: $id');
        return Habit.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      LogService.error('Failed to get habit with ID: $id', e);
      rethrow;
    }
  }

  Future<int> updateHabit(Habit habit) async {
    try {
      final db = await database;
      final result = await db.update(
        'habits',
        habit.toMap(),
        where: 'id = ?',
        whereArgs: [habit.id],
      );
      LogService.info('Updated habit with ID: ${habit.id}');
      return result;
    } catch (e) {
      LogService.error('Failed to update habit with ID: ${habit.id}', e);
      rethrow;
    }
  }

  Future<int> deleteHabit(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'habits',
        where: 'id = ?',
        whereArgs: [id],
      );
      LogService.info('Deleted habit with ID: $id');
      return result;
    } catch (e) {
      LogService.error('Failed to delete habit with ID: $id', e);
      rethrow;
    }
  }

  // Habit completion operations
  Future<int> insertHabitCompletion(HabitCompletion completion) async {
    try {
      final db = await database;
      final id = await db.insert('habit_completions', completion.toMap());
      LogService.info('Habit completion inserted with ID: $id');
      return id;
    } catch (e) {
      LogService.error('Failed to insert habit completion', e);
      rethrow;
    }
  }

  Future<List<HabitCompletion>> getHabitCompletions(
    int habitId,
    DateTime date,
  ) async {
    try {
      final db = await database;
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final List<Map<String, dynamic>> maps = await db.query(
        'habit_completions',
        where: 'habitId = ? AND completedAt >= ? AND completedAt < ?',
        whereArgs: [
          habitId,
          startOfDay.toIso8601String(),
          endOfDay.toIso8601String(),
        ],
      );

      LogService.info(
        'Retrieved ${maps.length} completions for habit $habitId on ${date.toIso8601String()}',
      );
      return List.generate(
        maps.length,
        (i) => HabitCompletion.fromMap(maps[i]),
      );
    } catch (e) {
      LogService.error('Failed to get habit completions for habit $habitId', e);
      rethrow;
    }
  }

  Future<bool> isHabitCompletedToday(int habitId) async {
    try {
      final today = DateTime.now();
      final completions = await getHabitCompletions(habitId, today);
      return completions.any((completion) => completion.isCompleted);
    } catch (e) {
      LogService.error(
        'Failed to check if habit $habitId is completed today',
        e,
      );
      return false;
    }
  }

  Future<int> getHabitStreak(int habitId) async {
    try {
      final db = await database;
      final today = DateTime.now();

      // Get all completions for this habit, ordered by date descending
      final List<Map<String, dynamic>> maps = await db.query(
        'habit_completions',
        where: 'habitId = ? AND isCompleted = 1',
        whereArgs: [habitId],
        orderBy: 'completedAt DESC',
      );

      if (maps.isEmpty) return 0;

      int streak = 0;
      DateTime currentDate = DateTime(today.year, today.month, today.day);

      for (final map in maps) {
        final completionDate = DateTime.parse(map['completedAt']);
        final completionDay = DateTime(
          completionDate.year,
          completionDate.month,
          completionDate.day,
        );

        if (completionDay == currentDate) {
          streak++;
          currentDate = currentDate.subtract(const Duration(days: 1));
        } else if (completionDay == currentDate.add(const Duration(days: 1))) {
          // Skip if there's a gap
          break;
        } else {
          break;
        }
      }

      LogService.info('Habit $habitId has a streak of $streak days');
      return streak;
    } catch (e) {
      LogService.error('Failed to calculate streak for habit $habitId', e);
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> getHabitProgress(
    int habitId,
    int days,
  ) async {
    try {
      final db = await database;
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: days));

      final List<Map<String, dynamic>> maps = await db.rawQuery(
        '''
        SELECT 
          DATE(completedAt) as date,
          COUNT(*) as completions
        FROM habit_completions 
        WHERE habitId = ? 
          AND completedAt >= ? 
          AND completedAt <= ?
          AND isCompleted = 1
        GROUP BY DATE(completedAt)
        ORDER BY date
      ''',
        [habitId, startDate.toIso8601String(), endDate.toIso8601String()],
      );

      LogService.info(
        'Retrieved progress data for habit $habitId over $days days',
      );
      return maps;
    } catch (e) {
      LogService.error('Failed to get progress for habit $habitId', e);
      return [];
    }
  }

  Future<void> close() async {
    try {
      final db = await database;
      await db.close();
      LogService.info('Database closed');
    } catch (e) {
      LogService.error('Failed to close database', e);
    }
  }
}
