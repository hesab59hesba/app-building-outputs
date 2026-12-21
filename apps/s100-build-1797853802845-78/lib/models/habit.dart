import 'package:flutter/material.dart';

import '../util/date_helpers.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<String> completedDates;

  bool isDone(DateTime date) => completedDates.contains(dateKey(date));

  int get totalCompletions => completedDates.length;

  double completionRate(DateTime today, {int days = 7}) {
    var done = 0;
    for (var i = 0; i < days; i++) {
      final day = today.subtract(Duration(days: i));
      if (isDone(day)) done++;
    }
    return done / days;
  }

  int completedInLastDays(DateTime today, {int days = 7}) {
    var done = 0;
    for (var i = 0; i < days; i++) {
      final day = today.subtract(Duration(days: i));
      if (isDone(day)) done++;
    }
    return done;
  }

  int currentStreak(DateTime today) {
    final day = dateOnly(today);
    var cursor = isDone(day) ? day : day.subtract(const Duration(days: 1));
    var streak = 0;
    while (isDone(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
