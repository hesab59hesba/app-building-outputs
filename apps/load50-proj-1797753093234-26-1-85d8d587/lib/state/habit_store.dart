import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({
    Iterable<Habit>? habits,
    DateTime Function()? clock,
  })  : _clock = clock ?? DateTime.now,
        _habits = List<Habit>.from(habits ?? const <Habit>[]);

  factory HabitStore.seeded({DateTime Function()? clock}) {
    final now = (clock ?? DateTime.now)();
    final today = dateOnly(now);
    DateTime ago(int days) => today.subtract(Duration(days: days));
    return HabitStore(
      clock: clock,
      habits: [
        Habit(
          id: 'water',
          name: 'Drink water',
          emoji: '💧',
          colorIndex: 1,
          completions: [ago(1), ago(2), ago(3), ago(4), ago(6)],
        ),
        Habit(
          id: 'read',
          name: 'Read 10 pages',
          emoji: '📚',
          colorIndex: 2,
          completions: [ago(1), ago(2), ago(3), ago(5)],
        ),
        Habit(
          id: 'move',
          name: 'Move for 20 minutes',
          emoji: '🏃',
          colorIndex: 3,
          completions: [ago(2), ago(4)],
        ),
        Habit(
          id: 'pause',
          name: 'Take a mindful pause',
          emoji: '🧘',
          colorIndex: 0,
          completions: [ago(1), ago(2), ago(3), ago(4), ago(5), ago(6)],
        ),
      ],
    );
  }

  final DateTime Function() _clock;
  final List<Habit> _habits;
  int _idCounter = 0;

  DateTime get now => _clock();
  DateTime get today => dateOnly(now);
  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;

  int doneCount(DateTime date) =>
      _habits.where((habit) => habit.isDone(date)).length;

  double completionFor(DateTime date) =>
      _habits.isEmpty ? 0 : doneCount(date) / _habits.length;

  int get todayDone => doneCount(today);
  int get todayTotal => _habits.length;
  bool get allDoneToday => _habits.isNotEmpty && todayDone == _habits.length;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCheckIns);

  int get bestStreakOverall => _habits.fold(
        0,
        (best, habit) => best > bestStreak(habit) ? best : bestStreak(habit),
      );

  List<DateTime> get lastSevenDays => [
        for (var i = 6; i >= 0; i--)
          today.subtract(Duration(days: i)),
      ];

  void toggle(Habit habit, {DateTime? date}) {
    final day = date ?? today;
    habit.setDone(day, !habit.isDone(day));
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${_clock().microsecondsSinceEpoch}-${_idCounter++}',
        name: name.trim(),
        emoji: emoji,
        colorIndex: colorIndex,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.colorIndex = colorIndex;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void resetDay([DateTime? date]) {
    final day = date ?? today;
    for (final habit in _habits) {
      habit.setDone(day, false);
    }
    notifyListeners();
  }

  void clearAll() {
    _habits.clear();
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var day = today;
    if (!habit.isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (habit.isDone(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreak(Habit habit) {
    final days = habit.completionKeys.map(parseDayKey).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      if (previous != null && day.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }
}
