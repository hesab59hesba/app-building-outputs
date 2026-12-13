import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory state for the workout log.
class WorkoutStore extends ChangeNotifier {
  WorkoutStore() {
    _exercises.addAll(const [
      Exercise(id: 'seed-1', name: 'Bench Press', targetSets: 3, targetReps: 10),
      Exercise(id: 'seed-2', name: 'Back Squat', targetSets: 4, targetReps: 8),
      Exercise(id: 'seed-3', name: 'Pull-up', targetSets: 3, targetReps: 6),
    ]);
  }

  final List<Exercise> _exercises = [];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;

  int get totalTargetSets =>
      _exercises.fold(0, (sum, e) => sum + e.targetSets);

  int get totalCompletedSets =>
      _exercises.fold(0, (sum, e) => sum + e.completedSets);

  int get totalReps => _exercises.fold(0, (sum, e) => sum + e.totalReps);

  void addExercise(String name, int targetSets, int targetReps) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(
      id: 'ex-${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      targetSets: bounded(targetSets, 1, 20),
      targetReps: bounded(targetReps, 1, 100),
    ));
    notifyListeners();
  }

  /// Logs one completed set with the given achieved reps.
  void logSet(String id, int reps) {
    final index = _exercises.indexWhere((e) => e.id == id);
    if (index == -1) return;
    final exercise = _exercises[index];
    if (exercise.isComplete) return;
    _exercises[index] = exercise.copyWith(
      loggedReps: [...exercise.loggedReps, bounded(reps, 1, 100)],
    );
    notifyListeners();
  }

  void undoLastSet(String id) {
    final index = _exercises.indexWhere((e) => e.id == id);
    if (index == -1 || _exercises[index].loggedReps.isEmpty) return;
    final exercise = _exercises[index];
    _exercises[index] = exercise.copyWith(
      loggedReps:
          exercise.loggedReps.sublist(0, exercise.loggedReps.length - 1),
    );
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((e) => e.id == id);
    notifyListeners();
  }
}
