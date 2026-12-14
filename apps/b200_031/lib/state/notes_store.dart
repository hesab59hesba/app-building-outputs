import 'package:flutter/foundation.dart';

import '../models/note.dart';

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = <Note>[];
  int _nextId = 1;

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  bool get isEmpty => _notes.isEmpty;

  void add(NoteDraft draft) {
    final title = draft.title.trim();
    if (title.isEmpty && draft.body.trim().isEmpty) {
      return;
    }
    _notes.insert(
      0,
      Note(
        id: '${_nextId++}',
        title: title.isEmpty ? 'Untitled' : title,
        body: draft.body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void update(Note note, NoteDraft draft) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index == -1) return;
    final title = draft.title.trim();
    if (title.isEmpty && draft.body.trim().isEmpty) {
      return;
    }
    _notes[index] = note.copyWith(
      title: title.isEmpty ? 'Untitled' : title,
      body: draft.body.trim(),
    );
    notifyListeners();
  }

  void remove(String id) {
    final removed = _notes.indexWhere((n) => n.id == id);
    if (removed == -1) return;
    _notes.removeAt(removed);
    notifyListeners();
  }
}
