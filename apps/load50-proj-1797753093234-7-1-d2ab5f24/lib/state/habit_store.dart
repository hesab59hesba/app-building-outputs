import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/app_dates.dart';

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

  bool get isComplete => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _habits.addAll(const <Habit>[
      Habit(id: 'water', name: 'Drink water', emoji: '💧'),
      Habit(id: 'walk', name: 'Walk 20 minutes', emoji: '🚶'),
      Habit(id: 'read', name: 'Read 10 pages', emoji: '📖'),
    ]);

    final DateTime today = AppDates.dayOnly(DateTime.now());
    _markDone('water', today);
    _markDone('read', today);

    final DateTime yesterday = today.subtract(const Duration(days: 1));
    _markDone('water', yesterday);
    _markDone('walk', yesterday);
    _markDone('read', yesterday);

    final DateTime twoDaysAgo = today.subtract(const Duration(days: 2));
    _markDone('water', twoDaysAgo);
    _markDone('walk', twoDaysAgo);

    final DateTime threeDaysAgo = today.subtract(const Duration(days: 3));
    _markDone('walk', threeDaysAgo);
    _markDone('read', threeDaysAgo);

    _markDone('water', today.subtract(const Duration(days: 4)));

    final DateTime sixDaysAgo = today.subtract(const Duration(days: 6));
    _markDone('water', sixDaysAgo);
    _markDone('walk', sixDaysAgo);
    _markDone('read', sixDaysAgo);
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  bool isDone(Habit habit, DateTime date) {
    return _completions[habit.id]?.contains(AppDates.key(date)) ?? false;
  }

  int completedOn(DateTime date) {
    return _habits.where((Habit habit) => isDone(habit, date)).length;
  }

  DayProgress progressOn(DateTime date) {
    return DayProgress(
      date: AppDates.dayOnly(date),
      completed: completedOn(date),
      total: _habits.length,
    );
  }

  void toggle(Habit habit, DateTime date) {
    final String dateKey = AppDates.key(date);
    final Set<String> doneDays =
        _completions.putIfAbsent(habit.id, () => <String>{});
    if (!doneDays.remove(dateKey)) {
      doneDays.add(dateKey);
    }
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit_${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits.removeAt(index);
    _completions.remove(habit.id);
    notifyListeners();
  }

  List<DayProgress> lastDays(int count) {
    final DateTime today = AppDates.dayOnly(DateTime.now());
    return List<DayProgress>.generate(count, (int index) {
      final DateTime day = today.subtract(Duration(days: count - 1 - index));
      return progressOn(day);
    });
  }

  double completionRateFor(Habit habit, int days) {
    if (days <= 0) {
      return 0;
    }
    final DateTime today = AppDates.dayOnly(DateTime.now());
    int done = 0;
    for (int index = 0; index < days; index++) {
      if (isDone(habit, today.subtract(Duration(days: index)))) {
        done++;
      }
    }
    return done / days;
  }

  double weeklyCompletionRate() {
    if (_habits.isEmpty) {
      return 0;
    }
    final List<DayProgress> days = lastDays(7);
    final int completed =
        days.fold<int>(0, (int sum, DayProgress day) => sum + day.completed);
    final int possible = _habits.length * 7;
    return possible == 0 ? 0 : completed / possible;
  }

  int perfectDaysThisWeek() {
    return lastDays(7).where((DayProgress day) => day.isComplete).length;
  }

  void _markDone(String habitId, DateTime date) {
    _completions.putIfAbsent(habitId, () => <String>{}).add(AppDates.key(date));
  }
}
