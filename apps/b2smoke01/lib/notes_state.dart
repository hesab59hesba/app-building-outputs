import 'package:flutter/foundation.dart';

import 'models/note.dart';

class NotesState extends ChangeNotifier {
  final List<Note> _notes = <Note>[];

  List<Note> get notes => List<Note>.unmodifiable(_notes);

  void addNote(String title, String body) {
    _notes.add(Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim(),
      body: body.trim(),
    ));
    notifyListeners();
  }

  void removeNote(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}
