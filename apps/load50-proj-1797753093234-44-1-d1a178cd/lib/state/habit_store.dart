import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  final List<Habit> _habits = <Habit>[];
  bool _ready = false;
  bool _disposed = false;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isReady => _ready;
  int get totalHabits => _habits.length;
  int get completedToday => doneCountOn(DateTime.now());

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> load() async {
    if (_disposed) {
      return;
    }
    final DateTime today = Habit.dayKey(DateTime.now());
    DateTime ago(int days) => DateTime(today.year, today.month, today.day - days);

    _habits
      ..clear()
      ..addAll(<Habit>[
        Habit(
          id: _newId(),
          name: 'Drink water',
          icon: Icons.water_drop_outlined,
          color: habitPalette[0],
          createdAt: ago(30),
          completed: <DateTime>{ago(0), ago(1), ago(2), ago(3), ago(5)},
        ),
        Habit(
          id: _newId(),
          name: 'Morning walk',
          icon: Icons.directions_walk,
          color: habitPalette[1],
          createdAt: ago(24),
          completed: <DateTime>{ago(1), ago(2), ago(4)},
        ),
        Habit(
          id: _newId(),
          name: 'Read 20 pages',
          icon: Icons.menu_book_outlined,
          color: habitPalette[2],
          createdAt: ago(18),
          completed: <DateTime>{ago(0), ago(1), ago(3)},
        ),
        Habit(
          id: _newId(),
          name: 'Meditate',
          icon: Icons.self_improvement,
          color: habitPalette[3],
          createdAt: ago(12),
          completed: <DateTime>{ago(2)},
        ),
      ]);
    _ready = true;
    _notify();
  }

  String _newId() => 'habit-${_nextId++}';

  void toggleToday(Habit habit) {
    habit.toggleOn(DateTime.now());
    _notify();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(
        id: _newId(),
        name: name.trim(),
        icon: icon,
        color: color,
        createdAt: DateTime.now(),
      ),
    );
    _notify();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final int index = _habits.indexOf(habit);
    if (index == -1) {
      return;
    }
    _habits[index] = Habit(
      id: habit.id,
      name: name.trim(),
      icon: icon,
      color: color,
      createdAt: habit.createdAt,
      completed: Set<DateTime>.of(habit.completed),
    );
    _notify();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    _notify();
  }

  int doneCountOn(DateTime day) =>
      _habits.where((Habit habit) => habit.isDoneOn(day)).length;

  double completionOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCountOn(day) / _habits.length;
  }

  int get bestStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    return _habits
        .map((Habit habit) => habit.currentStreak(DateTime.now()))
        .reduce((int a, int b) => a > b ? a : b);
  }

  int get completionsThisWeek {
    final DateTime today = Habit.dayKey(DateTime.now());
    int total = 0;
    for (int i = 0; i < 7; i++) {
      total += doneCountOn(DateTime(today.year, today.month, today.day - i));
    }
    return total;
  }

  int get perfectDaysThisWeek {
    if (_habits.isEmpty) {
      return 0;
    }
    final DateTime today = Habit.dayKey(DateTime.now());
    int count = 0;
    for (int i = 0; i < 7; i++) {
      final DateTime day = DateTime(today.year, today.month, today.day - i);
      if (doneCountOn(day) == _habits.length) {
        count += 1;
      }
    }
    return count;
  }

  List<DayProgress> get lastSevenDays {
    final DateTime today = Habit.dayKey(DateTime.now());
    return List<DayProgress>.generate(7, (int i) {
      final DateTime day = DateTime(today.year, today.month, today.day - (6 - i));
      return DayProgress(
        date: day,
        done: doneCountOn(day),
        total: _habits.length,
      );
    });
  }
}

class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}
