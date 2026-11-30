const List<String> _weekdayNames = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

const List<String> _shortWeekdayNames = ['إث', 'ثل', 'أر', 'خم', 'جم', 'سب', 'أح'];

const List<String> _monthNames = [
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

String _twoDigits(int n) => n.toString().padLeft(2, '0');

/// 24h clock label, e.g. `14:30`.
String clockLabel(DateTime t) => '${_twoDigits(t.hour)}:${_twoDigits(t.minute)}';

/// Short weekday label for chart axes.
String shortDayLabel(DateTime d) => _shortWeekdayNames[d.weekday - 1];

/// Full Arabic date label, e.g. `الاثنين 17 نوفمبر`.
String fullDateLabel(DateTime d) =>
      '${_weekdayNames[d.weekday - 1]} ${d.day} ${_monthNames[d.month - 1]}';
