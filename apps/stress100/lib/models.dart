import 'package:flutter/foundation.dart';

/// A single exercise with its set/rep target and the reps logged per set.
@immutable
class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.targetSets,
    required this.targetReps,
    List<int>? loggedReps,
  }) : loggedReps = loggedReps ?? const [];

  final String id;
  final String name;
  final int targetSets;
  final int targetReps;

  /// Reps achieved for each completed set, e.g. [10, 9, 8].
  final List<int> loggedReps;

  int get completedSets => loggedReps.length;
  bool get isComplete => completedSets >= targetSets;
  int get totalReps => loggedReps.fold(0, (sum, reps) => sum + reps);

  Exercise copyWith({List<int>? loggedReps}) => Exercise(
        id: id,
        name: name,
        targetSets: targetSets,
        targetReps: targetReps,
        loggedReps: loggedReps ?? this.loggedReps,
      );
}

int bounded(int value, int min, int max) =>
    value < min ? min : (value > max ? max : value);
