import 'package:flutter/foundation.dart';

@immutable
class Workout {
  const Workout({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weightKg,
    this.completedSets = 0,
  })  : assert(sets > 0),
        assert(reps > 0),
        assert(completedSets >= 0 && completedSets <= sets);

  final String id;
  final String name;
  final int sets;
  final int reps;
  final int? weightKg;
  final int completedSets;

  bool get isDone => completedSets >= sets;
  int get repsDone => completedSets * reps;

  Workout copyWith({int? completedSets}) {
    return Workout(
      id: id,
      name: name,
      sets: sets,
      reps: reps,
      weightKg: weightKg,
      completedSets: completedSets ?? this.completedSets,
    );
  }
}
