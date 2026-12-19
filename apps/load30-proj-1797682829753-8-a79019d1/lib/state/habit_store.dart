import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  double completionOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  int get completedToday => completedOn(DateTime.now());

  double get todayProgress => completionOn(DateTime.now());

  bool isCompletedToday(Habit habit) => habit.isCompletedOn(DateTime.now());

  void toggleToday(Habit habit) {
    final key = Habit.dateKey(DateTime.now());
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final now = DateTime.now();
    final habit = Habit(
      id: 'habit-${now.microsecondsSinceEpoch}',
      name: name.trim(),
      emoji: emoji,
      createdAt: now,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  ({int index, Habit habit})? removeHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index < 0) {
      return null;
    }
    _habits.removeAt(index);
    notifyListeners();
    return (index: index, habit: habit);
  }

  void restoreHabit(int index, Habit habit) {
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();

    final water = Habit(
      id: 'seed-water',
      name: 'Drink water',
      emoji: '💧',
      createdAt: now.subtract(const Duration(days: 14)),
    );
    final read = Habit(
      id: 'seed-read',
      name: 'Read 10 pages',
      emoji: '📖',
      createdAt: now.subtract(const Duration(days: 14)),
    );
    final move = Habit(
      id: 'seed-move',
      name: 'Move for 20 minutes',
      emoji: '🏃',
      createdAt: now.subtract(const Duration(days: 14)),
    );

    for (var i = 0; i < 3; i++) {
      water.completedDates.add(Habit.dateKey(now.subtract(Duration(days: i))));
    }
    for (var i = 1; i < 4; i++) {
      read.completedDates.add(Habit.dateKey(now.subtract(Duration(days: i))));
    }
    for (var i = 2; i < 6; i++) {
      move.completedDates.add(Habit.dateKey(now.subtract(Duration(days: i))));
    }

    _habits.addAll(<Habit>[water, read, move]);
  }
}
