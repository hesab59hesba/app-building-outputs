import 'dart:collection';

import 'package:flutter/material.dart';

import 'habit.dart';

const List<IconData> kHabitIcons = <IconData>[
  Icons.water_drop_rounded,
  Icons.directions_walk_rounded,
  Icons.menu_book_rounded,
  Icons.bedtime_rounded,
  Icons.self_improvement_rounded,
  Icons.fitness_center_rounded,
  Icons.brush_rounded,
  Icons.music_note_rounded,
  Icons.restaurant_rounded,
  Icons.phone_iphone_rounded,
];

const List<int> kHabitColors = <int>[
  0xFF2F6F5E,
  0xFF3C6E9F,
  0xFF7A5AA6,
  0xFFB06A3B,
  0xFF9F4A66,
  0xFF4C7A3F,
];

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  UnmodifiableListView<Habit> get habits => UnmodifiableListView<Habit>(_habits);

  int get habitCount => _habits.length;

  void _seed() {
    addHabit('Drink water', Icons.water_drop_rounded, kHabitColors[0]);
    addHabit('Move for 20 minutes', Icons.directions_walk_rounded, kHabitColors[1]);
    addHabit('Read 10 pages', Icons.menu_book_rounded, kHabitColors[2]);
    addHabit('Wind down by 11', Icons.bedtime_rounded, kHabitColors[3]);
  }

  void addHabit(String name, IconData icon, int colorValue) {
    _habits.add(
      Habit(
        id: _nextId++,
        name: name.trim(),
        icon: icon,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void updateHabit(Habit habit, String name, IconData icon, int colorValue) {
    habit
      ..name = name.trim()
      ..icon = icon
      ..colorValue = colorValue;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  int completedCount(DateTime day) =>
      _habits.where((Habit h) => h.isDone(day)).length;

  int bestStreak(DateTime today) {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.streakFor(today);
      if (streak > best) best = streak;
    }
    return best;
  }

  int totalCompletions() {
    var total = 0;
    for (final habit in _habits) {
      total += habit.totalDone;
    }
    return total;
  }

  int doneOn(DateTime day) => completedCount(day);

  double dayRatio(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedCount(day) / _habits.length;
  }
}
