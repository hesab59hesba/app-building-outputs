import 'package:flutter/material.dart';

import '../data/palette.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded({DateTime? now}) {
    _seed(now ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  int get bestStreak {
    var best = 0;
    final today = DateTime.now();
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int completionsOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  double completionRate(int days, DateTime today) {
    if (_habits.isEmpty || days <= 0) {
      return 0;
    }
    var completed = 0;
    for (final habit in _habits) {
      completed += habit.completionsInLast(days, today);
    }
    return completed / (_habits.length * days);
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        color: color,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.removeWhere((entry) => entry.id == habit.id);
    notifyListeners();
  }

  void _seed(DateTime now) {
    const samples = <(String, String)>[
      ('Drink water', '💧'),
      ('Read 10 pages', '📖'),
      ('Move for 20 minutes', '🏃'),
      ('Tidy up', '🧹'),
    ];

    for (var index = 0; index < samples.length; index++) {
      final sample = samples[index];
      final habit = Habit(
        id: 'seed-$index',
        name: sample.$1,
        emoji: sample.$2,
        color: habitPalette[index % habitPalette.length],
        createdAt: now.subtract(const Duration(days: 30)),
      );
      for (var back = 1; back < 7; back++) {
        if ((back + index) % 3 != 0) {
          habit.completedDays.add(
            startOfDay(now.subtract(Duration(days: back))),
          );
        }
      }
      _habits.add(habit);
    }

    _habits.first.completedDays.add(startOfDay(now));
  }
}
