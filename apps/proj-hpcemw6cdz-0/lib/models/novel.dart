import '../core/book_category.dart';

class Novel {
  const Novel({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.category,
    required this.pdfPath,
    required this.coverPath,
    required this.published,
    required this.createdAt,
    required this.updatedAt,
    required this.readCount,
    required this.downloadCount,
    this.pages,
  });

  final int id;
  final String title;
  final String author;
  final String description;
  final BookCategory category;
  final int? pages;
  final String pdfPath;
  final String? coverPath;
  final bool published;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int readCount;
  final int downloadCount;

  factory Novel.fromMap(Map<String, Object?> map) {
    return Novel(
      id: map['id'] as int,
      title: map['title'] as String,
      author: map['author'] as String,
      description: map['description'] as String,
      category: BookCategory.fromKey(map['category'] as String?),
      pages: map['pages'] as int?,
      pdfPath: map['pdf_path'] as String,
      coverPath: map['cover_path'] as String?,
      published: (map['published'] as int? ?? 0) == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int? ?? 0,
      ),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        map['updated_at'] as int? ?? 0,
      ),
      readCount: map['read_count'] as int? ?? 0,
      downloadCount: map['download_count'] as int? ?? 0,
    );
  }
}

class NovelDraft {
  const NovelDraft({
    required this.title,
    required this.author,
    required this.description,
    required this.category,
    required this.published,
    this.pages,
  });

  final String title;
  final String author;
  final String description;
  final BookCategory category;
  final int? pages;
  final bool published;
}
