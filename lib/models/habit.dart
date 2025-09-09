class Habit {
  final int? id;
  final String name;
  final String? description;
  final HabitFrequency frequency;
  final int goalDuration;
  final String? reminderTime;
  final DateTime createdAt;
  final DateTime updatedAt;

  Habit({
    this.id,
    required this.name,
    this.description,
    required this.frequency,
    required this.goalDuration,
    this.reminderTime,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'frequency': frequency.name,
      'goalDuration': goalDuration,
      'reminderTime': reminderTime,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      frequency: HabitFrequency.values.firstWhere(
        (e) => e.name == map['frequency'],
        orElse: () => HabitFrequency.daily,
      ),
      goalDuration: map['goalDuration'],
      reminderTime: map['reminderTime'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  Habit copyWith({
    int? id,
    String? name,
    String? description,
    HabitFrequency? frequency,
    int? goalDuration,
    String? reminderTime,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      frequency: frequency ?? this.frequency,
      goalDuration: goalDuration ?? this.goalDuration,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

enum HabitFrequency { daily, weekly, monthly }

class HabitCompletion {
  final int? id;
  final int habitId;
  final DateTime completedAt;
  final bool isCompleted;

  HabitCompletion({
    this.id,
    required this.habitId,
    required this.completedAt,
    required this.isCompleted,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'completedAt': completedAt.toIso8601String(),
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  factory HabitCompletion.fromMap(Map<String, dynamic> map) {
    return HabitCompletion(
      id: map['id'],
      habitId: map['habitId'],
      completedAt: DateTime.parse(map['completedAt']),
      isCompleted: map['isCompleted'] == 1,
    );
  }
}
