import 'package:flutter/foundation.dart';

import 'dates.dart';
import 'models.dart';

class HabitStore extends ChangeNotifier {
  HabitStore._({required DateTime now}) : _now = now;

  factory HabitStore.empty({DateTime? now}) {
    return HabitStore._(now: now ?? DateTime.now());
  }

  factory HabitStore.seeded({DateTime? now}) {
    final store = HabitStore._(now: now ?? DateTime.now());
    store._seed();
    return store;
  }

  final DateTime _now;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get now => _now;

  DateTime get today => dateOnly(_now);

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  bool get isNotEmpty => _habits.isNotEmpty;

  void _seed() {
    const List<Map<String, Object>> seeds = <Map<String, Object>>[
      <String, Object>{
        'name': 'Morning stretch',
        'icon': 0,
        'tone': HabitTone.indigo,
        'days': <bool>[
          false,
          true,
          true,
          true,
          false,
          true,
          true,
          true,
          false,
          true,
          true,
          false,
          true,
          true,
        ],
      },
      <String, Object>{
        'name': 'Drink 8 glasses',
        'icon': 1,
        'tone': HabitTone.sky,
        'days': <bool>[
          true,
          true,
          false,
          true,
          true,
          true,
          true,
          true,
          false,
          true,
          true,
          false,
          true,
          true,
        ],
      },
      <String, Object>{
        'name': 'Walk 20 minutes',
        'icon': 2,
        'tone': HabitTone.green,
        'days': <bool>[
          false,
          true,
          true,
          false,
          true,
          true,
          true,
          true,
          false,
          true,
          true,
          false,
          false,
          false,
        ],
      },
      <String, Object>{
        'name': 'Read 10 pages',
        'icon': 3,
        'tone': HabitTone.amber,
        'days': <bool>[
          true,
          false,
          true,
          true,
          true,
          true,
          true,
          true,
          false,
          true,
          true,
          true,
          false,
          true,
        ],
      },
      <String, Object>{
        'name': 'Unplug by 10 pm',
        'icon': 4,
        'tone': HabitTone.rose,
        'days': <bool>[
          false,
          true,
          false,
          true,
          false,
          true,
          true,
          false,
          true,
          false,
          false,
          true,
          true,
          false,
        ],
      },
    ];

    for (final Map<String, Object> seed in seeds) {
      final String name = seed['name']! as String;
      final Habit habit = Habit(
        id: 'h${_nextId++}',
        name: name,
        iconIndex: seed['icon']! as int,
        tone: seed['tone']! as HabitTone,
        createdAt: addDays(today, -13),
      );
      _habits.add(habit);

      final List<bool> days = seed['days']! as List<bool>;
      for (int offset = 0; offset < days.length; offset++) {
        if (days[offset]) {
          final String key = dateKey(addDays(today, -offset));
          _completions.putIfAbsent(key, () => <String>{}).add(habit.id);
        }
      }
    }
  }

  bool isDoneOn(Habit habit, DateTime day) {
    return _completions[dateKey(day)]?.contains(habit.id) ?? false;
  }

  bool isDoneByToday(Habit habit) => isDoneOn(habit, today);

  void toggle(Habit habit) {
    final String key = dateKey(today);
    final Set<String> done = _completions.putIfAbsent(key, () => <String>{});
    final bool changed =
        done.contains(habit.id) ? done.remove(habit.id) : done.add(habit.id);
    if (done.isEmpty) {
      _completions.remove(key);
    }
    if (changed) {
      notifyListeners();
    }
  }

  void addHabit({
    required String name,
    required int iconIndex,
    required HabitTone tone,
  }) {
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: name.trim(),
        iconIndex: iconIndex,
        tone: tone,
        createdAt: today,
      ),
    );
    notifyListeners();
  }

  void updateHabit(Habit habit) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit;
    notifyListeners();
  }

  void deleteHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length == before) {
      return;
    }
    for (final Set<String> done in _completions.values) {
      done.remove(id);
    }
    _completions.removeWhere((String _, Set<String> done) => done.isEmpty);
    notifyListeners();
  }

  int activeCountOn(DateTime day) {
    int count = 0;
    for (final Habit habit in _habits) {
      if (!dateOnly(habit.createdAt).isAfter(day)) {
        count++;
      }
    }
    return count;
  }

  int doneCount(DateTime day) {
    final Set<String>? done = _completions[dateKey(day)];
    if (done == null) {
      return 0;
    }
    int count = 0;
    for (final Habit habit in _habits) {
      if (done.contains(habit.id)) {
        count++;
      }
    }
    return count;
  }

  int get doneToday => doneCount(today);

  int get activeToday => _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && doneCount(today) == _habits.length;

  int currentStreak(Habit habit) {
    DateTime cursor = today;
    if (!isDoneOn(habit, cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (isDoneOn(habit, cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int longestStreak(Habit habit) {
    DateTime cursor = dateOnly(habit.createdAt);
    int best = 0;
    int run = 0;
    while (!cursor.isAfter(today)) {
      if (isDoneOn(habit, cursor)) {
        run++;
        if (run > best) {
          best = run;
        }
      } else {
        run = 0;
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  int completionsInLastDays(Habit habit, int days) {
    int count = 0;
    for (int offset = 0; offset < days; offset++) {
      if (isDoneOn(habit, addDays(today, -offset))) {
        count++;
      }
    }
    return count;
  }

  int perfectDaysInLastDays(int days) {
    if (_habits.isEmpty) {
      return 0;
    }
    int count = 0;
    for (int offset = 0; offset < days; offset++) {
      final DateTime day = addDays(today, -offset);
      final int active = activeCountOn(day);
      if (active > 0 && doneCount(day) == active) {
        count++;
      }
    }
    return count;
  }
}
