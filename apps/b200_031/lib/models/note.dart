class Note {
  const Note({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;

  Note copyWith({String? title, String? body}) {
    return Note(
      id: id,
      title: title ?? this.title,
      body: body ?? this.body,
      createdAt: createdAt,
    );
  }
}

class NoteDraft {
  const NoteDraft({required this.title, required this.body});

  final String title;
  final String body;

  bool get isEmpty => title.trim().isEmpty && body.trim().isEmpty;
}
