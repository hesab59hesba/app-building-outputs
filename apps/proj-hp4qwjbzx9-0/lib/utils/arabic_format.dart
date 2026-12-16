const List<String> _arabicDigits = [
  '٠',
  '١',
  '٢',
  '٣',
  '٤',
  '٥',
  '٦',
  '٧',
  '٨',
  '٩',
];

const List<String> _months = [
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

const List<String> _weekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

String arabicDigits(Object value) {
  final text = value.toString();
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    final char = String.fromCharCode(rune);
    final index = int.tryParse(char);
    if (index != null) {
      buffer.write(_arabicDigits[index]);
    } else {
      buffer.write(char);
    }
  }
  return buffer.toString();
}

String arabicDate(DateTime date) {
  final weekday = _weekdays[date.weekday - 1];
  final month = _months[date.month - 1];
  return '$weekday، ${arabicDigits(date.day)} $month ${arabicDigits(date.year)}';
}

String greetingFor(DateTime now) {
  final hour = now.hour;
  if (hour < 12) {
    return 'صباح الخير';
  }
  if (hour < 17) {
    return 'مساء الخير';
  }
  return 'طاب مساؤك';
}

String minutesLabel(int minutes) {
  final count = arabicDigits(minutes);
  if (minutes <= 1) {
    return 'دقيقة قراءة';
  }
  if (minutes == 2) {
    return 'دقيقتان للقراءة';
  }
  if (minutes <= 10) {
    return '$count دقائق قراءة';
  }
  return '$count دقيقة قراءة';
}

String relativeAge(int ageMinutes) {
  if (ageMinutes < 60) {
    final count = arabicDigits(ageMinutes);
    if (ageMinutes <= 1) {
      return 'قبل دقيقة';
    }
    if (ageMinutes == 2) {
      return 'قبل دقيقتين';
    }
    if (ageMinutes <= 10) {
      return 'قبل $count دقائق';
    }
    return 'قبل $count دقيقة';
  }
  final hours = ageMinutes ~/ 60;
  if (hours < 24) {
    if (hours == 1) {
      return 'قبل ساعة';
    }
    if (hours == 2) {
      return 'قبل ساعتين';
    }
    if (hours <= 10) {
      return 'قبل ${arabicDigits(hours)} ساعات';
    }
    return 'قبل ${arabicDigits(hours)} ساعة';
  }
  final days = hours ~/ 24;
  if (days == 1) {
    return 'قبل يوم';
  }
  if (days == 2) {
    return 'قبل يومين';
  }
  return 'قبل ${arabicDigits(days)} أيام';
}

String countLabel(int count, String singular, String dual, String plural) {
  if (count == 1) {
    return '$singular';
  }
  if (count == 2) {
    return dual;
  }
  if (count >= 3 && count <= 10) {
    return '${arabicDigits(count)} $plural';
  }
  return '${arabicDigits(count)} $singular';
}
