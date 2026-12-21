import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    required this.createdAt,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final DateTime createdAt;
  final Set<String> completions;

  bool isDone(DateTime date) => completions.contains(dateKey(date));

  bool toggle(DateTime date) {
    final String key = dateKey(date);
    if (completions.remove(key)) {
      return false;
    }
    completions.add(key);
    return true;
  }

  int get currentStreak {
    final DateTime today = dayOnly(DateTime.now());
    DateTime cursor = today;
    if (!isDone(today)) {
      cursor = addDays(today, -1);
      if (!isDone(cursor)) {
        return 0;
      }
    }
    int streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int get bestStreak {
    if (completions.isEmpty) {
      return 0;
    }
    final List<DateTime> days = completions
        .map(_parseKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (days.isEmpty) {
      return 0;
    }
    int best = 1;
    int run = 1;
    for (int i = 1; i < days.length; i++) {
      final int gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run += 1;
        if (run > best) {
          best = run;
        }
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  int doneInLastDays(int days) {
    final DateTime today = dayOnly(DateTime.now());
    int count = 0;
    for (int i = 0; i < days; i++) {
      if (isDone(addDays(today, -i))) {
        count += 1;
      }
    }
    return count;
  }

  double rateForLastDays(int days) {
    if (days <= 0) {
      return 0;
    }
    return doneInLastDays(days) / days;
  }

  static DateTime? _parseKey(String key) {
    final List<String> parts = key.split('-');
    if (parts.length != 3) {
      return null;
    }
    final int? year = int.tryParse(parts[0]);
    final int? month = int.tryParse(parts[1]);
    final int? day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    return DateTime.utc(year, month, day);
  }
}
