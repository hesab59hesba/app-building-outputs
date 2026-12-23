import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../theme.dart';

Set<int> _weekdays() => {1, 2, 3, 4, 5};

/// In-memory habit state. Everything is seeded deterministically relative to
/// the current day so the app feels alive on first launch without networking.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  /// Habits due on [day], in the order they were created.
  List<Habit> habitsFor(DateTime day) =>
      _habits.where((habit) => habit.isScheduledOn(day)).toList();

  int scheduledCountOn(DateTime day) => habitsFor(day).length;

  int doneCountOn(DateTime day) =>
      habitsFor(day).where((habit) => habit.isDoneOn(day)).length;

  double completionRatioOn(DateTime day) {
    final scheduled = scheduledCountOn(day);
    if (scheduled == 0) return 0;
    return doneCountOn(day) / scheduled;
  }

  String _newId() => 'h${_nextId++}';

  void _seed() {
    final day = today;

    final water = Habit(
      id: _newId(),
      name: 'Drink 8 glasses of water',
      emoji: '💧',
      colorValue: kHabitPalette[0],
      days: _allDaysSet(),
      createdOn: day.subtract(const Duration(days: 24)),
    );
    for (var offset = 1; offset <= 6; offset++) {
      water.doneKeys.add(dayKey(day.subtract(Duration(days: offset))));
    }
    water.doneKeys.add(dayKey(day));

    final reading = Habit(
      id: _newId(),
      name: 'Read 10 pages',
      emoji: '📚',
      colorValue: kHabitPalette[2],
      days: _weekdays(),
      createdOn: day.subtract(const Duration(days: 18)),
    );
    for (final offset in [1, 2, 4, 7]) {
      final past = day.subtract(Duration(days: offset));
      if (reading.isScheduledOn(past)) {
        reading.doneKeys.add(dayKey(past));
      }
    }

    final stretch = Habit(
      id: _newId(),
      name: 'Morning stretch',
      emoji: '🧘',
      colorValue: kHabitPalette[3],
      days: _allDaysSet(),
      createdOn: day.subtract(const Duration(days: 9)),
    );
    for (final offset in [1, 2, 3, 5]) {
      stretch.doneKeys.add(dayKey(day.subtract(Duration(days: offset))));
    }

    _habits.addAll([water, reading, stretch]);
  }

  Set<int> _allDaysSet() => {for (var d = 1; d <= 7; d++) d};

  Habit addHabit({
    required String name,
    required String emoji,
    required int colorValue,
    required Set<int> days,
  }) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      emoji: emoji,
      colorValue: colorValue,
      days: days,
      createdOn: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required int colorValue,
    required Set<int> days,
  }) {
    final habit = _habits.where((item) => item.id == id).firstOrNull;
    if (habit == null) return;
    habit
      ..name = name.trim()
      ..emoji = emoji
      ..colorValue = colorValue
      ..days = Set<int>.from(days);
    notifyListeners();
  }

  /// Removes a habit and returns it (with the old index) so it can be undone.
  ({Habit habit, int index})? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return null;
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((item) => item.id == habit.id)) return;
    final at = index.clamp(0, _habits.length);
    _habits.insert(at, habit);
    notifyListeners();
  }

  /// Toggles a check-in and returns true when the habit is now completed.
  bool toggleDone(Habit habit, DateTime day) {
    final key = dayKey(day);
    final nowDone = !habit.doneKeys.contains(key);
    if (nowDone) {
      habit.doneKeys.add(key);
    } else {
      habit.doneKeys.remove(key);
    }
    notifyListeners();
    return nowDone;
  }

  /// Number of consecutive scheduled days completed, ending today.
  /// If today is still open, the streak is counted up to yesterday.
  int streakFor(Habit habit) {
    final day = today;
    var streak = 0;
    for (var offset = 0; offset < 400; offset++) {
      final cursor = day.subtract(Duration(days: offset));
      if (cursor.isBefore(habit.createdOn)) break;
      if (!habit.isScheduledOn(cursor)) continue;
      if (habit.isDoneOn(cursor)) {
        streak++;
        continue;
      }
      if (offset == 0) continue;
      break;
    }
    return streak;
  }

  /// Completion for each of the last seven days, oldest first, ending today.
  List<DayProgress> lastSevenDays() {
    final day = today;
    return [
      for (var offset = 6; offset >= 0; offset--)
        () {
          final cursor = day.subtract(Duration(days: offset));
          return DayProgress(
            day: cursor,
            done: doneCountOn(cursor),
            scheduled: scheduledCountOn(cursor),
          );
        }(),
    ];
  }

  /// Highest streak among all habits, used for a small summary line.
  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = streakFor(habit);
      if (value > best) best = value;
    }
    return best;
  }
}
