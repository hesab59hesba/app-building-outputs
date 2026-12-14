import 'package:flutter/foundation.dart';

@immutable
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
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 0;

  List<Note> get notes => List<Note>.unmodifiable(_notes);
  bool get isEmpty => _notes.isEmpty;
  int get count => _notes.length;

  void add({required String title, required String body}) {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: 'note-${_nextId++}',
        title: trimmedTitle,
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void remove(String id) {
    final before = _notes.length;
    _notes.removeWhere((note) => note.id == id);
    if (_notes.length != before) {
      notifyListeners();
    }
  }
}
