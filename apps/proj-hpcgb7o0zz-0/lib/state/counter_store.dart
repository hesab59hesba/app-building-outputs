import 'package:flutter/foundation.dart';

import '../models/counter_entry.dart';

/// In-memory store for day counters. Counts are always derived from the start
/// date and the current day, so they stay correct across midnight.
class CounterStore extends ChangeNotifier {
  CounterStore({List<CounterEntry>? entries, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now,
        _entries = List<CounterEntry>.of(entries ?? const []) {
    if (entries == null) {
      _entries.addAll(_seedEntries(today));
    }
    _nextId = _entries.length + 1;
  }

  final DateTime Function() _clock;
  final List<CounterEntry> _entries;
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<CounterEntry> get entries => List<CounterEntry>.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  bool get isNotEmpty => _entries.isNotEmpty;

  static List<CounterEntry> _seedEntries(DateTime today) => [
        CounterEntry(
          id: 'seed-1',
          person: 'Sara',
          event: 'Learning Flutter',
          startDate: shiftDays(today, -100),
        ),
        CounterEntry(
          id: 'seed-2',
          person: 'Omar',
          event: 'First day at new job',
          startDate: shiftDays(today, -21),
        ),
        CounterEntry(
          id: 'seed-3',
          event: 'Daily walk streak',
          startDate: shiftDays(today, -7),
        ),
      ];

  CounterEntry addEntry({
    required String event,
    String person = '',
    required DateTime startDate,
  }) {
    final entry = CounterEntry(
      id: 'entry-${_nextId++}',
      event: event.trim(),
      person: person.trim(),
      startDate: dateOnly(startDate),
    );
    _entries.insert(0, entry);
    notifyListeners();
    return entry;
  }

  void updateEntry(CounterEntry updated) {
    final index = _entries.indexWhere((entry) => entry.id == updated.id);
    if (index == -1) return;
    _entries[index] = updated;
    notifyListeners();
  }

  /// Sets the counter's start date to today so it reads zero. Returns the
  /// previous version of the counter so callers can offer an undo.
  CounterEntry? resetToZero(String id) {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return null;
    final previous = _entries[index];
    _entries[index] = previous.copyWith(startDate: today);
    notifyListeners();
    return previous;
  }

  /// Removes a counter and returns it so callers can offer an undo.
  CounterEntry? removeEntry(String id) {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) return null;
    final removed = _entries.removeAt(index);
    notifyListeners();
    return removed;
  }

  /// Puts a counter back, in place when it still exists, otherwise on top.
  void restoreEntry(CounterEntry entry) {
    final index = _entries.indexWhere((item) => item.id == entry.id);
    if (index == -1) {
      _entries.insert(0, entry);
    } else {
      _entries[index] = entry;
    }
    notifyListeners();
  }
}
