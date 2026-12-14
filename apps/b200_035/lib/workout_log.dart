import 'package:flutter/foundation.dart';

class Exercise {
  Exercise({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    Set<int>? completed,
  }) : completed = completed ?? <int>{};

  final String id;
  String name;
  int sets;
  int reps;

  /// Zero-based indexes of the sets the user has marked as done.
  final Set<int> completed;

  int get completedSets => completed.length;
  int get totalReps => sets * reps;
  int get completedReps => completedSets * reps;
  bool get isComplete => completedSets >= sets;

  void toggleSet(int index) {
    if (index < 0 || index >= sets) {
      return;
    }
    if (!completed.remove(index)) {
      completed.add(index);
    }
  }

  void update({required String name, required int sets, required int reps}) {
    this.name = name;
    this.sets = sets;
    this.reps = reps;
    completed.removeWhere((index) => index >= sets);
  }
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = <Exercise>[];
  int _nextId = 0;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);

  bool get isEmpty => _exercises.isEmpty;
  int get exerciseCount => _exercises.length;

  int get totalSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.sets);
  int get totalReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.totalReps);
  int get completedSets =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedSets);
  int get completedReps =>
      _exercises.fold(0, (sum, exercise) => sum + exercise.completedReps);

  double get progress => totalSets == 0 ? 0 : completedSets / totalSets;

  Exercise addExercise({
    required String name,
    required int sets,
    required int reps,
  }) {
    final exercise = Exercise(
      id: 'exercise-${_nextId++}',
      name: name,
      sets: sets,
      reps: reps,
    );
    _exercises.add(exercise);
    notifyListeners();
    return exercise;
  }

  void updateExercise(
    Exercise exercise, {
    required String name,
    required int sets,
    required int reps,
  }) {
    exercise.update(name: name, sets: sets, reps: reps);
    notifyListeners();
  }

  void removeExercise(Exercise exercise) {
    _exercises.removeWhere((item) => item.id == exercise.id);
    notifyListeners();
  }

  void toggleSet(Exercise exercise, int index) {
    exercise.toggleSet(index);
    notifyListeners();
  }

  void clear() {
    _exercises.clear();
    notifyListeners();
  }
}
