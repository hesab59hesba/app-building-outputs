/// The five ink accents a note can wear.
enum NoteAccent { persimmon, moss, ochre, slate, plum }

/// A single note. Mutable by design: the in-memory store edits notes in place
/// and notifies listeners, which keeps the editor simple.
class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.pinned = false,
    this.accent = NoteAccent.persimmon,
  });

  final String id;
  String title;
  String body;
  DateTime updatedAt;
  bool pinned;
  NoteAccent accent;

  /// A title fallback for notes that start life as a bare thought.
  static String deriveTitle(String body) {
    final firstLine = body
        .trim()
        .split('\n')
        .firstWhere((line) => line.trim().isNotEmpty, orElse: () => '')
        .trim();
    if (firstLine.isEmpty) return 'Untitled note';
    if (firstLine.length <= 48) return firstLine;
    return '${firstLine.substring(0, 48).trimRight()}...';
  }

  int get wordCount {
    final text = '$title $body'.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  String get preview {
    final clean = body.replaceAll('\n', ' ').trim();
    return clean;
  }
}
