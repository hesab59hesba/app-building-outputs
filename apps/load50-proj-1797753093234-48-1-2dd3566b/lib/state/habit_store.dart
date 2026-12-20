import 'package:flutter/material.dart';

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
  bool get isToday => dayKey(date) == dayKey(DateTime.now());
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  int get habitCount => _habits.length;
  bool get isEmpty => _habits.isEmpty;

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  bool nameExists(String name, {String? exceptId}) {
    final normalized = name.trim().toLowerCase();
    return _habits.any(
      (habit) =>
          habit.id != exceptId && habit.name.trim().toLowerCase() == normalized,
    );
  }

  Habit? addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || nameExists(trimmed)) return null;
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: trimmed,
      icon: icon,
      color: color,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    habit
      ..name = trimmed
      ..icon = icon
      ..color = color;
    notifyListeners();
  }

  int deleteHabit(Habit habit) {
    final index = _habits.indexOf(habit);
    if (index >= 0) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) return;
    final safeIndex = index < 0
        ? 0
        : index > _habits.length
        ? _habits.length
        : index;
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  bool toggleCompletion(Habit habit, {DateTime? day}) {
    final key = dayKey(day ?? DateTime.now());
    final completed = !habit.completions.remove(key);
    if (completed) habit.completions.add(key);
    notifyListeners();
    return completed;
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  double completionOn(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedOn(day) / _habits.length;
  }

  int weeklyCheckIns() {
    final today = dateOnly(DateTime.now());
    var total = 0;
    for (var offset = 0; offset < 7; offset++) {
      total += completedOn(addDays(today, -offset));
    }
    return total;
  }

  double weeklyCompletion() {
    if (_habits.isEmpty) return 0;
    return weeklyCheckIns() / (_habits.length * 7);
  }

  int daysShownUpThisWeek() {
    final today = dateOnly(DateTime.now());
    var days = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (completedOn(addDays(today, -offset)) > 0) days++;
    }
    return days;
  }

  int perfectDaysThisWeek() {
    if (_habits.isEmpty) return 0;
    final today = dateOnly(DateTime.now());
    var days = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (completedOn(addDays(today, -offset)) == _habits.length) days++;
    }
    return days;
  }

  int weeklyCountFor(Habit habit) {
    final today = dateOnly(DateTime.now());
    var total = 0;
    for (var offset = 0; offset < 7; offset++) {
      if (habit.isCompletedOn(addDays(today, -offset))) total++;
    }
    return total;
  }

  List<DayProgress> recentDays([int count = 7]) {
    final today = dateOnly(DateTime.now());
    return List<DayProgress>.generate(count, (index) {
      final date = addDays(today, index - count + 1);
      return DayProgress(
        date: date,
        completed: completedOn(date),
        total: _habits.length,
      );
    });
  }

  int currentStreak(Habit habit) {
    var cursor = dateOnly(DateTime.now());
    if (!habit.isCompletedOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (habit.isCompletedOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completions.isEmpty) return 0;
    final dates = habit.completions.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var index = 1; index < dates.length; index++) {
      if (dates[index].difference(dates[index - 1]).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }

  int longestActiveStreak() {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<Habit> habitsByStreak() {
    final sorted = List<Habit>.of(_habits);
    sorted.sort((a, b) {
      final streakCompare = currentStreak(b).compareTo(currentStreak(a));
      if (streakCompare != 0) return streakCompare;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return sorted;
  }

  void _seed() {
    final today = dateOnly(DateTime.now());

    final water = Habit(
      id: 'habit-${_nextId++}',
      name: 'Drink water',
      icon: Icons.water_drop_rounded,
      color: habitColorChoices[1],
      completions: <String>{
        for (var offset = 0; offset < 7; offset++) dayKey(addDays(today, -offset)),
      },
    );

    final walk = Habit(
      id: 'habit-${_nextId++}',
      name: 'Morning walk',
      icon: Icons.directions_walk_rounded,
      color: habitColorChoices[0],
      completions: <String>{
        for (var offset = 0; offset < 3; offset++) dayKey(addDays(today, -offset)),
      },
    );

    final read = Habit(
      id: 'habit-${_nextId++}',
      name: 'Read 10 pages',
      icon: Icons.auto_stories_rounded,
      color: habitColorChoices[2],
      completions: <String>{
        for (final offset in <int>[1, 2, 3, 5, 6])
          dayKey(addDays(today, -offset)),
      },
    );

    final journal = Habit(
      id: 'habit-${_nextId++}',
      name: 'Evening journal',
      icon: Icons.edit_note_rounded,
      color: habitColorChoices[3],
      completions: <String>{
        dayKey(addDays(today, -2)),
        dayKey(addDays(today, -4)),
      },
    );

    final stretch = Habit(
      id: 'habit-${_nextId++}',
      name: 'Stretch for five',
      icon: Icons.self_improvement_rounded,
      color: habitColorChoices[4],
    );

    _habits.addAll(<Habit>[water, walk, read, journal, stretch]);
  }
}
