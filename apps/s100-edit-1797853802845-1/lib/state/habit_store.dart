import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int doneOn(DateTime date) =>
      _habits.where((Habit habit) => habit.isDone(date)).length;

  int get doneToday => doneOn(DateTime.now());

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneToday / _habits.length;
  }

  double weekProgress(DateTime today) {
    if (_habits.isEmpty) {
      return 0;
    }
    double sum = 0;
    for (int i = 0; i < 7; i++) {
      final DateTime day = addDays(today, -i);
      sum += doneOn(day) / _habits.length;
    }
    return sum / 7;
  }

  double progressOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneOn(date) / _habits.length;
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name.trim(),
        emoji: emoji,
        colorValue: colorValue,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..colorValue = colorValue;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void toggle(Habit habit, DateTime date) {
    habit.toggle(date);
    notifyListeners();
  }

  void _seed() {
    final DateTime today = dayOnly(DateTime.now());
    Habit make(
      String name,
      String emoji,
      int colorValue,
      List<int> offsets,
    ) {
      return Habit(
        id: 'h${_nextId++}',
        name: name,
        emoji: emoji,
        colorValue: colorValue,
        createdAt: addDays(today, -30),
        completions: <String>{
          for (final int offset in offsets) dateKey(addDays(today, offset)),
        },
      );
    }

    _habits.addAll(<Habit>[
      make('Drink water', '💧', 0xFF3E7BFA, <int>[0, -1, -2, -4, -5]),
      make('Read 10 pages', '📚', 0xFF8A5A3B, <int>[-1, -2, -3, -5, -6]),
      make('Evening walk', '🌿', 0xFF2E7D4F, <int>[-1, -3, -4, -6]),
    ]);
  }
}
