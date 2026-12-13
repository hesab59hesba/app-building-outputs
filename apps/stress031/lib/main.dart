import 'package:flutter/material.dart';

void main() {
  runApp(const NotesApp());
}

class Note {
  Note({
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

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote(String title, String body) {
    final String cleanTitle = title.trim();
    _notes.add(
      Note(
        id: 'note-${_nextId++}',
        title: cleanTitle.isEmpty ? 'Untitled' : cleanTitle,
        body: body.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void removeNote(String id) {
    _notes.removeWhere((Note note) => note.id == id);
    notifyListeners();
  }
}

class NotesApp extends StatefulWidget {
  const NotesApp({super.key});

  @override
  State<NotesApp> createState() => _NotesAppState();
}

class _NotesAppState extends State<NotesApp> {
  final NotesStore _store = NotesStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress031',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: NotesHomePage(store: _store),
    );
  }
}

class NotesHomePage extends StatelessWidget {
  const NotesHomePage({super.key, required this.store});

  final NotesStore store;

  void _openAddNote(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext context) => AddNotePage(store: store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress031')),
      body: ListenableBuilder(
        listenable: store,
        builder: (BuildContext context, Widget? child) {
          final List<Note> notes = store.notes;
          if (notes.isEmpty) {
            return const Center(
              child: Text(
                'No notes yet.\nTap + to add one.',
                textAlign: TextAlign.center,
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            itemCount: notes.length,
            itemBuilder: (BuildContext context, int index) {
              final Note note = notes[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: ListTile(
                  leading: const Icon(Icons.sticky_note_2_outlined),
                  title: Text(note.title),
                  subtitle: note.body.isEmpty
                      ? null
                      : Text(
                          note.body,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Delete note',
                    onPressed: () => store.removeNote(note.id),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add note',
        onPressed: () => _openAddNote(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddNotePage extends StatefulWidget {
  const AddNotePage({super.key, required this.store});

  final NotesStore store;

  @override
  State<AddNotePage> createState() => _AddNotePageState();
}

class _AddNotePageState extends State<AddNotePage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    final String title = _titleController.text.trim();
    final String body = _bodyController.text.trim();
    if (title.isNotEmpty || body.isNotEmpty) {
      widget.store.addNote(title, body);
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add note'),
        actions: <Widget>[
          TextButton(
            onPressed: _save,
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          TextField(
            controller: _titleController,
            autofocus: true,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Title',
              hintText: 'What is this note about?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _bodyController,
            maxLines: 8,
            decoration: const InputDecoration(
              labelText: 'Note',
              alignLabelWithHint: true,
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
