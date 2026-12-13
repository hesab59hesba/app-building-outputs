import 'package:flutter/material.dart';

import 'models.dart';

/// In-memory store of reminders, exposed as a [ChangeNotifier] so widgets
/// rebuild automatically when reminders change.
class ReminderStore extends ChangeNotifier {
  ReminderStore() {
    _reminders.addAll(const [
      PetReminder(
        id: 1,
        petName: 'Bella',
        task: CareTask.feed,
        time: TimeOfDay(hour: 8, minute: 0),
      ),
      PetReminder(
        id: 2,
        petName: 'Milo',
        task: CareTask.medication,
        time: TimeOfDay(hour: 13, minute: 0),
      ),
      PetReminder(
        id: 3,
        petName: 'Bella',
        task: CareTask.walk,
        time: TimeOfDay(hour: 18, minute: 30),
      ),
    ]);
  }

  final List<PetReminder> _reminders = [];
  int _nextId = 4;

  /// All reminders sorted by time of day.
  List<PetReminder> get reminders {
    final sorted = [..._reminders]
      ..sort((a, b) => a.minutesOfDay.compareTo(b.minutesOfDay));
    return sorted;
  }

  int get pendingCount => _reminders.where((r) => !r.done).length;

  void add({
    required String petName,
    required CareTask task,
    required TimeOfDay time,
  }) {
    _reminders.add(PetReminder(
      id: _nextId++,
      petName: petName,
      task: task,
      time: time,
    ));
    notifyListeners();
  }

  void toggleDone(int id) {
    final index = _reminders.indexWhere((r) => r.id == id);
    if (index != -1) {
      _reminders[index] = _reminders[index].toggleDone();
      notifyListeners();
    }
  }

  void remove(int id) {
    _reminders.removeWhere((r) => r.id == id);
    notifyListeners();
  }
}
