import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int completedToday([DateTime? now]) =>
      completionsOn(now ?? DateTime.now());

  int completionsOn(DateTime day) {
    final key = dayKey(day);
    return _habits
        .where((habit) => habit.completedDays.contains(key))
        .length;
  }

  double completionRate(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completionsOn(day) / _habits.length;
  }

  double weeklyCompletionRate([DateTime? now]) {
    if (_habits.isEmpty) {
      return 0;
    }
    final today = dayOnly(now ?? DateTime.now());
    var completed = 0;
    for (var offset = 0; offset < 7; offset++) {
      completed += completionsOn(today.subtract(Duration(days: offset)));
    }
    return completed / (_habits.length * 7);
  }

  int completionsInLastDays(Habit habit, int days, {DateTime? now}) {
    final today = dayOnly(now ?? DateTime.now());
    var count = 0;
    for (var offset = 0; offset < days; offset++) {
      if (habit.completedDays.contains(
        dayKey(today.subtract(Duration(days: offset))),
      )) {
        count++;
      }
    }
    return count;
  }

  int streakFor(Habit habit, {DateTime? now}) {
    var cursor = dayOnly(now ?? DateTime.now());
    if (!habit.completedDays.contains(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.completedDays.contains(dayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCompletions {
    return _habits.fold<int>(
      0,
      (sum, habit) => sum + habit.completedDays.length,
    );
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  void toggleCompletion(String id, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    final habit = _habits[index];
    final nextDays = Set<int>.from(habit.completedDays);
    final key = dayKey(day);
    if (!nextDays.add(key)) {
      nextDays.remove(key);
    }
    _habits[index] = habit.copyWith(completedDays: nextDays);
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    DateTime? now,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      icon: icon,
      createdAt: now ?? DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(String id, {required String name, required IconData icon}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(name: name, icon: icon);
    notifyListeners();
  }

  void deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits.removeAt(index);
    notifyListeners();
  }

  void _seed(DateTime now) {
    final today = dayOnly(now);

    Set<int> daysAgo(Iterable<int> offsets) {
      return offsets
          .map((offset) => dayKey(today.subtract(Duration(days: offset))))
          .toSet();
    }

    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        createdAt: today.subtract(const Duration(days: 30)),
        completedDays: daysAgo(<int>[0, 1, 2, 3, 4, 5, 6]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        createdAt: today.subtract(const Duration(days: 22)),
        completedDays: daysAgo(<int>[1, 2, 3, 4, 5, 6, 8, 9]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Walk for 20 minutes',
        icon: Icons.directions_walk_outlined,
        createdAt: today.subtract(const Duration(days: 16)),
        completedDays: daysAgo(<int>[1, 2, 4, 5, 7, 8, 9]),
      ),
    ]);
  }
}
