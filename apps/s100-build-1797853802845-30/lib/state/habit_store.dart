import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DaySnapshot {
  const DaySnapshot({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isComplete => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({
    DateTime Function()? clock,
    List<Habit>? initialHabits,
  })  : _clock = clock ?? DateTime.now,
        _habits = initialHabits ?? <Habit>[] {
    if (initialHabits == null) {
      _seedDefaults();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits;
  int _nextId = 1;

  DateTime get now => _clock();

  DateTime get today => dateOnly(now);

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  int get totalToday => _habits.length;

  double get todayProgress => totalToday == 0 ? 0 : doneToday / totalToday;

  bool get allDone => totalToday > 0 && doneToday == totalToday;

  DateTime get startedAt {
    if (_habits.isEmpty) {
      return today;
    }
    return _habits
        .map((habit) => dateOnly(habit.createdAt))
        .reduce((a, b) => a.isBefore(b) ? a : b);
  }

  int get challengeDay => (daysBetween(startedAt, today) + 1).clamp(1, 30);

  int get perfectDaysLast30 {
    var count = 0;
    for (var i = 0; i < 30; i += 1) {
      final snapshot = snapshotFor(addDays(today, -i));
      if (snapshot.isComplete) {
        count += 1;
      }
    }
    return count;
  }

  int get activeDaysLast30 {
    var count = 0;
    for (var i = 0; i < 30; i += 1) {
      if (snapshotFor(addDays(today, -i)).completed > 0) {
        count += 1;
      }
    }
    return count;
  }

  int get bestStreak =>
      _habits.fold(0, (best, habit) => math.max(best, habit.longestStreak()));

  List<Habit> activeHabitsOn(DateTime day) {
    final target = dateOnly(day);
    return _habits
        .where((habit) => !dateOnly(habit.createdAt).isAfter(target))
        .toList();
  }

  DaySnapshot snapshotFor(DateTime day) {
    final active = activeHabitsOn(day);
    final completed = active.where((habit) => habit.isDone(day)).length;
    return DaySnapshot(
      date: dateOnly(day),
      completed: completed,
      total: active.length,
    );
  }

  List<DaySnapshot> lastDays(int count) {
    return List<DaySnapshot>.generate(
      count,
      (index) => snapshotFor(addDays(today, -(count - 1 - index))),
    );
  }

  void toggleHabit(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(today);
        notifyListeners();
        return;
      }
    }
  }

  void completeAll() {
    if (_habits.isEmpty || allDone) {
      return;
    }
    final key = dateKey(today);
    for (final habit in _habits) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  void addHabit({required String name, required int iconIndex}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'custom-${_nextId++}',
        name: trimmed,
        iconIndex: iconIndex,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void _seedDefaults() {
    final created = today;
    _habits.addAll(<Habit>[
      Habit(
        id: 'box-breathing',
        name: 'Box breathing',
        iconIndex: 1,
        createdAt: created,
      ),
      Habit(
        id: 'ten-minute-walk',
        name: 'Ten minute walk',
        iconIndex: 2,
        createdAt: created,
      ),
      Habit(
        id: 'glass-of-water',
        name: 'Drink a glass of water',
        iconIndex: 3,
        createdAt: created,
      ),
      Habit(
        id: 'one-good-thing',
        name: 'Write one good thing',
        iconIndex: 4,
        createdAt: created,
      ),
    ]);
  }
}
