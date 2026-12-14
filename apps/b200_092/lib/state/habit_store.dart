import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory source of truth for the habit checklist.
class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? initialHabits}) {
    _habits.addAll(initialHabits ?? _seedHabits());
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  String get todayKey => dayKey(DateTime.now());

  int get completedCount =>
      _habits.where((habit) => isDoneToday(habit)).length;

  int get totalCount => _habits.length;

  double get progress =>
      _habits.isEmpty ? 0 : completedCount / _habits.length;

  bool get allDone => _habits.isNotEmpty && completedCount == _habits.length;

  bool isDoneToday(Habit habit) => habit.completedDays.contains(todayKey);

  /// Consecutive completed days ending today, or ending yesterday when today
  /// has not been checked off yet.
  int streakFor(Habit habit) {
    final now = DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day);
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

  void toggle(Habit habit) {
    final days = Set<String>.from(habit.completedDays);
    if (!days.remove(todayKey)) {
      days.add(todayKey);
    }
    _replace(habit.copyWith(completedDays: days));
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(Habit(id: _nextId++, name: trimmed, emoji: emoji));
    notifyListeners();
  }

  void removeHabit(int id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void clearToday() {
    final key = todayKey;
    var changed = false;
    for (var i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      if (habit.completedDays.contains(key)) {
        final days = Set<String>.from(habit.completedDays)..remove(key);
        _habits[i] = habit.copyWith(completedDays: days);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void _replace(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit;
    notifyListeners();
  }

  List<Habit> _seedHabits() {
    final now = DateTime.now();
    String key(int daysAgo) =>
        dayKey(now.subtract(Duration(days: daysAgo)));

    return <Habit>[
      Habit(
        id: _nextId++,
        name: 'Drink 8 glasses of water',
        emoji: '\u{1F4A7}',
        completedDays: <String>{key(0), key(1), key(2)},
      ),
      Habit(
        id: _nextId++,
        name: 'Read 10 pages',
        emoji: '\u{1F4D6}',
        completedDays: <String>{key(1), key(2), key(3)},
      ),
      Habit(
        id: _nextId++,
        name: 'Exercise for 30 minutes',
        emoji: '\u{1F3C3}',
      ),
      Habit(
        id: _nextId++,
        name: 'Meditate for 5 minutes',
        emoji: '\u{1F9D8}',
        completedDays: <String>{key(0)},
      ),
    ];
  }
}
