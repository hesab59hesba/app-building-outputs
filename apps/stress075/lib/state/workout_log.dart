import 'package:flutter/foundation.dart';

import '../models/workout_entry.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog({List<WorkoutEntry>? seed}) : _entries = List.of(seed ?? _starter);

  static final List<WorkoutEntry> _starter = [
    WorkoutEntry(
      id: 'seed-1',
      exercise: 'Bench Press',
      sets: 3,
      reps: 8,
      weightKg: 60,
      loggedAt: DateTime(2026, 12, 13, 7, 30),
    ),
    WorkoutEntry(
      id: 'seed-2',
      exercise: 'Squat',
      sets: 4,
      reps: 6,
      weightKg: 90,
      loggedAt: DateTime(2026, 12, 13, 7, 45),
    ),
    WorkoutEntry(
      id: 'seed-3',
      exercise: 'Pull-ups',
      sets: 3,
      reps: 10,
      loggedAt: DateTime(2026, 12, 13, 8, 0),
    ),
  ];

  final List<WorkoutEntry> _entries;

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  int get totalSets =>
      _entries.fold(0, (sum, entry) => sum + (entry.done ? entry.sets : 0));

  int get totalReps =>
      _entries.fold(0, (sum, entry) => sum + entry.totalReps);

  void add({
    required String exercise,
    required int sets,
    required int reps,
    double? weightKg,
  }) {
    _entries.insert(
      0,
      WorkoutEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        exercise: exercise.trim(),
        sets: sets,
        reps: reps,
        weightKg: weightKg,
        loggedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void toggleDone(String id) {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return;
    _entries[index] = _entries[index].copyWith(done: !_entries[index].done);
    notifyListeners();
  }

  WorkoutEntry remove(String id) {
    final index = _entries.indexWhere((entry) => entry.id == id);
    final entry = _entries.removeAt(index);
    notifyListeners();
    return entry;
  }

  void restore(WorkoutEntry entry) {
    _entries.insert(0, entry);
    notifyListeners();
  }
}
