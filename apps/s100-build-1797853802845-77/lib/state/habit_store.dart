import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seedSampleHabits();
  }

  final List<Habit> _habits = <Habit>[];
  bool _hideCompleted = false;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hideCompleted => _hideCompleted;
  int get totalCount => _habits.length;
  int get completedToday => _habits.where((habit) => habit.isDoneToday).length;
  bool get allDone => _habits.isNotEmpty && completedToday == totalCount;
  double get todayProgress => totalCount == 0 ? 0 : completedToday / totalCount;

  List<Habit> get visibleHabits {
    if (!_hideCompleted) return habits;
    return List<Habit>.unmodifiable(
      _habits.where((habit) => !habit.isDoneToday),
    );
  }

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.completedDays.length);

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = longestStreakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  void toggle(Habit habit) {
    final key = Habit.dayKey(DateTime.now());
    if (!habit.completedDays.add(key)) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: '${now.microsecondsSinceEpoch}-${_habits.length}',
        name: trimmed,
        emoji: emoji,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void setHideCompleted(bool value) {
    if (_hideCompleted == value) return;
    _hideCompleted = value;
    notifyListeners();
  }

  void resetToday() {
    final key = Habit.dayKey(DateTime.now());
    for (final habit in _habits) {
      habit.completedDays.remove(key);
    }
    notifyListeners();
  }

  void resetAll() {
    _habits.clear();
    notifyListeners();
  }

  void restoreSamples() {
    _habits.clear();
    _seedSampleHabits();
    notifyListeners();
  }

  int streakFor(Habit habit) {
    var day = DateTime.now();
    if (!habit.isDoneOn(day)) {
      day = _previousDay(day);
      if (!habit.isDoneOn(day)) return 0;
    }
    var count = 0;
    while (habit.isDoneOn(day)) {
      count++;
      day = _previousDay(day);
    }
    return count;
  }

  int longestStreakFor(Habit habit) {
    if (habit.completedDays.isEmpty) return 0;
    final days = habit.completedDays.map(_parseDayKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
        if (run > best) best = run;
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  List<DayProgress> weekProgress() {
    final today = DateTime.now();
    return List<DayProgress>.generate(7, (index) {
      final date = DateTime(today.year, today.month, today.day - (6 - index));
      final completed = _habits.where((habit) => habit.isDoneOn(date)).length;
      return DayProgress(date: date, completed: completed, total: _habits.length);
    });
  }

  void _seedSampleHabits() {
    final now = DateTime.now();

    Habit sample(
      String name,
      String emoji,
      int pastDays, {
      bool doneToday = false,
    }) {
      final habit = Habit(
        id: '${now.microsecondsSinceEpoch}-$name',
        name: name,
        emoji: emoji,
        createdAt: DateTime(now.year, now.month, now.day - pastDays),
      );
      for (var offset = 1; offset <= pastDays; offset++) {
        habit.completedDays.add(
          Habit.dayKey(DateTime(now.year, now.month, now.day - offset)),
        );
      }
      if (doneToday) {
        habit.completedDays.add(Habit.dayKey(now));
      }
      return habit;
    }

    _habits.addAll(<Habit>[
      sample('Drink a glass of water', '💧', 3, doneToday: true),
      sample('Take a ten minute walk', '🚶', 5),
      sample('Read five pages', '📖', 1),
      sample('One screen free minute', '🌿', 0),
    ]);
  }

  DateTime _previousDay(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);

  DateTime _parseDayKey(String key) {
    final parts = key.split('-');
    return DateTime.utc(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}
