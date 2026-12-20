import 'dart:math' as math;

import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.tone,
    Set<String>? completions,
  }) : _completions = completions ?? <String>{};

  final String id;
  String name;
  IconData icon;
  final int tone;
  final Set<String> _completions;

  static String keyFor(DateTime day) {
    final String year = day.year.toString().padLeft(4, '0');
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '$year-$month-$date';
  }

  bool isDone(DateTime day) => _completions.contains(keyFor(day));

  void markDone(DateTime day) => _completions.add(keyFor(day));

  void toggle(DateTime day) {
    final String key = keyFor(day);
    if (!_completions.add(key)) {
      _completions.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var day = DateTime(today.year, today.month, today.day);
    if (!isDone(day)) {
      day = DateTime(day.year, day.month, day.day - 1);
    }
    var count = 0;
    while (isDone(day)) {
      count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  int completionsOnDays(List<DateTime> days) {
    return days.where(isDone).length;
  }

  int get totalCheckIns => _completions.length;
}

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seedHabits();
    }
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => DateTime.now();

  int get totalHabits => _habits.length;

  int get doneToday => _habits.where((habit) => habit.isDone(today)).length;

  bool get allDoneToday => _habits.isNotEmpty && doneToday == totalHabits;

  double get todayProgress {
    if (totalHabits == 0) {
      return 0;
    }
    return doneToday / totalHabits;
  }

  List<DateTime> get lastSevenDays {
    final DateTime now = today;
    return List<DateTime>.generate(7, (index) {
      return DateTime(now.year, now.month, now.day - (6 - index));
    });
  }

  int completionsOn(DateTime day) {
    return _habits.where((habit) => habit.isDone(day)).length;
  }

  int get checkInsThisWeek {
    return lastSevenDays.fold<int>(
      0,
      (sum, day) => sum + completionsOn(day),
    );
  }

  double get weeklyConsistency {
    if (_habits.isEmpty) {
      return 0;
    }
    return checkInsThisWeek / (_habits.length * 7);
  }

  int get bestCurrentStreak {
    return _habits.fold<int>(
      0,
      (best, habit) => math.max(best, habit.currentStreak(today)),
    );
  }

  void toggle(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  Habit addHabit({required String name, required IconData icon}) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      tone: _habits.length % 3,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int removeHabit(Habit habit) {
    final int index = _habits.indexOf(habit);
    if (index != -1) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(int index, Habit habit) {
    final int safeIndex = index < 0
        ? 0
        : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seedHabits() {
    final List<(String, IconData)> seeds = <(String, IconData)>[
      ('Drink water', Icons.water_drop_outlined),
      ('Read 20 minutes', Icons.menu_book_outlined),
      ('Move your body', Icons.directions_run),
      ('Meditate', Icons.self_improvement),
    ];
    final DateTime now = DateTime.now();

    for (var i = 0; i < seeds.length; i++) {
      final Habit habit = Habit(
        id: 'habit-${_nextId++}',
        name: seeds[i].$1,
        icon: seeds[i].$2,
        tone: i % 3,
      );
      for (var offset = 1; offset <= 20; offset++) {
        if ((offset + i) % 4 != 0) {
          habit.markDone(DateTime(now.year, now.month, now.day - offset));
        }
      }
      _habits.add(habit);
    }
  }
}
