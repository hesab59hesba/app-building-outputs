String filesCountLabel(int count) {
  if (count == 0) return 'لا ملفات';
  if (count == 1) return 'ملف واحد';
  if (count == 2) return 'ملفان';
  if (count <= 10) return '$count ملفات';
  return '$count ملفاً';
}

String pagesCountLabel(int count) {
  if (count == 1) return 'صفحة واحدة';
  if (count == 2) return 'صفحتان';
  if (count <= 10) return '$count صفحات';
  return '$count صفحة';
}

String minutesLabel(int count) {
  if (count == 1) return 'دقيقة واحدة';
  if (count == 2) return 'دقيقتان';
  if (count <= 10) return '$count دقائق';
  return '$count دقيقة';
}

String percentLabel(double progress) {
  return '${(progress * 100).round()}٪';
}

String percentSemanticsValue(double progress) {
  return '${(progress * 100).round()}';
}

String relativeTimeLabel(DateTime time, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final diff = reference.difference(time);
  if (diff.inMinutes < 1) return 'الآن';
  if (diff.inMinutes < 60) {
    final minutes = diff.inMinutes;
    if (minutes == 1) return 'قبل دقيقة';
    if (minutes == 2) return 'قبل دقيقتين';
    if (minutes <= 10) return 'قبل $minutes دقائق';
    return 'قبل $minutes دقيقة';
  }
  if (diff.inHours < 24) {
    final hours = diff.inHours;
    if (hours == 1) return 'قبل ساعة';
    if (hours == 2) return 'قبل ساعتين';
    if (hours <= 10) return 'قبل $hours ساعات';
    return 'قبل $hours ساعة';
  }
  final days = diff.inDays;
  if (days == 1) return 'أمس';
  if (days == 2) return 'قبل يومين';
  if (days <= 10) return 'قبل $days أيام';
  return 'قبل $days يوماً';
}

String cleanDocumentTitle(String fileName) {
  var title = fileName.trim();
  title = title.replaceAll(RegExp(r'\.pdf$', caseSensitive: false), '');
  title = title.replaceAll(RegExp(r'[_\-]+'), ' ');
  title = title.replaceAll(RegExp(r'\s+'), ' ').trim();
  return title.isEmpty ? 'ملف بدون عنوان' : title;
}
