const List<String> kMonthNames = <String>[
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

const List<String> kWeekdayNames = <String>[
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> kWeekdayShort = <String>[
  'ن',
  'ث',
  'ر',
  'خ',
  'ج',
  'س',
  'ح',
];

String formatAmount(double value, {int decimals = 2}) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  var integer = parts[0];
  integer = integer.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  var fraction = parts.length > 1 ? parts[1] : '';
  fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
  final text = fraction.isEmpty ? integer : '$integer.$fraction';
  return negative ? '-$text' : text;
}

String money(double value) => '${formatAmount(value)} ر.س';

String monthLabel(DateTime date) => '${kMonthNames[date.month - 1]} ${date.year}';

String weekdayName(DateTime date) => kWeekdayNames[date.weekday - 1];

String weekdayShort(DateTime date) => kWeekdayShort[date.weekday - 1];

String monthDay(DateTime date) => '${date.day} ${kMonthNames[date.month - 1]}';

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

int daysInMonth(DateTime date) => DateTime(date.year, date.month + 1, 0).day;

String friendlyDate(DateTime date, DateTime today) {
  final day = dateOnly(date);
  final base = dateOnly(today);
  final diff = base.difference(day).inDays;
  if (diff == 0) return 'اليوم';
  if (diff == 1) return 'أمس';
  if (date.year != today.year) {
    return '${weekdayName(date)} ${date.day} ${kMonthNames[date.month - 1]} ${date.year}';
  }
  return '${weekdayName(date)} ${monthDay(date)}';
}

String selectedDateLabel(DateTime date, DateTime today) {
  final label = friendlyDate(date, today);
  if (label == 'اليوم' || label == 'أمس') {
    return '$label · ${weekdayName(date)} ${monthDay(date)}';
  }
  return label;
}

double? parseAmount(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= 0x0660 && rune <= 0x0669) {
      buffer.writeCharCode(0x30 + rune - 0x0660);
    } else if (rune >= 0x06F0 && rune <= 0x06F9) {
      buffer.writeCharCode(0x30 + rune - 0x06F0);
    } else if (rune == 0x066B || rune == 0x066C || rune == 0x060C) {
      buffer.write(rune == 0x066C ? ',' : '.');
    } else {
      buffer.writeCharCode(rune);
    }
  }
  final cleaned = buffer
      .toString()
      .replaceAll(',', '')
      .replaceAll(' ', '')
      .replaceAll('٫', '.');
  if (cleaned.isEmpty) return null;
  return double.tryParse(cleaned);
}

String clockLabel(DateTime date) {
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  final suffix = date.hour < 12 ? 'ص' : 'م';
  return '$hour12:$minute $suffix';
}
