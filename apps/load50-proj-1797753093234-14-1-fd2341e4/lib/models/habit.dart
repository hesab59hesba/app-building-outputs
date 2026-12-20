import 'package:flutter/material.dart';

import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    DateTime? createdAt,
    Set<String>? completedDays,
  })  : createdAt = createdAt ?? DateTime.now(),
        completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  bool get isDoneToday => isDoneOn(DateTime.now());

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int get currentStreak {
    var cursor = dateOnly(DateTime.now());
    if (!completedDays.contains(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (completedDays.contains(dayKey(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}

class HabitDraft {
  const HabitDraft(
      {required this.name, required this.emoji, required this.color});

  final String name;
  final String emoji;
  final Color color;
}

const List<String> kHabitEmojis = [
  '✅',
  '💧',
  '📖',
  '🏃',
  '🧘',
  '🥗',
  '💤',
  '✍️',
  '🌿',
  '💪',
  '🎸',
  '🧠',
];

const List<Color> kHabitColors = [
  Color(0xFF4C5FD5),
  Color(0xFF0E8C7F),
  Color(0xFF2E7D5B),
  Color(0xFFB5651D),
  Color(0xFFC2477A),
  Color(0xFF6750A4),
  Color(0xFF3A6EA5),
  Color(0xFFA23B3B),
];
