import 'package:flutter/material.dart';

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required DateTime createdAt,
    Set<DateTime>? completedDays,
  })  : createdAt = startOfDay(createdAt),
        completedDays = completedDays ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final DateTime createdAt;
  final Set<DateTime> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(startOfDay(day));

  bool toggle(DateTime day) {
    final key = startOfDay(day);
    if (completedDays.remove(key)) {
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int currentStreak(DateTime today) {
    var cursor = startOfDay(today);
    if (!completedDays.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!completedDays.contains(cursor)) {
        return 0;
      }
    }
    var streak = 0;
    while (completedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInLast(int days, DateTime today) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(today.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }

  int get totalCompletions => completedDays.length;
}
