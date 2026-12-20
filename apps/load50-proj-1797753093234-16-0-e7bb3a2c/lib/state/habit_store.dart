import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll([
      _seedHabit('Drink water', '💧', const [0, 1, 2]),
      _seedHabit('Walk 20 minutes', '🚶', const [1, 2]),
      _seedHabit('Read 10 pages', '📖', const [0]),
      _seedHabit('Meditate', '🧘', const []),
    ]);
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  UnmodifiableListView<Habit> get habits => UnmodifiableListView(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get completedToday =>
      _habits.where((habit) => habit.isDone(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get isPerfectDay =>
      _habits.isNotEmpty && completedToday == _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get checkInsThisWeek {
    final start = startOfWeek(today);
    final end = start.add(const Duration(days: 6));
    var total = 0;
    for (final habit in _habits) {
      total += habit.completionsInRange(start, end);
    }
    return total;
  }

  int completionsOn(DateTime date) =>
      _habits.where((habit) => habit.isDone(date)).length;

  double progressOn(DateTime date) =>
      _habits.isEmpty ? 0 : completionsOn(date) / _habits.length;

  List<DateTime> get weekDays {
    final start = startOfWeek(today);
    return List.generate(7, (index) => start.add(Duration(days: index)));
  }

  void toggleHabit(Habit habit, DateTime date) {
    habit.toggle(date);
    notifyListeners();
  }

  Habit addHabit(String name, String emoji) {
    final habit = Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int removeHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index == -1) {
      return -1;
    }
    _habits.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index < 0
        ? 0
        : index > _habits.length
            ? _habits.length
            : index;
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  Habit _seedHabit(String name, String emoji, List<int> offsets) {
    final habit = Habit(id: 'h${_nextId++}', name: name, emoji: emoji);
    final anchor = today;
    for (final offset in offsets) {
      habit.completedDays.add(
        dayKey(anchor.subtract(Duration(days: offset))),
      );
    }
    return habit;
  }
}
