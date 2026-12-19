/// Returns [value] at local midnight.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Adds calendar days without relying on fixed 24-hour durations.
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);

/// Stable key used for completed habit dates, for example `2026-12-19`.
String habitDateKey(DateTime day) {
  final date = dateOnly(day);
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final dayOfMonth = date.day.toString().padLeft(2, '0');
  return '$year-$month-$dayOfMonth';
}
