import 'package:flutter/foundation.dart';

import 'models.dart';

/// In-memory store of all mood entries, keyed by calendar day.
class MoodStore extends ChangeNotifier {
  final Map<DateTime, MoodEntry> _entries = {};

  int get totalEntries => _entries.length;

  MoodEntry? entryFor(DateTime day) => _entries[dateOnly(day)];

  void setEntry(DateTime day, Mood mood, String note) {
    _entries[dateOnly(day)] = MoodEntry(mood: mood, note: note.trim());
    notifyListeners();
  }

  void deleteEntry(DateTime day) {
    if (_entries.remove(dateOnly(day)) != null) {
      notifyListeners();
    }
  }

  /// Per-mood counts for the given month, used by the overview card.
  Map<Mood, int> countsInMonth(int year, int month) {
    final counts = {for (final mood in Mood.values) mood: 0};
    for (final MapEntry(key: day, value: entry) in _entries.entries) {
      if (day.year == year && day.month == month) {
        counts[entry.mood] = counts[entry.mood]! + 1;
      }
    }
    return counts;
  }
}
