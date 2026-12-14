import 'dart:math';

class ExerciseSet {
  ExerciseSet({
    required this.reps,
    required this.weight,
    this.completed = false,
  });

  int reps;
  double weight;
  bool completed;
}

class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
  });

  final String id;
  final String name;
  final List<ExerciseSet> sets;

  int get totalSets => sets.length;

  int get completedSets => sets.where((set) => set.completed).length;

  double get volume => sets
      .where((set) => set.completed)
      .fold(0.0, (total, set) => total + set.reps * set.weight);

  String get repsLabel {
    if (sets.isEmpty) {
      return '0';
    }
    final minReps = sets.map((set) => set.reps).reduce(min);
    final maxReps = sets.map((set) => set.reps).reduce(max);
    return minReps == maxReps ? '$minReps' : '$minReps-$maxReps';
  }
}

class ExerciseRecord {
  const ExerciseRecord({
    required this.name,
    required this.totalSets,
    required this.completedSets,
    required this.volume,
    required this.repsLabel,
  });

  final String name;
  final int totalSets;
  final int completedSets;
  final double volume;
  final String repsLabel;
}

class WorkoutSession {
  WorkoutSession({
    required this.finishedAt,
    required this.exercises,
  });

  final DateTime finishedAt;
  final List<ExerciseRecord> exercises;

  int get totalSets =>
      exercises.fold(0, (total, exercise) => total + exercise.totalSets);

  int get completedSets =>
      exercises.fold(0, (total, exercise) => total + exercise.completedSets);

  double get volume =>
      exercises.fold(0.0, (total, exercise) => total + exercise.volume);
}
