import 'package:flutter/material.dart';

import '../util/date_utils.dart';

enum HabitSchedule {
  everyDay('Every day'),
  weekdays('Weekdays'),
  weekends('Weekends');

  const HabitSchedule(this.label);

  final String label;

  bool includes(DateTime day) {
    switch (this) {
      case HabitSchedule.everyDay:
        return true;
      case HabitSchedule.weekdays:
        return day.weekday <= DateTime.friday;
      case HabitSchedule.weekends:
        return day.weekday >= DateTime.saturday;
    }
  }
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.schedule,
    required this.createdOn,
    Iterable<DateTime> completions = const <DateTime>[],
  }) : completions = <DateTime>{
          for (final DateTime day in completions) dateOnly(day),
        };

  final String id;
  String name;
  IconData icon;
  Color color;
  HabitSchedule schedule;
  DateTime createdOn;
  final Set<DateTime> completions;

  bool isScheduledOn(DateTime day) {
    final DateTime normalized = dateOnly(day);
    return !normalized.isBefore(dateOnly(createdOn)) &&
        schedule.includes(normalized);
  }

  bool isCompletedOn(DateTime day) => completions.contains(dateOnly(day));

  int currentStreak(DateTime today) {
    DateTime day = dateOnly(today);

    if (isScheduledOn(day) && !isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }

    int streak = 0;
    for (int i = 0; i < 366; i++) {
      if (isScheduledOn(day)) {
        if (isCompletedOn(day)) {
          streak++;
        } else {
          break;
        }
      }
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completedInLastDays(DateTime today, int days) {
    int count = 0;
    for (int i = 0; i < days; i++) {
      final DateTime day = dateOnly(today).subtract(Duration(days: i));
      if (isScheduledOn(day) && isCompletedOn(day)) {
        count++;
      }
    }
    return count;
  }

  int scheduledInLastDays(DateTime today, int days) {
    int count = 0;
    for (int i = 0; i < days; i++) {
      final DateTime day = dateOnly(today).subtract(Duration(days: i));
      if (isScheduledOn(day)) {
        count++;
      }
    }
    return count;
  }
}
