import 'package:flutter/material.dart';

/// A single daily habit tracked by the app.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.cue = '',
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  IconData icon;
  Color color;
  String cue;
  final DateTime createdAt;

  /// Day keys (`yyyy-MM-dd`) on which this habit was checked off.
  final Set<String> completedDays;
}

DateTime dateOnly(DateTime value) => DateTime(value.year, value.month, value.day);

String dayKey(DateTime value) =>
    '${value.year.toString().padLeft(4, '0')}-'
    '${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime.utc(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

DateTime addDays(DateTime day, int offset) =>
    DateTime(day.year, day.month, day.day + offset);

const List<String> _weekdayNames = <String>[
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> _monthNames = <String>[
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String weekdayName(DateTime date) => _weekdayNames[date.weekday - 1];

String weekdayInitial(DateTime date) => _weekdayNames[date.weekday - 1].substring(0, 1);

String formatFullDate(DateTime date) =>
    '${weekdayName(date)}, ${date.day} ${_monthNames[date.month - 1]}';

const List<IconData> habitIcons = <IconData>[
  Icons.water_drop_rounded,
  Icons.menu_book_rounded,
  Icons.directions_run_rounded,
  Icons.self_improvement_rounded,
  Icons.bedtime_rounded,
  Icons.restaurant_rounded,
  Icons.spa_rounded,
  Icons.edit_note_rounded,
  Icons.savings_rounded,
  Icons.music_note_rounded,
  Icons.school_rounded,
  Icons.cleaning_services_rounded,
];

const List<String> habitIconLabels = <String>[
  'Water',
  'Reading',
  'Movement',
  'Mindfulness',
  'Sleep',
  'Meals',
  'Calm',
  'Writing',
  'Savings',
  'Music',
  'Learning',
  'Tidying',
];

const List<Color> habitColors = <Color>[
  Color(0xFF00796B),
  Color(0xFF1565C0),
  Color(0xFFC25100),
  Color(0xFF2E7D32),
  Color(0xFF6A3FB5),
  Color(0xFFC2185B),
  Color(0xFF00838F),
  Color(0xFF5D4037),
];

const List<String> habitColorLabels = <String>[
  'Teal',
  'Blue',
  'Orange',
  'Green',
  'Violet',
  'Rose',
  'Cyan',
  'Cocoa',
];

/// In-memory source of truth for habits and their daily check-ins.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? today, bool seed = true})
      : today = dateOnly(today ?? DateTime.now()) {
    if (seed) _seedStarterHabits();
  }

  final DateTime today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  String get todayKey => dayKey(today);

  bool isDone(Habit habit, DateTime day) => habit.completedDays.contains(dayKey(day));

  bool isDoneToday(Habit habit) => habit.completedDays.contains(todayKey);

  int completedOn(DateTime day) {
    final key = dayKey(day);
    return _habits.where((habit) => habit.completedDays.contains(key)).length;
  }

  double progressOn(DateTime day) =>
      _habits.isEmpty ? 0 : completedOn(day) / _habits.length;

  void toggleToday(Habit habit) {
    if (!habit.completedDays.remove(todayKey)) {
      habit.completedDays.add(todayKey);
    }
    notifyListeners();
  }

  /// Consecutive checked days ending today, or yesterday when today is still open.
  int streakFor(Habit habit) {
    var cursor = today;
    if (!isDone(habit, cursor)) cursor = addDays(cursor, -1);
    var count = 0;
    while (isDone(habit, cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int bestStreakFor(Habit habit) {
    final days = habit.completedDays.map(parseDayKey).toList()..sort();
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

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get bestLongestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = bestStreakFor(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  /// Days from `count - 1` days ago through today, oldest first.
  List<DateTime> recentDays(int count) => List<DateTime>.generate(
        count,
        (index) => addDays(today, -(count - 1 - index)),
      );

  int completionsFor(Habit habit, List<DateTime> days) =>
      days.where((day) => isDone(habit, day)).length;

  int get weeklyCompletions =>
      recentDays(7).fold(0, (sum, day) => sum + completedOn(day));

  double get weeklyProgress =>
      _habits.isEmpty ? 0 : weeklyCompletions / (_habits.length * 7);

  Habit addHabit({
    required String name,
    required IconData icon,
    required Color color,
    String cue = '',
  }) {
    final habit = Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      icon: icon,
      color: color,
      cue: cue.trim(),
      createdAt: today,
      completedDays: <String>{},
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
    String cue = '',
  }) {
    habit.name = name.trim();
    habit.icon = icon;
    habit.color = color;
    habit.cue = cue.trim();
    notifyListeners();
  }

  int indexOfHabit(Habit habit) => _habits.indexOf(habit);

  void removeHabit(Habit habit) {
    if (_habits.remove(habit)) notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) return;
    final safeIndex = index < 0 ? 0 : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seedStarterHabits() {
    _nextId = 1;
    void add(
      String name,
      String cue,
      IconData icon,
      Color color,
      List<int> offsets,
    ) {
      final days = offsets.map((offset) => dayKey(addDays(today, offset))).toSet();
      _habits.add(
        Habit(
          id: 'h${_nextId++}',
          name: name,
          cue: cue,
          icon: icon,
          color: color,
          createdAt: addDays(today, -7),
          completedDays: days,
        ),
      );
    }

    add(
      'Drink water',
      'A glass with every meal',
      Icons.water_drop_rounded,
      const Color(0xFF1565C0),
      <int>[0, -1, -2, -3, -4, -6],
    );
    add(
      'Read 10 pages',
      'Before bed, phone away',
      Icons.menu_book_rounded,
      const Color(0xFFC25100),
      <int>[-1, -2, -4, -9, -10, -11, -12, -13, -14, -15, -16],
    );
    add(
      'Move your body',
      'A walk or a short stretch',
      Icons.directions_run_rounded,
      const Color(0xFF2E7D32),
      <int>[-1, -4, -6],
    );
    add(
      'Tidy for 5 minutes',
      'Reset one small surface',
      Icons.cleaning_services_rounded,
      const Color(0xFF6A3FB5),
      <int>[-2],
    );
  }
}
