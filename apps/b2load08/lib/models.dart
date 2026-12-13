import 'package:flutter/material.dart';

/// Five-point mood scale with emoji, label and a representative color.
enum Mood {
  great('Great', '😄', Color(0xFF4CAF50)),
  good('Good', '🙂', Color(0xFF8BC34A)),
  okay('Okay', '😐', Color(0xFFFFC107)),
  low('Low', '😕', Color(0xFFFF9800)),
  awful('Awful', '😢', Color(0xFFF44336));

  const Mood(this.label, this.emoji, this.color);

  final String label;
  final String emoji;
  final Color color;
}

@immutable
class MoodEntry {
  const MoodEntry({required this.mood, this.note = ''});

  final Mood mood;
  final String note;

  MoodEntry copyWith({Mood? mood, String? note}) =>
      MoodEntry(mood: mood ?? this.mood, note: note ?? this.note);
}

/// Truncates a [DateTime] to midnight so entries compare by calendar day.
DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthNames = [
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

String formatDate(DateTime date) =>
    '${weekdayNames[date.weekday - 1]}, ${monthNames[date.month - 1]} '
    '${date.day}, ${date.year}';
