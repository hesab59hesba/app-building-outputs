import 'package:flutter/widgets.dart';

import '../models/note.dart';

/// How the home list is ordered. Pinned notes always float to the top.
enum NoteSort { recent, alphabetical }

/// The in-memory source of truth for the app. Notes live only on this device
/// and only for this session, which is all a focused MVP needs.
class NotesStore extends ChangeNotifier {
  NotesStore();

  final List<Note> _notes = <Note>[];
  bool _loading = true;
  int _sequence = 0;

  bool get isLoading => _loading;
  List<Note> get notes => List<Note>.unmodifiable(_notes);
  int get pinnedCount => _notes.where((note) => note.pinned).length;

  Future<void> load() async {
    await Future<void>.delayed(const Duration(milliseconds: 420));
    final now = DateTime.now();
    _notes.addAll(<Note>[
      Note(
        id: _nextId(),
        title: 'Weekend market list',
        body: 'Olive oil\nSourdough\nTwo lemons\nFresh basil',
        updatedAt: now.subtract(const Duration(minutes: 42)),
        pinned: true,
        accent: NoteAccent.moss,
      ),
      Note(
        id: _nextId(),
        title: 'Reading nook',
        body:
            'Move the floor lamp closer to the armchair. Look for a small side '
            'table and a wool throw in a warm neutral.',
        updatedAt: now.subtract(const Duration(hours: 5)),
        accent: NoteAccent.ochre,
      ),
      Note(
        id: _nextId(),
        title: 'Call with Priya',
        body: 'Ask about the studio timeline. Share the draft outline before '
            'Thursday.',
        updatedAt: now.subtract(const Duration(days: 1, hours: 3)),
        accent: NoteAccent.slate,
      ),
    ]);
    _loading = false;
    notifyListeners();
  }

  List<Note> visibleNotes({required String query, required NoteSort sort}) {
    final needle = query.trim().toLowerCase();
    final result = _notes.where((note) {
      if (needle.isEmpty) return true;
      return note.title.toLowerCase().contains(needle) ||
          note.body.toLowerCase().contains(needle);
    }).toList();

    if (sort == NoteSort.recent) {
      result.sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return b.updatedAt.compareTo(a.updatedAt);
      });
    } else {
      result.sort((a, b) {
        if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });
    }
    return result;
  }

  Note? findById(String id) {
    for (final note in _notes) {
      if (note.id == id) return note;
    }
    return null;
  }

  void save({
    Note? note,
    required String title,
    required String body,
    required bool pinned,
    required NoteAccent accent,
  }) {
    final trimmedBody = body.trim();
    final trimmedTitle = title.trim();
    final safeTitle =
        trimmedTitle.isEmpty ? Note.deriveTitle(trimmedBody) : trimmedTitle;

    if (note == null) {
      _notes.insert(
        0,
        Note(
          id: _nextId(),
          title: safeTitle,
          body: trimmedBody,
          updatedAt: DateTime.now(),
          pinned: pinned,
          accent: accent,
        ),
      );
    } else {
      note
        ..title = safeTitle
        ..body = trimmedBody
        ..pinned = pinned
        ..accent = accent
        ..updatedAt = DateTime.now();
    }
    notifyListeners();
  }

  Note? delete(String id) {
    final index = _notes.indexWhere((note) => note.id == id);
    if (index < 0) return null;
    final removed = _notes.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restore(Note note) {
    if (_notes.any((existing) => existing.id == note.id)) return;
    _notes.add(note);
    notifyListeners();
  }

  void togglePin(String id) {
    final note = findById(id);
    if (note == null) return;
    note
      ..pinned = !note.pinned
      ..updatedAt = DateTime.now();
    notifyListeners();
  }

  String _nextId() {
    _sequence += 1;
    return '${DateTime.now().microsecondsSinceEpoch}-$_sequence';
  }
}

/// Makes the store available to the widget tree and rebuilds dependents when
/// the store changes.
class NotesScope extends InheritedNotifier<NotesStore> {
  const NotesScope({
    super.key,
    required NotesStore store,
    required super.child,
  }) : super(notifier: store);

  static NotesStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NotesScope>();
    assert(scope != null, 'NotesScope was not found above this context.');
    return scope!.notifier!;
  }
}
