import 'package:flutter/material.dart';

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<DateTime>? completedDates,
  }) : completedDates = completedDates ?? <DateTime>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final Set<DateTime> completedDates;

  bool isCompletedOn(DateTime day) => completedDates.contains(dateOnly(day));

  bool get isCompletedToday => isCompletedOn(DateTime.now());

  void toggle(DateTime day) {
    final normalized = dateOnly(day);
    if (!completedDates.add(normalized)) {
      completedDates.remove(normalized);
    }
  }

  int get currentStreak {
    var day = dateOnly(DateTime.now());
    if (!isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompletedOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get totalCompletions => completedDates.length;

  List<bool> recentDays(int count) {
    final today = dateOnly(DateTime.now());
    return List<bool>.generate(
      count,
      (index) =>
          isCompletedOn(today.subtract(Duration(days: count - 1 - index))),
    );
  }
}
