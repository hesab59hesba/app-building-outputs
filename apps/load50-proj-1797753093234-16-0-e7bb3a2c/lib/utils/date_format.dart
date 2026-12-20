const _weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const _weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

const _monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String fullDateLabel(DateTime date) =>
    '${_weekdayNames[date.weekday - 1]}, ${_monthNames[date.month - 1]} ${date.day}';

const _monthShort = [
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

String weekdayShortLabel(DateTime date) => _weekdayShort[date.weekday - 1];

String monthDayLabel(DateTime date) =>
    '${_monthShort[date.month - 1]} ${date.day}';
