import 'package:flutter/material.dart';

const List<IconData> habitIcons = <IconData>[
  Icons.water_drop_outlined,
  Icons.directions_walk,
  Icons.menu_book_outlined,
  Icons.self_improvement,
  Icons.fitness_center,
  Icons.bedtime_outlined,
  Icons.savings_outlined,
  Icons.restaurant_outlined,
  Icons.brush_outlined,
  Icons.phone_iphone,
];

const List<Color> habitPalette = <Color>[
  Color(0xFF2E7D6B),
  Color(0xFF4C5FD5),
  Color(0xFFB4581A),
  Color(0xFF9A3F6B),
  Color(0xFF3C6E9F),
  Color(0xFF6B7A1F),
];

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    Set<DateTime>? completed,
  }) : completed = completed ?? <DateTime>{};

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final DateTime createdAt;
  final Set<DateTime> completed;

  static DateTime dayKey(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime previousDay(DateTime date) =>
      DateTime(date.year, date.month, date.day - 1);

  bool isDoneOn(DateTime date) => completed.contains(dayKey(date));

  bool toggleOn(DateTime date) {
    final DateTime key = dayKey(date);
    if (completed.contains(key)) {
      completed.remove(key);
      return false;
    }
    completed.add(key);
    return true;
  }

  int currentStreak(DateTime today) {
    int streak = 0;
    DateTime cursor = dayKey(today);
    if (!isDoneOn(cursor)) {
      cursor = previousDay(cursor);
    }
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = previousDay(cursor);
    }
    return streak;
  }
}

String streakLabelFor(Habit habit, DateTime today) {
  final int streak = habit.currentStreak(today);
  if (streak == 0) {
    return 'Ready to start';
  }
  if (streak == 1) {
    return '1 day streak';
  }
  return '$streak day streak';
}
