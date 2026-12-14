import 'package:flutter/material.dart';

import '../models/note.dart';
import 'add_note_screen.dart';

class NotesListScreen extends StatefulWidget {
  const NotesListScreen({super.key});

  @override
  State<NotesListScreen> createState() => _NotesListScreenState();
}

class _NotesListScreenState extends State<NotesListScreen> {
  final List<Note> _notes = <Note>[];

  Future<void> _openAddNote() async {
    final Note? note = await Navigator.of(context).push<Note>(
      MaterialPageRoute<Note>(
        builder: (_) => const AddNoteScreen(),
      ),
    );
    if (note == null) {
      return;
    }
    setState(() => _notes.insert(0, note));
  }

  Future<void> _openEditNote(Note note) async {
    final Note? updated = await Navigator.of(context).push<Note>(
      MaterialPageRoute<Note>(
        builder: (_) => AddNoteScreen(note: note),
      ),
    );
    if (updated == null) {
      return;
    }
    setState(() {
      final int index = _notes.indexWhere((Note n) => n.id == updated.id);
      if (index >= 0) {
        _notes[index] = updated;
      }
    });
  }

  void _deleteNote(Note note) {
    setState(() => _notes.removeWhere((Note n) => n.id == note.id));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Deleted "${note.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => setState(() => _notes.insert(0, note)),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        centerTitle: false,
      ),
      body: _notes.isEmpty
          ? _EmptyState(onCreate: _openAddNote)
          : ListView.separated(
              padding: const EdgeInsets.only(top: 8, bottom: 96),
              itemCount: _notes.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (BuildContext context, int index) {
                final Note note = _notes[index];
                return Dismissible(
                  key: ValueKey<String>(note.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: colors.errorContainer,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Icon(
                      Icons.delete_outline,
                      color: colors.onErrorContainer,
                    ),
                  ),
                  onDismissed: (_) => _deleteNote(note),
                  child: ListTile(
                    onTap: () => _openEditNote(note),
                    leading: CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Text(_initial(note.title)),
                    ),
                    title: Text(
                      note.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: note.body.isEmpty
                        ? null
                        : Text(
                            note.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: Text(
                      _formatDate(note.createdAt),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddNote,
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
    );
  }

  String _initial(String title) {
    final String trimmed = title.trim();
    return trimmed.isEmpty ? '?' : trimmed.substring(0, 1).toUpperCase();
  }

  String _formatDate(DateTime date) {
    final DateTime now = DateTime.now();
    final bool sameDay =
        date.year == now.year && date.month == now.month && date.day == now.day;
    if (sameDay) {
      final String hour = date.hour.toString().padLeft(2, '0');
      final String minute = date.minute.toString().padLeft(2, '0');
      return '$hour:$minute';
    }
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.sticky_note_2_outlined,
              size: 72,
              color: colors.primary,
            ),
            const SizedBox(height: 16),
            Text('No notes yet', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Tap "New note" to capture your first idea.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('Create a note'),
            ),
          ],
        ),
      ),
    );
  }
}
