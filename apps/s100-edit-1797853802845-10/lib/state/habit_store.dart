import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/date_format.dart';

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio {
    if (total == 0) {
      return 0.0;
    }
    return (completed / total).clamp(0.0, 1.0).toDouble();
  }

  bool get isPerfect => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll(_starterHabits());
    _seedHistory();
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _checkIns = <String, Set<String>>{};
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = streakFor(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required int toneIndex,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      icon: icon,
      toneIndex: toneIndex,
      createdOn: dateOnly(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required IconData icon,
    required int toneIndex,
  }) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      name: name,
      icon: icon,
      toneIndex: toneIndex,
    );
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((Habit item) => item.id == habit.id);
    for (final Set<String> checkIns in _checkIns.values) {
      checkIns.remove(habit.id);
    }
    notifyListeners();
  }

  bool isDone(Habit habit, [DateTime? date]) {
    final Set<String>? checkIns = _checkIns[dateKey(date ?? DateTime.now())];
    return checkIns?.contains(habit.id) ?? false;
  }

  void toggle(Habit habit, [DateTime? date]) {
    final String key = dateKey(date ?? DateTime.now());
    final Set<String> checkIns = _checkIns.putIfAbsent(
      key,
      () => <String>{},
    );
    if (!checkIns.remove(habit.id)) {
      checkIns.add(habit.id);
    }
    notifyListeners();
  }

  int completedOn(DateTime date) {
    final Set<String>? checkIns = _checkIns[dateKey(date)];
    if (checkIns == null) {
      return 0;
    }
    return _habits.where((Habit habit) => checkIns.contains(habit.id)).length;
  }

  int streakFor(Habit habit, {DateTime? end}) {
    DateTime day = dateOnly(end ?? DateTime.now());
    if (!isDone(habit, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (isDone(habit, day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int weekCountFor(Habit habit, {DateTime? end, int days = 7}) {
    final DateTime today = dateOnly(end ?? DateTime.now());
    int count = 0;
    for (int i = 0; i < days; i++) {
      if (isDone(habit, today.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }

  List<DaySummary> lastSevenDays({DateTime? end}) {
    final DateTime today = dateOnly(end ?? DateTime.now());
    return List<DaySummary>.generate(7, (int index) {
      final DateTime day = today.subtract(Duration(days: 6 - index));
      return DaySummary(
        date: day,
        completed: completedOn(day),
        total: _habitsOn(day).length,
      );
    });
  }

  List<Habit> _habitsOn(DateTime day) {
    final DateTime target = dateOnly(day);
    return _habits
        .where(
          (Habit habit) => !dateOnly(habit.createdOn).isAfter(target),
        )
        .toList(growable: false);
  }

  void _seedHistory() {
    final DateTime today = dateOnly(DateTime.now());
    const List<List<bool>> patterns = <List<bool>>[
      <bool>[true, true, true, true],
      <bool>[true, false, true, true],
      <bool>[true, true, false, true],
      <bool>[true, false, true, false],
      <bool>[true, true, true, false],
      <bool>[true, true, false, true],
    ];

    for (int offset = 1; offset <= patterns.length; offset++) {
      final DateTime day = today.subtract(Duration(days: offset));
      final List<bool> pattern = patterns[offset - 1];
      for (int i = 0; i < _habits.length && i < pattern.length; i++) {
        if (pattern[i]) {
          _checkIns
              .putIfAbsent(dateKey(day), () => <String>{})
              .add(_habits[i].id);
        }
      }
    }
  }

  static List<Habit> _starterHabits() {
    final DateTime start = DateTime(2000, 1, 1);
    return <Habit>[
      Habit(
        id: 'seed-breathe',
        name: 'Take 10 slow breaths',
        icon: Icons.self_improvement,
        toneIndex: 0,
        createdOn: start,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Step outside for 10 minutes',
        icon: Icons.directions_walk,
        toneIndex: 1,
        createdOn: start,
      ),
      Habit(
        id: 'seed-water',
        name: 'Drink a glass of water',
        icon: Icons.water_drop_outlined,
        toneIndex: 2,
        createdOn: start,
      ),
      Habit(
        id: 'seed-unplug',
        name: 'Put the phone away for 10 minutes',
        icon: Icons.bedtime_outlined,
        toneIndex: 3,
        createdOn: start,
      ),
    ];
  }
}
