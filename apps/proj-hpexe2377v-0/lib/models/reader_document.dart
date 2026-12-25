import 'dart:math' as math;

enum CoverTone { sage, amber, rose, sky, lilac }

class ReaderDocument {
  ReaderDocument({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.pages,
    required this.addedAt,
    required this.lastOpenedAt,
    required this.glyph,
    required this.tone,
    this.currentPage = 0,
    this.isCompleted = false,
    this.bookmarkedPages = const <int>{},
  });

  final String id;
  final String title;
  final String author;
  final String category;

  /// Each entry is one page, with paragraphs separated by a blank line.
  final List<String> pages;
  final DateTime addedAt;
  final DateTime lastOpenedAt;
  final int currentPage;
  final bool isCompleted;
  final Set<int> bookmarkedPages;
  final String glyph;
  final CoverTone tone;

  late final int wordCount = pages.fold<int>(
    0,
    (total, page) => total + _countWords(page),
  );

  int get pageCount => pages.length;

  double get progress {
    if (pageCount == 0) return 0;
    final page = currentPage.clamp(0, pageCount - 1).toInt();
    return ((page + 1) / pageCount).clamp(0.0, 1.0).toDouble();
  }

  double get libraryProgress => isCompleted ? 1 : progress;

  int get estimatedMinutes {
    final minutes = (wordCount / 120).ceil();
    return math.max(1, minutes);
  }

  int get remainingMinutes {
    if (pageCount == 0) return 0;
    final current = currentPage.clamp(0, pageCount - 1).toInt();
    var words = 0;
    for (var i = current; i < pageCount; i++) {
      final pageWords = _countWords(pages[i]);
      words += i == current ? (pageWords * 0.6).round() : pageWords;
    }
    return math.max(1, (words / 120).ceil());
  }

  ReaderDocument copyWith({
    int? currentPage,
    bool? isCompleted,
    DateTime? lastOpenedAt,
    Set<int>? bookmarkedPages,
  }) {
    return ReaderDocument(
      id: id,
      title: title,
      author: author,
      category: category,
      pages: pages,
      addedAt: addedAt,
      lastOpenedAt: lastOpenedAt ?? this.lastOpenedAt,
      currentPage: currentPage ?? this.currentPage,
      isCompleted: isCompleted ?? this.isCompleted,
      bookmarkedPages: bookmarkedPages ?? this.bookmarkedPages,
      glyph: glyph,
      tone: tone,
    );
  }

  static int _countWords(String text) {
    return text
        .split(RegExp(r'\s+'))
        .where((word) => word.trim().isNotEmpty)
        .length;
  }
}
