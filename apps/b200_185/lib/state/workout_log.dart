import 'package:flutter/foundation.dart';

import '../models/workout_entry.dart';

/// In-memory store for the current workout session.
class WorkoutLog extends ChangeNotifier {
  final List<WorkoutEntry> _entries = <WorkoutEntry>[];
  int _nextId = 0;

  List<WorkoutEntry> get entries => List<WorkoutEntry>.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get exerciseCount => _entries.length;

  int get totalSets =>
      _entries.fold<int>(0, (sum, entry) => sum + entry.sets);

  int get totalReps =>
      _entries.fold<int>(0, (sum, entry) => sum + entry.totalReps);

  double get totalVolume =>
      _entries.fold<double>(0, (sum, entry) => sum + entry.volume);

  bool get hasWeight => _entries.any((entry) => entry.weight != null);

  void add(WorkoutDraft draft) {
    _entries.insert(
      0,
      WorkoutEntry(
        id: 'entry-${_nextId++}',
        exercise: draft.exercise,
        sets: draft.sets,
        reps: draft.reps,
        weight: draft.weight,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    final before = _entries.length;
    _entries.removeWhere((entry) => entry.id == id);
    if (_entries.length != before) notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }
}
