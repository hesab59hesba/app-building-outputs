import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../util/date_utils.dart';

class DayCompletion {
  const DayCompletion({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  List<Habit> get todayHabits => _habits
      .where((Habit habit) => habit.isScheduledOn(today))
      .toList(growable: false);

  int get completedToday =>
      todayHabits.where((Habit habit) => habit.isCompletedOn(today)).length;

  double get todayProgress {
    final int total = todayHabits.length;
    return total == 0 ? 0 : completedToday / total;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      best = math.max(best, habit.currentStreak(today));
    }
    return best;
  }

  int get totalCheckIns {
    int total = 0;
    for (final Habit habit in _habits) {
      total += habit.completions.length;
    }
    return total;
  }

  List<DayCompletion> get lastSevenDays {
    final DateTime end = today;
    return List<DayCompletion>.generate(7, (int index) {
      final DateTime day = end.subtract(Duration(days: 6 - index));
      final List<Habit> scheduled = _habits
          .where((Habit habit) => habit.isScheduledOn(day))
          .toList(growable: false);
      return DayCompletion(
        date: day,
        scheduled: scheduled.length,
        completed:
            scheduled.where((Habit habit) => habit.isCompletedOn(day)).length,
      );
    });
  }

  int get weeklyCompleted => lastSevenDays.fold(
      0, (int total, DayCompletion day) => total + day.completed);

  int get weeklyScheduled => lastSevenDays.fold(
      0, (int total, DayCompletion day) => total + day.scheduled);

  double get weeklyProgress {
    final int total = weeklyScheduled;
    return total == 0 ? 0 : weeklyCompleted / total;
  }

  void toggleHabit(Habit habit) {
    final DateTime day = today;
    if (!habit.completions.add(day)) {
      habit.completions.remove(day);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
    required HabitSchedule schedule,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      icon: icon,
      color: color,
      schedule: schedule,
      createdOn: today,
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
    required HabitSchedule schedule,
  }) {
    habit
      ..name = name
      ..icon = icon
      ..color = color
      ..schedule = schedule;
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final Habit habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void insertHabit(Habit habit, int index) {
    final int safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = today;
    final DateTime created = now.subtract(const Duration(days: 60));

    _habits.addAll(<Habit>[
      _seedHabit(
        id: 'seed-walk',
        name: 'Morning walk',
        icon: Icons.directions_walk_rounded,
        color: const Color(0xFF3D8B7D),
        schedule: HabitSchedule.everyDay,
        createdOn: created,
        today: now,
        offsets: const <int>{0, 1, 2, 3, 4, 5, 6, 7, 8, 9},
      ),
      _seedHabit(
        id: 'seed-water',
        name: 'Drink water',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF3A7CA5),
        schedule: HabitSchedule.everyDay,
        createdOn: created,
        today: now,
        offsets: const <int>{0, 1, 2, 4, 5, 7, 9, 10, 12},
      ),
      _seedHabit(
        id: 'seed-read',
        name: 'Read 20 pages',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF7A5BA6),
        schedule: HabitSchedule.everyDay,
        createdOn: created,
        today: now,
        offsets: const <int>{1, 2, 4, 5, 8, 10, 12, 14},
      ),
      _seedHabit(
        id: 'seed-stretch',
        name: 'Stretch for five minutes',
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFFC77D2E),
        schedule: HabitSchedule.weekdays,
        createdOn: created,
        today: now,
        offsets: const <int>{0, 2, 3, 5, 7, 8, 9, 10, 12},
      ),
      _seedHabit(
        id: 'seed-journal',
        name: 'Write one line',
        icon: Icons.edit_note_rounded,
        color: const Color(0xFFB65A5A),
        schedule: HabitSchedule.everyDay,
        createdOn: created,
        today: now,
        offsets: const <int>{2, 4, 6, 9, 11},
      ),
    ]);
  }

  Habit _seedHabit({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
    required HabitSchedule schedule,
    required DateTime createdOn,
    required DateTime today,
    required Set<int> offsets,
  }) {
    final Set<DateTime> completions = <DateTime>{};
    for (final int offset in offsets) {
      final DateTime day = today.subtract(Duration(days: offset));
      if (schedule.includes(day)) {
        completions.add(day);
      }
    }
    return Habit(
      id: id,
      name: name,
      icon: icon,
      color: color,
      schedule: schedule,
      createdOn: createdOn,
      completions: completions,
    );
  }
}
