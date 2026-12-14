import 'package:flutter/foundation.dart';

import '../models/exercise.dart';

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 0;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  void addExercise({
    required String name,
    required int sets,
    required int reps,
    double? weight,
  }) {
    _exercises.add(
      Exercise(
        id: 'exercise-${_nextId++}',
        name: name,
        sets: sets,
        reps: reps,
        weight: weight,
      ),
    );
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.remove(exercise);
    notifyListeners();
  }

  void toggleSet(Exercise exercise, int index) {
    exercise.toggleSet(index);
    notifyListeners();
  }

  void markAll(Exercise exercise) {
    exercise.markAll();
    notifyListeners();
  }

  void reset(Exercise exercise) {
    exercise.reset();
    notifyListeners();
  }

  int get exerciseCount => _exercises.length;

  int get totalSets => _exercises.fold(0, (sum, e) => sum + e.sets);

  int get completedSets =>
      _exercises.fold(0, (sum, e) => sum + e.completedSetsCount);

  int get plannedReps => _exercises.fold(0, (sum, e) => sum + e.plannedReps);

  int get completedReps =>
      _exercises.fold(0, (sum, e) => sum + e.completedReps);

  double get overallProgress =>
      totalSets == 0 ? 0 : completedSets / totalSets;
}
