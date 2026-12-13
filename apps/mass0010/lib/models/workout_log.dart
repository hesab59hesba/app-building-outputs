import 'package:flutter/foundation.dart';

/// Formats a kilogram value without trailing ".0".
String formatWeight(double value) =>
    value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1);

/// One logged set: reps plus the weight used.
@immutable
class WorkoutSet {
  const WorkoutSet({required this.reps, required this.weightKg});

  final int reps;
  final double weightKg;

  double get volume => reps * weightKg;

  String get weightLabel =>
      weightKg <= 0 ? 'bodyweight' : '${formatWeight(weightKg)} kg';

  String get volumeLabel => '${formatWeight(volume)} kg';
}

/// An exercise with all of the sets logged for it.
class LoggedExercise {
  LoggedExercise({required this.name});

  final String name;
  final List<WorkoutSet> sets = [];
}

/// In-memory store for the whole workout log.
class WorkoutLog extends ChangeNotifier {
  final List<LoggedExercise> _exercises = [];

  List<LoggedExercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get totalReps => _exercises.fold(
      0,
      (sum, exercise) =>
          sum + exercise.sets.fold(0, (setSum, set) => setSum + set.reps));

  double get totalVolume => _exercises.fold(
      0,
      (sum, exercise) =>
          sum + exercise.sets.fold(0.0, (setSum, set) => setSum + set.volume));

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(LoggedExercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(LoggedExercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(
    LoggedExercise exercise, {
    required int reps,
    required double weightKg,
  }) {
    exercise.sets.add(WorkoutSet(reps: reps, weightKg: weightKg));
    notifyListeners();
  }

  void removeSet(LoggedExercise exercise, WorkoutSet set) {
    exercise.sets.remove(set);
    notifyListeners();
  }
}
