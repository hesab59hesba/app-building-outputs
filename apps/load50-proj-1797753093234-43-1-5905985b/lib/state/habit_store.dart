import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
    required this.isToday,
  });

  final DateTime date;
  final int completed;
  final int total;
  final bool isToday;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isComplete => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? clock}) : _clock = clock {
    _seed();
  }

  final DateTime? _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get now => _clock ?? DateTime.now();

  DateTime get today => dateOnly(now);

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get habitCount => _habits.length;

  int get completedToday => completedCountOn(today);

  int get totalToday => _habits.length;

  double get todayRatio =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get bestStreak => _habits.fold<int>(
      0, (best, habit) => math.max(best, habit.longestStreak));

  int get weeklyCompleted =>
      lastSevenDays.fold<int>(0, (sum, day) => sum + day.completed);

  int get weeklyPossible =>
      lastSevenDays.fold<int>(0, (sum, day) => sum + day.total);

  double get weeklyRate =>
      weeklyPossible == 0 ? 0 : weeklyCompleted / weeklyPossible;

  List<DayProgress> get lastSevenDays {
    final end = today;
    return List<DayProgress>.generate(7, (index) {
      final date = addDays(end, index - 6);
      return DayProgress(
        date: date,
        completed: completedCountOn(date),
        total: totalHabitsOn(date),
        isToday: date == end,
      );
    });
  }

  int totalHabitsOn(DateTime date) {
    final day = dateOnly(date);
    return _habits
        .where((habit) => !dateOnly(habit.createdOn).isAfter(day))
        .length;
  }

  int completedCountOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  bool isCompleted(Habit habit, DateTime date) => habit.isCompletedOn(date);

  double consistencyFor(Habit habit, {int days = 7}) {
    var possible = 0;
    var completed = 0;
    for (var offset = 0; offset < days; offset++) {
      final date = addDays(today, -offset);
      if (!dateOnly(habit.createdOn).isAfter(date)) {
        possible++;
        if (habit.isCompletedOn(date)) {
          completed++;
        }
      }
    }
    return possible == 0 ? 0 : completed / possible;
  }

  int completionsForLastSevenDays(Habit habit) =>
      habit.completionsInLastSevenDays(today);

  bool toggleHabit(String id, {DateTime? onDate}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final habit = _habits[index];
    final day = dateOnly(onDate ?? today);
    final wasCompleted = habit.completedDates.contains(day);
    if (wasCompleted) {
      habit.completedDates.remove(day);
    } else {
      habit.completedDates.add(day);
    }
    notifyListeners();
    return !wasCompleted;
  }

  Habit? addHabit({required String name, required String emoji}) {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      return null;
    }
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: cleanName,
      emoji: emoji,
      createdOn: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    _habits.removeAt(index);
    notifyListeners();
    return true;
  }

  void _seed() {
    final base = today;
    final seeds = <_SeedHabit>[
      _SeedHabit(
          'Drink water', '💧', <bool>[true, true, true, true, true, true]),
      _SeedHabit('Read 10 minutes', '📖',
          <bool>[true, false, true, true, false, true]),
      _SeedHabit('Move for 20 minutes', '🏃',
          <bool>[false, true, true, false, true, false]),
    ];

    for (var i = 0; i < seeds.length; i++) {
      final seed = seeds[i];
      final completed = <DateTime>{};
      for (var offset = 1; offset <= seed.pattern.length; offset++) {
        if (seed.pattern[offset - 1]) {
          completed.add(addDays(base, -offset));
        }
      }
      _habits.add(
        Habit(
          id: 'seed-$i',
          name: seed.name,
          emoji: seed.emoji,
          createdOn: addDays(base, -seed.pattern.length),
          completedDates: completed,
        ),
      );
    }
  }
}

class _SeedHabit {
  const _SeedHabit(this.name, this.emoji, this.pattern);

  final String name;
  final String emoji;
  final List<bool> pattern;
}
