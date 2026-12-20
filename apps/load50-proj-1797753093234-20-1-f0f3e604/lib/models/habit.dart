import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String title;
  final IconData icon;
  final Color color;
  final DateTime createdAt;
  final Set<String> completedDates;

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  bool get isDoneToday => isDoneOn(DateTime.now());

  int get currentStreak {
    var cursor = DateTime.now();
    if (!isDoneOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int doneInLastSevenDays() {
    final end = DateTime.now();
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (isDoneOn(DateTime(end.year, end.month, end.day - i))) {
        count += 1;
      }
    }
    return count;
  }
}
