import 'package:flutter/foundation.dart';

@immutable
class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    this.weightKg,
    required this.loggedAt,
    this.done = false,
  });

  final String id;
  final String exercise;
  final int sets;
  final int reps;
  final double? weightKg;
  final DateTime loggedAt;
  final bool done;

  int get totalReps => sets * reps;

  WorkoutEntry copyWith({bool? done}) {
    return WorkoutEntry(
      id: id,
      exercise: exercise,
      sets: sets,
      reps: reps,
      weightKg: weightKg,
      loggedAt: loggedAt,
      done: done ?? this.done,
    );
  }

  String get subtitle {
    final weight = weightKg == null ? '' : ' @ ${_format(weightKg!)} kg';
    return '$sets sets × $reps reps$weight';
  }

  static String _format(double value) {
    return value % 1 == 0
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }
}
