import 'dart:collection';

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

class HabitStore extends ChangeNotifier {
  HabitStore();

  factory HabitStore.sample() {
    final store = HabitStore();
    final today = dayOnly(DateTime.now());

    void seed(
      String name,
      IconData icon,
      Color color,
      List<int> daysAgo,
    ) {
      store._habits.add(
        Habit(
          id: store._newId(),
          name: name,
          icon: icon,
          color: color,
          createdAt: today.subtract(const Duration(days: 30)),
          completions: {
            for (final days in daysAgo)
              dayKey(today.subtract(Duration(days: days))),
          },
        ),
      );
    }

    seed(
      'Drink water',
      Icons.water_drop_rounded,
      const Color(0xFF2F7E6E),
      [1, 2, 3, 4, 5],
    );
    seed(
      'Read 10 pages',
      Icons.menu_book_rounded,
      const Color(0xFF5B6CB8),
      [0, 1, 2, 3],
    );
    seed(
      'Move your body',
      Icons.directions_walk_rounded,
      const Color(0xFFC06A3B),
      [1, 3, 5],
    );
    seed(
      'Tidy for 5 minutes',
      Icons.cleaning_services_rounded,
      const Color(0xFF8A5AA6),
      const [],
    );

    return store;
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => UnmodifiableListView<Habit>(_habits);

  bool get isEmpty => _habits.isEmpty;

  String _newId() {
    _nextId += 1;
    return 'habit-$_nextId';
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      icon: icon,
      color: color,
      createdAt: dayOnly(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    habit
      ..name = name.trim()
      ..icon = icon
      ..color = color;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void toggleToday(Habit habit, {DateTime? now}) {
    final key = dayKey(now ?? DateTime.now());
    if (!habit.completions.remove(key)) {
      habit.completions.add(key);
    }
    notifyListeners();
  }

  bool isDoneOn(Habit habit, DateTime date) => habit.isDoneOn(date);

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isDoneOn(date)).length;

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  int currentStreak(Habit habit, {DateTime? now}) {
    var cursor = dayOnly(now ?? DateTime.now());
    if (!habit.isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (habit.isDoneOn(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int longestCurrentStreak({DateTime? now}) {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit, now: now);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.completions.length);
}
