import 'package:flutter/foundation.dart';

@immutable
class SetEntry {
  const SetEntry({
    required this.id,
    required this.reps,
    required this.weight,
    required this.done,
  });

  final String id;
  final int reps;
  final double weight;
  final bool done;

  SetEntry copyWith({int? reps, double? weight, bool? done}) => SetEntry(
        id: id,
        reps: reps ?? this.reps,
        weight: weight ?? this.weight,
        done: done ?? this.done,
      );
}

@immutable
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.sets,
  });

  final String id;
  final String name;
  final List<SetEntry> sets;

  int get completedSets => sets.where((set) => set.done).length;

  int get totalReps => sets.fold(0, (total, set) => total + set.reps);

  Exercise copyWith({String? name, List<SetEntry>? sets}) => Exercise(
        id: id,
        name: name ?? this.name,
        sets: sets ?? this.sets,
      );
}

String formatWeight(double weight) {
  if (weight == weight.roundToDouble()) {
    return weight.toStringAsFixed(0);
  }
  return weight.toString();
}
