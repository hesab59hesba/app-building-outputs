const List<String> kMonthNames = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// Formats a number with two decimals and thousands separators, e.g. 1234.5 -> 1,234.50.
String formatAmount(double value) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final digits = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}$buffer.${parts[1]}';
}

String money(double value) => '${formatAmount(value)} ر.س';

/// Converts Arabic-Indic digits and separators to plain western digits.
String normalizeDigits(String input) {
  var text = input.trim();
  text = text
      .replaceAll('٫', '.')
      .replaceAll('،', '')
      .replaceAll(',', '.');
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  for (var i = 0; i < 10; i++) {
    text = text.replaceAll(arabic[i], '$i').replaceAll(persian[i], '$i');
  }
  return text;
}

/// Returns a positive amount rounded to two decimals, or null when invalid.
double? parseAmount(String raw) {
  final normalized = normalizeDigits(raw);
  if (normalized.isEmpty) return null;
  final value = double.tryParse(normalized);
  if (value == null || !value.isFinite || value <= 0) return null;
  final rounded = (value * 100).round() / 100;
  if (rounded <= 0) return null;
  return rounded;
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool isSameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

int daysInMonth(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

String monthLabel(DateTime month) =>
    '${kMonthNames[month.month - 1]} ${month.year}';

int _dayNumber(DateTime date) =>
    DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

int daysSince(DateTime date, DateTime now) =>
    _dayNumber(now) - _dayNumber(date);

String dayHeading(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final diff = daysSince(date, today);
  if (diff == 0) return 'اليوم';
  if (diff == 1) return 'أمس';
  final base = '${date.day} ${kMonthNames[date.month - 1]}';
  return date.year == today.year ? base : '$base ${date.year}';
}

String fullDateLabel(DateTime date, {DateTime? now}) {
  final today = now ?? DateTime.now();
  final diff = daysSince(date, today);
  if (diff == 0) return 'اليوم';
  if (diff == 1) return 'أمس';
  return '${date.day} ${kMonthNames[date.month - 1]} ${date.year}';
}

String operationsLabel(int count) {
  if (count == 1) return 'عملية واحدة';
  if (count == 2) return 'عمليتان';
  if (count >= 3 && count <= 10) return '$count عمليات';
  return '$count عملية';
}
