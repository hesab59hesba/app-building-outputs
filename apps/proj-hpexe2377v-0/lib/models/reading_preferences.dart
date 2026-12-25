enum ReaderTone { auto, paper, light, dark }

class ReadingPreferences {
  const ReadingPreferences({
    this.fontSize = 20,
    this.lineHeight = 1.9,
    this.tone = ReaderTone.auto,
  });

  final double fontSize;
  final double lineHeight;
  final ReaderTone tone;

  bool get isDefault =>
      fontSize == 20 && lineHeight == 1.9 && tone == ReaderTone.auto;

  ReadingPreferences copyWith({
    double? fontSize,
    double? lineHeight,
    ReaderTone? tone,
  }) {
    return ReadingPreferences(
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      tone: tone ?? this.tone,
    );
  }
}
