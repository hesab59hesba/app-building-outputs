import 'package:flutter/foundation.dart';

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

  List<Note> get notes => List<Note>.unmodifiable(_notes);
  bool get isEmpty => _notes.isEmpty;
  int get count => _notes.length;

  void add(Note note) {
    _notes.insert(0, note);
    notifyListeners();
  }

  void remove(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
