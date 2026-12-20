import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

@immutable
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.scheduled,
  });

  final DateTime date;
  final int completed;
  final int scheduled;

  double get rate => scheduled == 0 ? 0 : completed / scheduled;
  bool get isPerfect => scheduled > 0 && completed == scheduled;
}

class HabitTracker extends ChangeNotifier {
  HabitTracker({bool seed = true, DateTime? seedDate}) {
    if (seed) {
      _seed(seedDate ?? DateTime.now());
    }
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completed = <String, Set<String>>{};
  int _nextId = 1;

  Habit? _lastDeletedHabit;
  int _lastDeletedIndex = 0;
  Map<String, Set<String>> _lastDeletedHistory = <String, Set<String>>{};

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get canUndoDelete => _lastDeletedHabit != null;

  void _seed(DateTime anchor) {
    final today = dateOnly(anchor);
    final seeded = <Habit>[
      Habit(
        id: 'seed-water',
        title: 'Drink water',
        note: 'Eight glasses spread through the day',
        category: HabitCategory.hydration,
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
      ),
      Habit(
        id: 'seed-stretch',
        title: 'Morning stretch',
        note: 'Ten easy minutes to wake up',
        category: HabitCategory.movement,
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
      ),
      Habit(
        id: 'seed-read',
        title: 'Read 10 pages',
        note: 'A few pages still count',
        category: HabitCategory.reading,
        weekdays: const <int>{1, 2, 3, 4, 5, 6, 7},
      ),
      Habit(
        id: 'seed-winddown',
        title: 'Evening wind-down',
        note: 'Screens off by 10:30',
        category: HabitCategory.sleep,
        weekdays: const <int>{1, 2, 3, 4, 5},
      ),
    ];
    _habits.addAll(seeded);

    for (var daysAgo = 6; daysAgo >= 1; daysAgo--) {
      final day = addDays(today, -daysAgo);
      for (var index = 0; index < seeded.length; index++) {
        final habit = seeded[index];
        if (habit.isScheduledOn(day) && _seedWasDone(index, daysAgo)) {
          _mark(habit.id, day, true);
        }
      }
    }

    _mark('seed-water', today, true);
    _mark('seed-read', today, true);
  }

  bool _seedWasDone(int habitIndex, int daysAgo) {
    switch (habitIndex) {
      case 0:
        return true;
      case 1:
        return daysAgo != 1 && daysAgo != 4;
      case 2:
        return daysAgo != 4;
      default:
        return daysAgo.isEven;
    }
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  List<Habit> habitsForDay(DateTime day) =>
      _habits.where((habit) => habit.isScheduledOn(day)).toList(growable: false);

  bool isCompletedOn(String habitId, DateTime day) =>
      _completed[dayKey(day)]?.contains(habitId) ?? false;

  int completedCount(DateTime day) {
    var count = 0;
    for (final habit in _habits) {
      if (habit.isScheduledOn(day) && isCompletedOn(habit.id, day)) {
        count++;
      }
    }
    return count;
  }

  int scheduledCount(DateTime day) {
    var count = 0;
    for (final habit in _habits) {
      if (habit.isScheduledOn(day)) {
        count++;
      }
    }
    return count;
  }

  double completionRate(DateTime day) {
    final scheduled = scheduledCount(day);
    if (scheduled == 0) {
      return 0;
    }
    return completedCount(day) / scheduled;
  }

  void toggleCompletion(String habitId, DateTime day) {
    final habit = habitById(habitId);
    if (habit == null || !habit.isScheduledOn(day)) {
      return;
    }
    final date = dateOnly(day);
    final done = isCompletedOn(habitId, date);
    _mark(habitId, date, !done);
    notifyListeners();
  }

  Habit addHabit({
    required String title,
    String note = '',
    required HabitCategory category,
    required Set<int> weekdays,
  }) {
    final cleanedTitle = title.trim();
    if (cleanedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'A habit needs a name.');
    }
    if (weekdays.isEmpty) {
      throw ArgumentError.value(
        weekdays,
        'weekdays',
        'Pick at least one scheduled day.',
      );
    }
    final habit = Habit(
      id: 'habit-${_nextId++}',
      title: cleanedTitle,
      note: note.trim(),
      category: category,
      weekdays: weekdays,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit;
    notifyListeners();
  }

  bool deleteHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return false;
    }
    final removedHabit = _habits.removeAt(index);
    final removedHistory = <String, Set<String>>{};
    for (final key in _completed.keys.toList()) {
      final bucket = _completed[key]!;
      if (bucket.remove(removedHabit.id)) {
        removedHistory[key] = <String>{removedHabit.id};
        if (bucket.isEmpty) {
          _completed.remove(key);
        }
      }
    }
    _lastDeletedHabit = removedHabit;
    _lastDeletedIndex = index;
    _lastDeletedHistory = removedHistory;
    notifyListeners();
    return true;
  }

  bool undoDelete() {
    final habit = _lastDeletedHabit;
    if (habit == null) {
      return false;
    }
    var index = _lastDeletedIndex;
    if (index < 0) {
      index = 0;
    } else if (index > _habits.length) {
      index = _habits.length;
    }
    _habits.insert(index, habit);
    for (final entry in _lastDeletedHistory.entries) {
      _completed.putIfAbsent(entry.key, () => <String>{}).addAll(entry.value);
    }
    _lastDeletedHabit = null;
    _lastDeletedHistory = <String, Set<String>>{};
    notifyListeners();
    return true;
  }

  int currentStreak(Habit habit, {DateTime? asOf}) {
    var cursor = dateOnly(asOf ?? DateTime.now());
    var streak = 0;

    if (habit.isScheduledOn(cursor) && !isCompletedOn(habit.id, cursor)) {
      cursor = addDays(cursor, -1);
    }

    for (var checked = 0; checked < 400; checked++) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompletedOn(habit.id, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestCurrentStreak({DateTime? asOf}) {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit, asOf: asOf);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  List<DayProgress> recentDays(int count, {DateTime? end}) {
    final last = dateOnly(end ?? DateTime.now());
    return List<DayProgress>.generate(count, (index) {
      final day = addDays(last, -(count - 1 - index));
      final scheduled = scheduledCount(day);
      return DayProgress(
        date: day,
        completed: completedCount(day),
        scheduled: scheduled,
      );
    }, growable: false);
  }

  void refreshDay() {
    notifyListeners();
  }

  void _mark(String habitId, DateTime day, bool done) {
    final key = dayKey(day);
    if (done) {
      _completed.putIfAbsent(key, () => <String>{}).add(habitId);
    } else {
      final bucket = _completed[key];
      if (bucket == null) {
        return;
      }
      bucket.remove(habitId);
      if (bucket.isEmpty) {
        _completed.remove(key);
      }
    }
  }
}
