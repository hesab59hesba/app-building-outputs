import 'package:flutter/foundation.dart';

/// A single logged exercise with its set/rep scheme.
class WorkoutEntry {
  WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.sets,
    required this.reps,
    this.weightKg,
    this.done = false,
  });

  final int id;
  final String exercise;
  final int sets;
  final int reps;
  final double? weightKg;
  bool done;

  int get totalReps => sets * reps;

  String get schemeLabel {
    final weight = weightKg == null ? '' : ' @ ${_formatWeight(weightKg!)} kg';
    return '$sets sets × $reps reps$weight';
  }

  static String _formatWeight(double kg) =>
      kg == kg.truncateToDouble() ? kg.truncate().toString() : kg.toStringAsFixed(1);
}

/// In-memory workout log state.
class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _entries.addAll([
      WorkoutEntry(id: _nextId++, exercise: 'Bench Press', sets: 5, reps: 5, weightKg: 60),
      WorkoutEntry(id: _nextId++, exercise: 'Squat', sets: 3, reps: 8, weightKg: 85),
      WorkoutEntry(id: _nextId++, exercise: 'Pull-ups', sets: 4, reps: 10),
    ]);
  }

  final List<WorkoutEntry> _entries = [];
  int _nextId = 1;

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  int get totalSets => _entries.fold(0, (sum, entry) => sum + entry.sets);

  int get completedCount => _entries.where((entry) => entry.done).length;

  void add({
    required String exercise,
    required int sets,
    required int reps,
    double? weightKg,
  }) {
    _entries.add(WorkoutEntry(
      id: _nextId++,
      exercise: exercise,
      sets: sets,
      reps: reps,
      weightKg: weightKg,
    ));
    notifyListeners();
  }

  void remove(int id) {
    _entries.removeWhere((entry) => entry.id == id);
    notifyListeners();
  }

  void toggleDone(int id) {
    for (final entry in _entries) {
      if (entry.id == id) {
        entry.done = !entry.done;
        break;
      }
    }
    notifyListeners();
  }
}
