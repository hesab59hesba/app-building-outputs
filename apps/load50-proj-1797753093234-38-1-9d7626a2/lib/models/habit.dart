import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.colorValue,
    required DateTime createdAt,
    Set<String> completedDates = const <String>{},
  })  : createdAt = dayOnly(createdAt),
        completedDates = Set<String>.unmodifiable(completedDates);

  final String id;
  final String title;
  final String emoji;
  final int colorValue;
  final DateTime createdAt;
  final Set<String> completedDates;

  Color get color => Color(colorValue);

  static DateTime dayOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime addDays(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isActiveOn(DateTime date) => !dayOnly(date).isBefore(createdAt);

  bool isDoneOn(DateTime date) => completedDates.contains(dateKey(date));

  int currentStreak(DateTime today) {
    final todayDate = dayOnly(today);
    var cursor = isDoneOn(todayDate) ? todayDate : addDays(todayDate, -1);
    var streak = 0;
    while (!cursor.isBefore(createdAt) && isDoneOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int completionsBetween(DateTime start, DateTime end) {
    var count = 0;
    var cursor = dayOnly(start);
    final last = dayOnly(end);
    while (!cursor.isAfter(last)) {
      if (isDoneOn(cursor)) {
        count++;
      }
      cursor = addDays(cursor, 1);
    }
    return count;
  }

  Habit copyWith({
    String? title,
    String? emoji,
    int? colorValue,
    Set<String>? completedDates,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      createdAt: createdAt,
      completedDates: completedDates ?? this.completedDates,
    );
  }
}
