import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  IconData icon;
  Color color;
  final Set<String> completions;

  bool isCompletedOn(DateTime date) => completions.contains(dayKey(date));
}

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

const List<IconData> habitIconChoices = <IconData>[
  Icons.water_drop_rounded,
  Icons.directions_walk_rounded,
  Icons.auto_stories_rounded,
  Icons.self_improvement_rounded,
  Icons.edit_note_rounded,
  Icons.fitness_center_rounded,
  Icons.bedtime_rounded,
  Icons.no_food_rounded,
  Icons.savings_rounded,
  Icons.music_note_rounded,
  Icons.spa_rounded,
  Icons.brush_rounded,
];

const List<Color> habitColorChoices = <Color>[
  Color(0xFF00695C),
  Color(0xFF2F5DA8),
  Color(0xFF9A5B00),
  Color(0xFF7B4E9E),
  Color(0xFFA33A3A),
  Color(0xFF356B2F),
];
