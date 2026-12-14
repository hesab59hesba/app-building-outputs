import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../utils/format.dart';
import '../widgets/brand_mark.dart';
import '../widgets/capture_bar.dart';
import '../widgets/note_card.dart';
import '../widgets/notes_empty_state.dart';
import '../widgets/notes_skeleton.dart';
import 'note_editor_screen.dart';

/// The list-first home screen: masthead, search, then a stack of spine-edged
/// notes with a single capture action resting in the thumb zone.
class NotesHomeScreen extends StatefulWidget {
  const NotesHomeScreen({super.key});

  @override
  State<NotesHomeScreen> createState() => _NotesHomeScreenState();
}

class _NotesHomeScreenState extends State<NotesHomeScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  NoteSort _sort = NoteSort.recent;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    setState(() => _query = '');
  }

  void _openEditor([Note? note]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NoteEditorScreen(note: note),
      ),
    );
  }

  void _handleDelete(Note note) {
    final store = NotesScope.of(context);
    final removed = store.delete(note.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Note deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restore(removed),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = NotesScope.of(context);
    final notes = store.visibleNotes(query: _query, sort: _sort);
    final hasQuery = _query.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context, store)),
            if (store.isLoading)
              const SliverToBoxAdapter(child: NotesSkeleton())
            else if (notes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: NotesEmptyState(
                  filtered: hasQuery,
                  onClearSearch: _clearSearch,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                sliver: SliverList.separated(
                  itemCount: notes.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final note = notes[index];
                    return NoteCard(
                      key: ValueKey<String>('card-${note.id}'),
                      note: note,
                      onTap: () => _openEditor(note),
                      onDelete: () => _handleDelete(note),
                    );
                  },
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: CaptureBar(onPressed: () => _openEditor()),
    );
  }

  Widget _buildHeader(BuildContext context, NotesStore store) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const BrandMark(),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'ICON PROBE',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ),
              PopupMenuButton<NoteSort>(
                tooltip: 'Sort notes',
                initialValue: _sort,
                icon: Icon(
                  Icons.swap_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (value) => setState(() => _sort = value),
                itemBuilder: (context) => [
                  _sortItem(
                    context,
                    value: NoteSort.recent,
                    label: 'Recent first',
                    icon: Icons.schedule_rounded,
                  ),
                  _sortItem(
                    context,
                    value: NoteSort.alphabetical,
                    label: 'Title A to Z',
                    icon: Icons.sort_by_alpha_rounded,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Notes', style: theme.textTheme.displaySmall),
          const SizedBox(height: 6),
          Text(
            _buildSubtitle(store),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          _SearchField(
            controller: _search,
            onChanged: (value) => setState(() => _query = value),
            onClear: _clearSearch,
          ),
        ],
      ),
    );
  }

  PopupMenuItem<NoteSort> _sortItem(
    BuildContext context, {
    required NoteSort value,
    required String label,
    required IconData icon,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final selected = _sort == value;
    return PopupMenuItem<NoteSort>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          if (selected)
            Icon(Icons.check_rounded, size: 20, color: scheme.primary),
        ],
      ),
    );
  }

  String _buildSubtitle(NotesStore store) {
    if (store.isLoading) return 'Gathering your notes';
    final total = store.notes.length;
    if (total == 0) return 'A place for your thinking.';
    final pinned = store.pinnedCount;
    final base = countLabel(total, 'note');
    if (pinned == 0) return base;
    return '$base · $pinned pinned';
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: scheme.outlineVariant),
    );

    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Search notes',
        hintStyle: theme.textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.85),
        ),
        prefixIcon: Icon(Icons.search_rounded, color: scheme.onSurfaceVariant),
        suffixIcon: controller.text.isEmpty
            ? null
            : IconButton(
                onPressed: onClear,
                tooltip: 'Clear search',
                icon: Icon(
                  Icons.close_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ),
        filled: true,
        fillColor: scheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
    );
  }
}
