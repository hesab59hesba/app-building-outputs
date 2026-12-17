const _arabicDigits = <String>[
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

String arabicNumber(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (final digit in digits.split('')) {
    final index = int.tryParse(digit);
    buffer.write(index == null ? digit : _arabicDigits[index]);
  }
  return buffer.toString();
}

String countLabel(int value, String singular, String plural) {
  return '${arabicNumber(value)} ${value == 1 ? singular : plural}';
}
