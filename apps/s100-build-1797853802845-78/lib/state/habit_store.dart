import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';
import '../util/date_helpers.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits}) : _habits = habits ?? _seedHabits();

  final List<Habit> _habits;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  static List<Habit> _seedHabits() {
    final now = DateTime.now();
    return [
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        color: kHabitColors[0],
        createdAt: now,
      ),
      Habit(
        id: 'seed-walk',
        name: '10 minute walk',
        emoji: '🚶',
        color: kHabitColors[1],
        createdAt: now,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 5 pages',
        emoji: '📖',
        color: kHabitColors[2],
        createdAt: now,
      ),
      Habit(
        id: 'seed-stretch',
        name: 'Evening stretch',
        emoji: '🧘',
        color: kHabitColors[3],
        createdAt: now,
      ),
    ];
  }

  int completedOn(DateTime date) {
    var done = 0;
    for (final habit in _habits) {
      if (habit.isDone(date)) done++;
    }
    return done;
  }

  double progressOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedOn(date) / _habits.length;
  }

  int get bestStreak {
    final today = todayOnly();
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += habit.totalCompletions;
    }
    return total;
  }

  List<int> completionsForLastDays(int days, {DateTime? endingOn}) {
    final end = dateOnly(endingOn ?? DateTime.now());
    final result = <int>[];
    for (var i = days - 1; i >= 0; i--) {
      result.add(completedOn(end.subtract(Duration(days: i))));
    }
    return result;
  }

  int completedInLastDays(int days) {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completedInLastDays(todayOnly(), days: days);
    }
    return total;
  }

  bool canToggle(DateTime date) {
    final today = todayOnly();
    return !dateOnly(date).isAfter(today);
  }

  void toggle(Habit habit, DateTime date) {
    if (!canToggle(date)) return;
    final key = dateKey(date);
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      color: color,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    String? name,
    String? emoji,
    Color? color,
  }) {
    if (name != null && name.trim().isNotEmpty) habit.name = name.trim();
    if (emoji != null) habit.emoji = emoji;
    if (color != null) habit.color = color;
    notifyListeners();
  }

  int removeHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }
}
