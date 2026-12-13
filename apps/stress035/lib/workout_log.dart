import 'package:flutter/foundation.dart';

String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

class WorkoutSet {
  final String id;
  final int reps;
  final double weight;

  const WorkoutSet({required this.id, required this.reps, this.weight = 0});
}

class Exercise {
  final String id;
  final String name;
  final List<WorkoutSet> sets;

  const Exercise({required this.id, required this.name, this.sets = const []});
}

class WorkoutLog extends ChangeNotifier {
  final List<Exercise> _exercises = [
    const Exercise(id: 'seed-pushup', name: 'Push-up', sets: [
      WorkoutSet(id: 'seed-pushup-1', reps: 12),
      WorkoutSet(id: 'seed-pushup-2', reps: 10),
      WorkoutSet(id: 'seed-pushup-3', reps: 8),
    ]),
    const Exercise(id: 'seed-squat', name: 'Back Squat', sets: [
      WorkoutSet(id: 'seed-squat-1', reps: 8, weight: 60),
      WorkoutSet(id: 'seed-squat-2', reps: 8, weight: 62.5),
    ]),
  ];

  List<Exercise> get exercises => List.unmodifiable(_exercises);

  int get totalSets =>
      _exercises.fold(0, (sum, e) => sum + e.sets.length);

  int get totalReps => _exercises.fold(
      0, (sum, e) => sum + e.sets.fold(0, (s, set) => s + set.reps));

  int _indexOf(String id) => _exercises.indexWhere((e) => e.id == id);

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _exercises.add(Exercise(id: _newId(), name: trimmed));
    notifyListeners();
  }

  void removeExercise(String exerciseId) {
    _exercises.removeWhere((e) => e.id == exerciseId);
    notifyListeners();
  }

  void addSet(String exerciseId, {required int reps, double weight = 0}) {
    final index = _indexOf(exerciseId);
    if (index == -1 || reps <= 0 || weight < 0) return;
    final e = _exercises[index];
    _exercises[index] = Exercise(
      id: e.id,
      name: e.name,
      sets: [
        ...e.sets,
        WorkoutSet(id: _newId(), reps: reps, weight: weight),
      ],
    );
    notifyListeners();
  }

  void removeSet(String exerciseId, String setId) {
    final index = _indexOf(exerciseId);
    if (index == -1) return;
    final e = _exercises[index];
    _exercises[index] = Exercise(
      id: e.id,
      name: e.name,
      sets: e.sets.where((s) => s.id != setId).toList(),
    );
    notifyListeners();
  }
}
