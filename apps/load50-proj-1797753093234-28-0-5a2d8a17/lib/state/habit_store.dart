import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';

class DaySnapshot {
  final DateTime date;
  final int completed;
  final int total;

  const DaySnapshot({
    required this.date,
    required this.completed,
    required this.total,
  });

  double get ratio => total == 0 ? 0 : completed / total;
  bool get isPerfect => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today}) : _today = dateOnly(today ?? DateTime.now()) {
    _seedStarterHabits();
  }

  final DateTime _today;
  final List<Habit> _habits = [];
  int _nextId = 0;

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  List<Habit> habitsFor(DayPart part) =>
      _habits.where((habit) => habit.dayPart == part).toList(growable: false);

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  List<DateTime> recentDays(int count) {
    return List<DateTime>.generate(
      count,
      (index) => addDays(_today, -(count - 1 - index)),
      growable: false,
    );
  }

  List<DateTime> get lastSevenDays => recentDays(7);

  List<DaySnapshot> lastDays(int count) {
    final days = recentDays(count);
    return [
      for (final day in days)
        DaySnapshot(
          date: day,
          completed: _habits.where((habit) => habit.isCompletedOn(day)).length,
          total: _habits.length,
        ),
    ];
  }

  int get weekCompleted =>
      _habits.fold(0, (sum, habit) => sum + habit.completionsIn(lastSevenDays));

  int get weekTotal => _habits.length * lastSevenDays.length;

  double get weekRate => weekTotal == 0 ? 0 : weekCompleted / weekTotal;

  int get perfectDaysThisWeek =>
      lastDays(7).where((snapshot) => snapshot.isPerfect).length;

  int streakFor(Habit habit) => habit.currentStreak(_today);

  Habit? get leadingHabit {
    Habit? leader;
    var best = -1;
    for (final habit in _habits) {
      final streak = habit.currentStreak(_today);
      if (streak > best) {
        best = streak;
        leader = habit;
      }
    }
    return leader;
  }

  int weekCompletionsFor(Habit habit) => habit.completionsIn(lastSevenDays);

  void toggleHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    final habit = _habits[index];
    final updated = Set<String>.from(habit.completedDates);
    final key = dateKey(_today);
    if (!updated.add(key)) {
      updated.remove(key);
    }
    _habits[index] = habit.copyWith(completedDates: updated);
    notifyListeners();
  }

  void addHabit(HabitDraft draft) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        title: draft.title,
        icon: draft.icon,
        colorIndex: draft.colorIndex % HabitPalette.count,
        dayPart: draft.dayPart,
        createdAt: _today,
        completedDates: <String>{},
      ),
    );
    notifyListeners();
  }

  void updateHabit(String id, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      title: draft.title,
      icon: draft.icon,
      colorIndex: draft.colorIndex % HabitPalette.count,
      dayPart: draft.dayPart,
    );
    notifyListeners();
  }

  Habit? deleteHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  void _seedStarterHabits() {
    _seedHabit(
      title: 'Drink a glass of water',
      icon: Icons.water_drop_rounded,
      colorIndex: 5,
      dayPart: DayPart.morning,
      daysAgo: {
        0,
        1,
        2,
        3,
        4,
        5,
        6,
        7,
        8,
        9,
        10,
        12,
        13,
        15,
        16,
        17,
        18,
        19,
        21,
        23,
        24,
        26
      },
    );
    _seedHabit(
      title: 'Stretch for 10 minutes',
      icon: Icons.self_improvement_rounded,
      colorIndex: 4,
      dayPart: DayPart.morning,
      daysAgo: {
        0,
        1,
        2,
        3,
        4,
        5,
        7,
        8,
        9,
        10,
        12,
        13,
        14,
        16,
        17,
        18,
        21,
        23,
        24
      },
    );
    _seedHabit(
      title: 'Read 20 pages',
      icon: Icons.menu_book_rounded,
      colorIndex: 2,
      dayPart: DayPart.afternoon,
      daysAgo: {
        1,
        2,
        3,
        4,
        5,
        6,
        8,
        9,
        10,
        11,
        13,
        14,
        16,
        17,
        19,
        20,
        21,
        22,
        24,
        26
      },
    );
    _seedHabit(
      title: 'Walk outside',
      icon: Icons.directions_walk_rounded,
      colorIndex: 0,
      dayPart: DayPart.afternoon,
      daysAgo: {1, 2, 4, 5, 7, 9, 10, 13, 14, 17, 19, 21, 22, 24, 26, 27},
    );
    _seedHabit(
      title: 'Lights out by 11',
      icon: Icons.bedtime_rounded,
      colorIndex: 1,
      dayPart: DayPart.evening,
      daysAgo: {1, 2, 4, 5, 8, 9, 10, 11, 14, 16, 17, 20, 21, 22, 24, 25, 27},
    );
  }

  void _seedHabit({
    required String title,
    required IconData icon,
    required int colorIndex,
    required DayPart dayPart,
    required Set<int> daysAgo,
  }) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        title: title,
        icon: icon,
        colorIndex: colorIndex,
        dayPart: dayPart,
        createdAt: addDays(_today, -27),
        completedDates: {
          for (final offset in daysAgo) dateKey(addDays(_today, -offset)),
        },
      ),
    );
  }
}
