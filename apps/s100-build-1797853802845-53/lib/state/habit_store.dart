import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../util/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dateOnly(_clock());

  int get totalHabits => _habits.length;

  int get todayCompleted => completedOn(today);

  int get todayRemaining => totalHabits - todayCompleted;

  bool get allDoneToday => totalHabits > 0 && todayRemaining == 0;

  double get todayRate =>
      totalHabits == 0 ? 0 : todayCompleted / totalHabits;

  int get totalCompletions {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completedDates.length;
    }
    return total;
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

  bool isCompleted(Habit habit, DateTime date) =>
      habit.completedDates.contains(dateKey(date));

  int completedOn(DateTime date) {
    final key = dateKey(date);
    var count = 0;
    for (final habit in _habits) {
      if (habit.completedDates.contains(key)) {
        count++;
      }
    }
    return count;
  }

  double completionRate(DateTime date) =>
      totalHabits == 0 ? 0 : completedOn(date) / totalHabits;

  void toggle(Habit habit, DateTime date) {
    final key = dateKey(date);
    if (!habit.completedDates.remove(key)) {
      habit.completedDates.add(key);
    }
    notifyListeners();
  }

  void completeAllToday() {
    final key = dateKey(today);
    var changed = false;
    for (final habit in _habits) {
      if (habit.completedDates.add(key)) {
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji.isEmpty ? '✅' : emoji,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  Habit removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
    return habit;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var cursor = today;
    if (!isCompleted(habit, cursor)) {
      cursor = previousDay(cursor);
    }
    var streak = 0;
    while (isCompleted(habit, cursor)) {
      streak++;
      cursor = previousDay(cursor);
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedDates.isEmpty) {
      return 0;
    }
    final dates = habit.completedDates
        .map((key) => DateTime.parse('${key}T00:00:00Z'))
        .toList()
      ..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      final gap = dates[i].difference(dates[i - 1]).inDays;
      if (gap == 1) {
        run++;
        if (run > best) {
          best = run;
        }
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  void _seed() {
    const seeds = <({String name, String emoji})>[
      (name: 'Drink water', emoji: '💧'),
      (name: 'Move for 20 minutes', emoji: '🏃'),
      (name: 'Read 10 pages', emoji: '📚'),
      (name: 'Meditate', emoji: '🧘'),
      (name: 'Lights out by 11', emoji: '😴'),
    ];

    final start = today;
    for (var i = 0; i < seeds.length; i++) {
      final habit = Habit(
        id: 'habit-${_nextId++}',
        name: seeds[i].name,
        emoji: seeds[i].emoji,
        createdAt: DateTime(start.year, start.month, start.day - 28),
      );
      for (var back = 1; back <= 8; back++) {
        if ((i + back) % 4 != 0) {
          habit.completedDates.add(
            dateKey(DateTime(start.year, start.month, start.day - back)),
          );
        }
      }
      _habits.add(habit);
    }
  }
}
