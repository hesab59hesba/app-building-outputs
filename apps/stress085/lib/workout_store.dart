import 'package:flutter/foundation.dart';

@immutable
class WorkoutEntry {
  const WorkoutEntry({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    required this.loggedAt,
    this.completedSets = 0,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  final int completedSets;
  final DateTime loggedAt;

  bool get isComplete => completedSets >= sets;

  String get progressLabel => '$completedSets of $sets sets \u00b7 $reps reps per set';

  double get sessionProgressValue {
    if (sets == 0) {
      return 0;
    }
    return (completedSets / sets).clamp(0.0, 1.0);
  }

  WorkoutEntry copyWith({int? completedSets}) {
    return WorkoutEntry(
      id: id,
      name: name,
      sets: sets,
      reps: reps,
      loggedAt: loggedAt,
      completedSets: completedSets ?? this.completedSets,
    );
  }
}

class WorkoutLog extends ChangeNotifier {
  final List<WorkoutEntry> _entries = <WorkoutEntry>[];

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get completedSetCount => _entries.fold(0, (sum, entry) => sum + entry.completedSets);

  int get totalSetCount => _entries.fold(0, (sum, entry) => sum + entry.sets);

  double get sessionProgress {
    if (totalSetCount == 0) {
      return 0;
    }
    return (completedSetCount / totalSetCount).clamp(0.0, 1.0);
  }

  void addEntry({required String name, required int sets, required int reps}) {
    _entries.add(
      WorkoutEntry(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim(),
        sets: sets,
        reps: reps,
        loggedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void completeSet(String id) {
    final int index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) {
      return;
    }
    final WorkoutEntry entry = _entries[index];
    if (entry.isComplete) {
      return;
    }
    _entries[index] = entry.copyWith(completedSets: entry.completedSets + 1);
    notifyListeners();
  }

  void undoSet(String id) {
    final int index = _entries.indexWhere((entry) => entry.id == id);
    if (index < 0) {
      return;
    }
    final WorkoutEntry entry = _entries[index];
    if (entry.completedSets == 0) {
      return;
    }
    _entries[index] = entry.copyWith(completedSets: entry.completedSets - 1);
    notifyListeners();
  }

  void removeEntry(String id) {
    final int removed = _entries.length;
    _entries.removeWhere((entry) => entry.id == id);
    if (_entries.length != removed) {
      notifyListeners();
    }
  }
}
