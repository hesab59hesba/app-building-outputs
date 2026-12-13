import 'package:flutter/foundation.dart';

class ExerciseSet {
  ExerciseSet({required this.weight, required this.reps, this.done = false})
      : id = _nextId();

  final String id;
  final double weight;
  final int reps;
  bool done;

  static int _counter = 0;
  static String _nextId() => 'set-${_counter++}';
}

class Exercise {
  Exercise({required this.name, List<ExerciseSet>? sets})
      : sets = sets ?? <ExerciseSet>[];

  final String name;
  final List<ExerciseSet> sets;

  int get doneCount => sets.where((entry) => entry.done).length;
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSetCount =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets.length);

  int get doneSetCount => _exercises.fold(
      0, (sum, exercise) => sum + exercise.sets.where((s) => s.done).length);

  double get totalVolume {
    var volume = 0.0;
    for (final exercise in _exercises) {
      for (final entry in exercise.sets) {
        volume += entry.weight * entry.reps;
      }
    }
    return volume;
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _exercises.add(Exercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void addSet(Exercise exercise, double weight, int reps) {
    exercise.sets.add(ExerciseSet(weight: weight, reps: reps));
    notifyListeners();
  }

  void toggleSet(Exercise exercise, ExerciseSet set) {
    set.done = !set.done;
    notifyListeners();
  }

  void removeSet(Exercise exercise, ExerciseSet set) {
    exercise.sets.remove(set);
    notifyListeners();
  }
}

String formatWeight(double weight) =>
    weight % 1 == 0 ? weight.toStringAsFixed(0) : weight.toStringAsFixed(1);
