import 'package:flutter/foundation.dart';

/// A single counter: an event (optionally tied to a person) and the day the
/// count starts from.
@immutable
class CounterEntry {
  const CounterEntry({
    required this.id,
    required this.event,
    required this.startDate,
    this.person = '',
  });

  final String id;
  final String event;
  final String person;
  final DateTime startDate;

  String get personLabel => person.isEmpty ? 'Anyone' : person;

  CounterEntry copyWith({String? event, String? person, DateTime? startDate}) {
    return CounterEntry(
      id: id,
      event: event ?? this.event,
      person: person ?? this.person,
      startDate: startDate ?? this.startDate,
    );
  }

  /// Positive when the start date is in the past, negative when it is in the
  /// future, zero when it is [today].
  CounterReading readAt(DateTime today) {
    final elapsed = daysBetweenDates(startDate, today);
    if (elapsed > 0) {
      final unit = elapsed == 1 ? 'day' : 'days';
      return CounterReading(
        count: elapsed,
        caption: '$unit since ${formatDate(startDate)}',
        isUpcoming: false,
      );
    }
    if (elapsed < 0) {
      final remaining = -elapsed;
      final unit = remaining == 1 ? 'day' : 'days';
      return CounterReading(
        count: remaining,
        caption: '$unit until ${formatDate(startDate)}',
        isUpcoming: true,
      );
    }
    return const CounterReading(
      count: 0,
      caption: 'Started today',
      isUpcoming: false,
    );
  }
}

@immutable
class CounterReading {
  const CounterReading({
    required this.count,
    required this.caption,
    required this.isUpcoming,
  });

  final int count;
  final String caption;
  final bool isUpcoming;

  bool get isAtZero => count == 0;
}

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Shifts [date] by [days] using calendar arithmetic so daylight saving
/// changes never skew a count.
DateTime shiftDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

int daysBetweenDates(DateTime from, DateTime to) {
  final start = DateTime.utc(from.year, from.month, from.day);
  final end = DateTime.utc(to.year, to.month, to.day);
  return end.difference(start).inDays;
}

const List<String> _monthNames = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatDate(DateTime date) =>
    '${date.day} ${_monthNames[date.month - 1]} ${date.year}';
