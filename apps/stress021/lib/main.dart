import 'package:flutter/material.dart';

void main() {
  runApp(const StressStress021App());
}

class Note {
  Note({required this.id, required this.title, required this.body});

  final String id;
  final String title;
  final String body;
}

class NotesStore extends ChangeNotifier {
  final List<Note> _notes = [
    Note(
      id: 'n1',
      title: 'Welcome',
      body: 'Tap the + button to add your first note.',
    ),
  ];

  List<Note> get notes => List.unmodifiable(_notes);

  void addNote(String title, String body) {
    _notes.add(Note(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title.trim().isEmpty ? 'Untitled' : title.trim(),
      body: body.trim(),
    ));
    notifyListeners();
  }

  void removeNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    notifyListeners();
  }
}

class StressStress021App extends StatelessWidget {
  const StressStress021App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress021',
      theme: ThemeData(useMaterial3: true),
      darkTheme: ThemeData(useMaterial3: true, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const NotesHomePage(),
    );
  }
}

class NotesHomePage extends StatefulWidget {
  const NotesHomePage({super.key});

  @override
  State<NotesHomePage> createState() => _NotesHomePageState();
}

class _NotesHomePageState extends State<NotesHomePage> {
  final NotesStore _store = NotesStore();

  Future<void> _openAddNoteScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddNoteScreen(onSave: _store.addNote),
      ),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final notes = _store.notes;
    return Scaffold(
      appBar: AppBar(title: const Text('Stress stress021')),
      body: notes.isEmpty
          ? const Center(
              child: Text('No notes yet.\nTap + to add one.',
                  textAlign: TextAlign.center),
            )
          : ListView.builder(
              itemCount: notes.length,
              itemBuilder: (context, index) {
                final note = notes[index];
                return Dismissible(
                  key: ValueKey(note.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Theme.of(context).colorScheme.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete),
                  ),
                  onDismissed: (_) {
                    final removed = note;
                    _store.removeNote(note.id);
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Deleted "${removed.title}"'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () {
                            _store._notes.insert(index, removed);
                            setState(() {});
                          },
                        ),
                      ),
                    );
                  },
                  child: ListTile(
                    leading: const Icon(Icons.notes),
                    title: Text(note.title),
                    subtitle: note.body.isEmpty
                        ? null
                        : Text(
                            note.body,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('add_note_fab'),
        onPressed: _openAddNoteScreen,
        tooltip: 'Add note',
        child: const Icon(Icons.add),
      ),
    );
  }
}

class AddNoteScreen extends StatefulWidget {
  const AddNoteScreen({super.key, required this.onSave});

  final void Function(String title, String body) onSave;

  @override
  State<AddNoteScreen> createState() => _AddNoteScreenState();
}

class _AddNoteScreenState extends State<AddNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSave(_titleController.text, _bodyController.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Save note',
            onPressed: _save,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                key: const ValueKey('title_field'),
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextFormField(
                  key: const ValueKey('body_field'),
                  controller: _bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Note',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.save),
                  label: const Text('Save note'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
