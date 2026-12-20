import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/day.dart';

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : (completed / total).clamp(0.0, 1.0);

  bool get isPerfect => total > 0 && completed == total;
}

/// In-memory source of truth for habits and their daily check-ins.
class HabitTrackerStore extends ChangeNotifier {
  HabitTrackerStore({DateTime? now})
      : _today = dateOnly(now ?? DateTime.now()) {
    _seedStarterHabits();
  }

  final DateTime _today;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completedByHabit = {};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  String _newId() => 'h${_nextId++}';

  void _seedStarterHabits() {
    final start = addDays(_today, -10);
    final starterHabits = [
      Habit(
        id: _newId(),
        name: 'Move your body',
        emoji: '🏃',
        colorValue: habitAccentOptions[0].value,
        note: 'A little movement goes a long way.',
        createdOn: start,
      ),
      Habit(
        id: _newId(),
        name: 'Drink water',
        emoji: '💧',
        colorValue: habitAccentOptions[1].value,
        note: 'One glass now, refill when it is empty.',
        createdOn: start,
      ),
      Habit(
        id: _newId(),
        name: 'Read 10 pages',
        emoji: '📖',
        colorValue: habitAccentOptions[3].value,
        note: 'A few pages before bed.',
        createdOn: start,
      ),
      Habit(
        id: _newId(),
        name: 'Tidy your space',
        emoji: '🧹',
        colorValue: habitAccentOptions[2].value,
        note: 'Two minutes to reset the room.',
        createdOn: start,
      ),
    ];
    _habits.addAll(starterHabits);

    const pattern = <int, List<int>>{
      -6: [0, 1],
      -5: [0, 1, 2],
      -4: [0, 1, 2, 3],
      -3: [0, 1, 2, 3],
      -2: [0, 1, 3],
      -1: [0, 1, 2, 3],
      0: [0, 1],
    };

    pattern.forEach((offset, indexes) {
      final day = addDays(_today, offset);
      for (final index in indexes) {
        _completedByHabit
            .putIfAbsent(starterHabits[index].id, () => <String>{})
            .add(dayKey(day));
      }
    });
  }

  /// Habits that already existed on [date], oldest first.
  List<Habit> habitsActiveOn(DateTime date) {
    final day = dateOnly(date);
    return _habits.where((habit) => !habit.createdOn.isAfter(day)).toList();
  }

  bool isCompletedOn(String habitId, DateTime date) {
    return _completedByHabit[habitId]?.contains(dayKey(date)) ?? false;
  }

  int completedCountOn(DateTime date) {
    var count = 0;
    for (final habit in habitsActiveOn(date)) {
      if (isCompletedOn(habit.id, date)) count++;
    }
    return count;
  }

  double completionFractionOn(DateTime date) {
    final total = habitsActiveOn(date).length;
    if (total == 0) return 0;
    return completedCountOn(date) / total;
  }

  /// Toggles a check-in and returns whether the habit is now complete.
  bool toggle(String habitId, DateTime date) {
    final habit = habitById(habitId);
    if (habit == null) return false;

    final day = dateOnly(date);
    if (day.isAfter(_today) || day.isBefore(habit.createdOn)) return false;

    final completed = _completedByHabit.putIfAbsent(habitId, () => <String>{});
    final key = dayKey(day);
    final nowComplete = !completed.contains(key);
    if (nowComplete) {
      completed.add(key);
    } else {
      completed.remove(key);
    }
    notifyListeners();
    return nowComplete;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
    String note = '',
  }) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
      note: note.trim(),
      createdOn: _today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required int colorValue,
    required String note,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
      note: note.trim(),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    _completedByHabit.remove(id);
    if (_habits.length != before) notifyListeners();
  }

  /// Consecutive completed days ending on [asOf], or on the day before when
  /// [asOf] itself has not been checked in yet.
  int currentStreak(Habit habit, {DateTime? asOf}) {
    var cursor = dateOnly(asOf ?? _today);
    if (!isCompletedOn(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }

    var streak = 0;
    while (
        !cursor.isBefore(habit.createdOn) && isCompletedOn(habit.id, cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int longestStreak(Habit habit) {
    var best = 0;
    var run = 0;
    for (var day = habit.createdOn;
        !day.isAfter(_today);
        day = addDays(day, 1)) {
      if (isCompletedOn(habit.id, day)) {
        run++;
        best = math.max(best, run);
      } else {
        run = 0;
      }
    }
    return best;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      best = math.max(best, longestStreak(habit));
    }
    return best;
  }

  int totalCheckInsFor(Habit habit) => _completedByHabit[habit.id]?.length ?? 0;

  /// How many of the last [days] days this habit has existed (inclusive of today).
  int recentActiveDaysFor(Habit habit, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      final day = addDays(_today, -i);
      if (!day.isBefore(habit.createdOn)) count++;
    }
    return count;
  }

  /// Completed check-ins among the last [days] days (inclusive of today).
  int recentCompletionsFor(Habit habit, int days) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      final day = addDays(_today, -i);
      if (!day.isBefore(habit.createdOn) && isCompletedOn(habit.id, day)) {
        count++;
      }
    }
    return count;
  }

  /// The seven days ending today, oldest first.
  List<DayProgress> get lastSevenDays {
    return List<DayProgress>.generate(7, (index) {
      final day = addDays(_today, index - 6);
      final total = habitsActiveOn(day).length;
      return DayProgress(
        date: day,
        completed: completedCountOn(day),
        total: total,
      );
    }, growable: false);
  }

  int get weeklyCompleted {
    var total = 0;
    for (final day in lastSevenDays) {
      total += day.completed;
    }
    return total;
  }

  int get weeklyPossible {
    var total = 0;
    for (final day in lastSevenDays) {
      total += day.total;
    }
    return total;
  }

  double get weeklyRate =>
      weeklyPossible == 0 ? 0 : weeklyCompleted / weeklyPossible;

  int get perfectDaysThisWeek {
    var count = 0;
    for (final day in lastSevenDays) {
      if (day.isPerfect) count++;
    }
    return count;
  }
}
