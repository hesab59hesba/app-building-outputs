import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore();

  factory HabitStore.seeded({DateTime? today}) {
    final store = HabitStore();
    final anchor = Habit.dateOnly(today ?? DateTime.now());

    Habit build(
      String name,
      String emoji,
      int colorIndex,
      List<int> completedOffsets,
    ) {
      final completed = <String>{
        for (final offset in completedOffsets)
          Habit.keyFor(
            DateTime(anchor.year, anchor.month, anchor.day - offset),
          ),
      };
      return Habit(
        id: 'habit-${store._nextId++}',
        name: name,
        emoji: emoji,
        colorIndex: colorIndex,
        createdAt: DateTime(anchor.year, anchor.month, anchor.day - 30),
        completedDays: completed,
      );
    }

    store._habits.addAll(<Habit>[
      build('Drink water', '💧', 0, <int>[0, 1, 2, 3, 4, 5]),
      build('Move for 20 minutes', '🚶', 4, <int>[1, 2, 4]),
      build('Read 10 pages', '📖', 1, <int>[0, 1, 3]),
      build('Tidy your desk', '🧹', 2, <int>[2, 5, 6]),
    ]);
    return store;
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => Habit.dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get completedToday =>
      _habits.where((habit) => habit.isDoneOn(today)).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCompletions);

  double get weekProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    final completed = _habits.fold<int>(
      0,
      (sum, habit) => sum + habit.completionsInLastDays(today, 7),
    );
    return completed / (_habits.length * 7);
  }

  List<DaySummary> get lastSevenDays {
    final end = today;
    return <DaySummary>[
      for (var offset = 6; offset >= 0; offset--)
        () {
          final date = DateTime(end.year, end.month, end.day - offset);
          final completed =
              _habits.where((habit) => habit.isDoneOn(date)).length;
          return DaySummary(
            date: date,
            completed: completed,
            total: _habits.length,
          );
        }(),
    ];
  }

  bool addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return false;
    }
    _habits.insert(
      0,
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        colorIndex: colorIndex,
        createdAt: today,
      ),
    );
    notifyListeners();
    return true;
  }

  void toggle(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index].toggleOn(today);
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }
}
