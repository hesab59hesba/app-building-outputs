import 'package:flutter/material.dart';

import '../utils/date_utils.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.createdAt,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  IconData icon;
  Color color;
  final DateTime createdAt;
  final Set<String> completions;

  bool isDoneOn(DateTime date) => completions.contains(dayKey(date));
}
