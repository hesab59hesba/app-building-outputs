import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

/// In-memory source of truth for habits and their check-in history.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock, bool seed = true})
      : _clock = clock ?? DateTime.now {
    if (seed) {
      _seedHabits();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;
  Habit? _lastDeleted;
  int? _lastDeletedIndex;

  DateTime get currentTime => _clock();
  DateTime get today => dateOnly(_clock());
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  List<Habit> habitsScheduledOn(DateTime day) {
    final date = dateOnly(day);
    return <Habit>[
      for (final habit in _habits)
        if (habit.isScheduledOn(date)) habit,
    ];
  }

  int completedCountOn(DateTime day) {
    return habitsScheduledOn(day)
        .where((habit) => habit.isCompletedOn(day))
        .length;
  }

  double completionRateOn(DateTime day) {
    final scheduled = habitsScheduledOn(day);
    if (scheduled.isEmpty) {
      return 0;
    }
    final completed =
        scheduled.where((habit) => habit.isCompletedOn(day)).length;
    return completed / scheduled.length;
  }

  /// Toggles [habitId] for [day] (today by default) and returns the new state.
  bool toggleCompletion(String habitId, [DateTime? day]) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index < 0) {
      return false;
    }
    final target = dateOnly(day ?? today);
    final habit = _habits[index];
    final updated = Set<String>.of(habit.completedDates);
    final key = habitDateKey(target);
    final bool nowCompleted;
    if (updated.remove(key)) {
      nowCompleted = false;
    } else {
      updated.add(key);
      nowCompleted = true;
    }
    _habits[index] = habit.copyWith(completedDates: updated);
    notifyListeners();
    return nowCompleted;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
    required Set<int> days,
  }) {
    assert(days.isNotEmpty, 'A habit needs at least one scheduled day.');
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      color: color,
      days: days,
      completedDates: const <String>{},
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required IconData icon,
    required Color color,
    required Set<int> days,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      icon: icon,
      color: color,
      days: days,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _lastDeleted = _habits.removeAt(index);
    _lastDeletedIndex = index;
    notifyListeners();
  }

  /// Restores the most recently deleted habit in its original position.
  void undoDelete() {
    final habit = _lastDeleted;
    if (habit == null) {
      return;
    }
    var index = _lastDeletedIndex ?? _habits.length;
    if (index < 0) {
      index = 0;
    } else if (index > _habits.length) {
      index = _habits.length;
    }
    _habits.insert(index, habit);
    _lastDeleted = null;
    _lastDeletedIndex = null;
    notifyListeners();
  }

  /// Number of consecutive scheduled days completed, counting back from today.
  ///
  /// When today is scheduled but not finished yet, the run through yesterday
  /// still counts so an in-progress day never breaks a streak.
  int currentStreak(Habit habit) {
    var cursor = today;
    if (habit.isScheduledOn(cursor) && !habit.isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    for (var guard = 0; guard < 3660; guard++) {
      if (cursor.isBefore(habit.createdAt)) {
        break;
      }
      if (habit.isScheduledOn(cursor)) {
        if (habit.isCompletedOn(cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completedDates.length;
    }
    return total;
  }

  /// Daily completion summaries, ordered oldest to newest, ending today.
  List<DayProgress> lastDays(int count) {
    final end = today;
    return <DayProgress>[
      for (var offset = count - 1; offset >= 0; offset--)
        _progressFor(addDays(end, -offset)),
    ];
  }

  DayProgress _progressFor(DateTime day) {
    final scheduled = habitsScheduledOn(day);
    final completed =
        scheduled.where((habit) => habit.isCompletedOn(day)).length;
    return DayProgress(
        date: day, completed: completed, total: scheduled.length);
  }

  void _seedHabits() {
    final start = addDays(today, -28);
    const allDays = <int>{1, 2, 3, 4, 5, 6, 7};

    void seed({
      required String name,
      required IconData icon,
      required Color color,
      required List<int> completedDaysAgo,
    }) {
      final completions = <String>{
        for (final offset in completedDaysAgo)
          habitDateKey(addDays(today, -offset)),
      };
      _habits.add(
        Habit(
          id: 'habit-${_nextId++}',
          name: name,
          icon: icon,
          color: color,
          days: allDays,
          completedDates: completions,
          createdAt: start,
        ),
      );
    }

    seed(
      name: 'Morning stretch',
      icon: Icons.self_improvement_rounded,
      color: const Color(0xFF00796B),
      completedDaysAgo: const <int>[0, 1, 2, 3, 5],
    );
    seed(
      name: 'Drink 8 glasses of water',
      icon: Icons.water_drop_rounded,
      color: const Color(0xFF2F6BB3),
      completedDaysAgo: const <int>[0, 1, 2, 4, 5, 6],
    );
    seed(
      name: 'Read 10 pages',
      icon: Icons.menu_book_rounded,
      color: const Color(0xFFA86400),
      completedDaysAgo: const <int>[1, 2, 3, 5],
    );
    seed(
      name: 'Evening walk',
      icon: Icons.directions_walk_rounded,
      color: const Color(0xFF6750A4),
      completedDaysAgo: const <int>[1, 3, 4, 6],
    );
  }
}
