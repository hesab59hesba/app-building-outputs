import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now, bool withSampleData = true})
      : _today = Habit.dayOnly(now ?? DateTime.now()) {
    if (withSampleData) {
      _habits.addAll(_sampleHabits());
    }
  }

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  DateTime get today => _today;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  int get totalHabits => _habits.length;

  int activeCountOn(DateTime date) =>
      _habits.where((habit) => habit.isActiveOn(date)).length;

  int completedCount(DateTime date) => _habits
      .where((habit) => habit.isActiveOn(date) && habit.isDoneOn(date))
      .length;

  double progressFor(DateTime date) {
    final active = activeCountOn(date);
    if (active == 0) {
      return 0;
    }
    return completedCount(date) / active;
  }

  int topStreak(DateTime date) {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(date);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int perfectDaysBetween(DateTime start, DateTime end) {
    var count = 0;
    var cursor = Habit.dayOnly(start);
    final last = Habit.dayOnly(end);
    while (!cursor.isAfter(last)) {
      final active = activeCountOn(cursor);
      if (active > 0 && completedCount(cursor) == active) {
        count++;
      }
      cursor = Habit.addDays(cursor, 1);
    }
    return count;
  }

  double completionRateBetween(DateTime start, DateTime end) {
    var completed = 0;
    var possible = 0;
    var cursor = Habit.dayOnly(start);
    final last = Habit.dayOnly(end);
    while (!cursor.isAfter(last)) {
      completed += completedCount(cursor);
      possible += activeCountOn(cursor);
      cursor = Habit.addDays(cursor, 1);
    }
    if (possible == 0) {
      return 0;
    }
    return completed / possible;
  }

  Habit addHabit({
    required String title,
    required String emoji,
    required int colorValue,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      title: title.trim(),
      emoji: emoji,
      colorValue: colorValue,
      createdAt: _today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String title,
    required String emoji,
    required int colorValue,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      title: title.trim(),
      emoji: emoji,
      colorValue: colorValue,
    );
    notifyListeners();
  }

  void toggleHabit(String id, {DateTime? date}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    final habit = _habits[index];
    final day = Habit.dayOnly(date ?? _today);
    if (!habit.isActiveOn(day)) {
      return;
    }
    final updated = Set<String>.from(habit.completedDates);
    final key = Habit.dateKey(day);
    if (!updated.add(key)) {
      updated.remove(key);
    }
    _habits[index] = habit.copyWith(completedDates: updated);
    notifyListeners();
  }

  int deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return -1;
    }
    _habits.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    final position = index.clamp(0, _habits.length);
    _habits.insert(position, habit);
    notifyListeners();
  }

  List<Habit> _sampleHabits() {
    Habit sample(
      int index,
      String title,
      String emoji,
      int colorValue,
      List<int> completedOffsets,
    ) {
      return Habit(
        id: 'sample-$index',
        title: title,
        emoji: emoji,
        colorValue: colorValue,
        createdAt: Habit.addDays(_today, -24),
        completedDates: {
          for (final offset in completedOffsets)
            Habit.dateKey(Habit.addDays(_today, -offset)),
        },
      );
    }

    return [
      sample(0, 'Drink water', '💧', HabitPalette.accents[0].color.toARGB32(), [
        0,
        1,
        2,
        3,
        4,
        5,
        7,
        8,
        9,
        10,
        12,
        14,
        16,
        18,
        20,
      ]),
      sample(
        1,
        'Morning stretch',
        '🧘',
        HabitPalette.accents[1].color.toARGB32(),
        [1, 2, 4, 5, 6, 8, 9, 11, 13, 15, 17],
      ),
      sample(
        2,
        'Read 10 pages',
        '📚',
        HabitPalette.accents[2].color.toARGB32(),
        [0, 1, 3, 4, 6, 7, 8, 10, 12, 14, 17, 19],
      ),
      sample(
        3,
        'Walk outside',
        '🚶',
        HabitPalette.accents[3].color.toARGB32(),
        [1, 2, 3, 5, 6, 9, 10, 13, 16],
      ),
    ];
  }
}
