String timeAgo(int millisSinceEpoch, [DateTime? now]) {
  final current = now ?? DateTime.now();
  final created = DateTime.fromMillisecondsSinceEpoch(millisSinceEpoch);
  final diff = current.difference(created);
  if (diff.inSeconds < 60) return 'الآن';
  if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} د';
  if (diff.inHours < 24) return 'قبل ${diff.inHours} س';
  if (diff.inDays < 7) return 'قبل ${diff.inDays} يوم';
  if (diff.inDays < 30) return 'قبل ${diff.inDays ~/ 7} أسبوع';
  if (diff.inDays < 365) return 'قبل ${diff.inDays ~/ 30} شهر';
  return 'قبل ${diff.inDays ~/ 365} سنة';
}
