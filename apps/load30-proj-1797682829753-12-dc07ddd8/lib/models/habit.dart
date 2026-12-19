import 'package:flutter/material.dart';

import '../utils/date_helpers.dart';

/// A single routine in the habit tracker.
///
/// Instances are immutable; changes go through [copyWith] inside the store so
/// every listener receives a new snapshot.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required Set<int> days,
    required Set<String> completedDates,
    required this.createdAt,
  })  : days = Set<int>.unmodifiable(days),
        completedDates = Set<String>.unmodifiable(completedDates);

  final String id;
  final String name;
  final IconData icon;
  final Color color;

  /// Weekdays the habit is scheduled for, using [DateTime.monday] through
  /// [DateTime.sunday].
  final Set<int> days;

  /// Completion history stored as `yyyy-mm-dd` keys.
  final Set<String> completedDates;

  /// The first day this habit can be scheduled, normalized to midnight.
  final DateTime createdAt;

  bool isScheduledOn(DateTime day) {
    final date = dateOnly(day);
    return days.contains(date.weekday) && !date.isBefore(createdAt);
  }

  bool isCompletedOn(DateTime day) =>
      completedDates.contains(habitDateKey(day));

  Habit copyWith({
    String? name,
    IconData? icon,
    Color? color,
    Set<int>? days,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      days: days ?? this.days,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt,
    );
  }
}

/// Completion summary for one calendar day.
class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get rate => total == 0 ? 0 : completed / total;
}
