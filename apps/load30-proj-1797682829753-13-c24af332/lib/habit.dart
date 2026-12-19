import 'package:flutter/material.dart';

const List<IconData> habitIconChoices = <IconData>[
  Icons.water_drop_rounded,
  Icons.menu_book_rounded,
  Icons.directions_walk_rounded,
  Icons.self_improvement_rounded,
  Icons.cleaning_services_rounded,
  Icons.fitness_center_rounded,
  Icons.bedtime_rounded,
  Icons.restaurant_rounded,
  Icons.edit_note_rounded,
  Icons.savings_rounded,
  Icons.music_note_rounded,
  Icons.spa_rounded,
];

const List<Color> habitColorChoices = <Color>[
  Color(0xFF2F8F83),
  Color(0xFF3F7DBF),
  Color(0xFF5B8C3A),
  Color(0xFFB07A2A),
  Color(0xFFB45A34),
  Color(0xFFB54A5A),
  Color(0xFF7A5AA6),
  Color(0xFFB0528A),
];

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String weekdayName(DateTime date) {
  const List<String> names = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  return names[date.weekday - 1];
}

String weekdayInitial(DateTime date) => weekdayName(date).substring(0, 1);

String monthName(DateTime date) {
  const List<String> names = <String>[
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
  return names[date.month - 1];
}

String formatLongDate(DateTime date) =>
    '${weekdayName(date)}, ${monthName(date)} ${date.day}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  IconData icon;
  Color color;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final String year = date.year.toString().padLeft(4, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final String key = dayKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    DateTime cursor = dayOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    int streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int doneInLastDays(int days, DateTime today) {
    int count = 0;
    final DateTime end = dayOnly(today);
    for (int i = 0; i < days; i++) {
      final DateTime date = DateTime(end.year, end.month, end.day - i);
      if (isDoneOn(date)) {
        count++;
      }
    }
    return count;
  }

  int get totalCompletions => completedDays.length;
}

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int get completedToday {
    final DateTime today = DateTime.now();
    return _habits.where((Habit habit) => habit.isDoneOn(today)).length;
  }

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  void toggleHabit(String id, DateTime date) {
    for (final Habit habit in _habits) {
      if (habit.id == id) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'h${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void _seed() {
    final DateTime today = DateTime.now();

    void addSeed(
      String id,
      String name,
      IconData icon,
      Color color,
      int history,
    ) {
      final Habit habit = Habit(
        id: id,
        name: name,
        icon: icon,
        color: color,
      );
      for (int i = 1; i <= history; i++) {
        habit.completedDays.add(
          Habit.dayKey(DateTime(today.year, today.month, today.day - i)),
        );
      }
      _habits.add(habit);
    }

    addSeed('seed-water', 'Drink water', Icons.water_drop_rounded,
        habitColorChoices[0], 6);
    addSeed('seed-read', 'Read 10 pages', Icons.menu_book_rounded,
        habitColorChoices[3], 3);
    addSeed('seed-walk', 'Morning walk', Icons.directions_walk_rounded,
        habitColorChoices[2], 5);
    addSeed('seed-tidy', 'Tidy the desk', Icons.cleaning_services_rounded,
        habitColorChoices[6], 1);
    addSeed('seed-stretch', 'Stretch for 5 minutes',
        Icons.self_improvement_rounded, habitColorChoices[5], 0);
  }
}
