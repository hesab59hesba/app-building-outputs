import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/note.dart';
import '../state/notes_store.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// The add and edit screen. A calm sheet of paper with one primary action
/// resting in the thumb zone.
class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  late bool _pinned;
  late NoteAccent _accent;

  late final String _originalTitle;
  late final String _originalBody;
  late final bool _originalPinned;
  late final NoteAccent _originalAccent;

  bool get _isEditing => widget.note != null;

  bool get _hasContent =>
      _title.text.trim().isNotEmpty || _body.text.trim().isNotEmpty;

  bool get _dirty =>
      _title.text != _originalTitle ||
      _body.text != _originalBody ||
      _pinned != _originalPinned ||
      _accent != _originalAccent;

  int get _wordCount {
    final text = '${_title.text} ${_body.text}'.trim();
    if (text.isEmpty) return 0;
    return text.split(RegExp(r'\s+')).length;
  }

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _title = TextEditingController(text: note?.title ?? '');
    _body = TextEditingController(text: note?.body ?? '');
    _pinned = note?.pinned ?? false;
    _accent = note?.accent ?? NoteAccent.persimmon;
    _originalTitle = _title.text;
    _originalBody = _body.text;
    _originalPinned = _pinned;
    _originalAccent = _accent;
    _title.addListener(_handleTextChanged);
    _body.addListener(_handleTextChanged);
  }

  @override
  void dispose() {
    _title.removeListener(_handleTextChanged);
    _body.removeListener(_handleTextChanged);
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  void _handleTextChanged() {
    setState(() {});
  }

  void _togglePin() {
    setState(() => _pinned = !_pinned);
    HapticFeedback.selectionClick();
  }

  void _selectAccent(NoteAccent accent) {
    if (_accent == accent) return;
    setState(() => _accent = accent);
    HapticFeedback.selectionClick();
  }

  void _save() {
    if (!_hasContent) return;
    final store = NotesScope.of(context);
    store.save(
      note: widget.note,
      title: _title.text,
      body: _body.text,
      pinned: _pinned,
      accent: _accent,
    );
    HapticFeedback.mediumImpact();
    Navigator.of(context).pop();
  }

  Future<void> _handleBack() async {
    if (!_dirty) {
      Navigator.of(context).pop();
      return;
    }
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Discard changes?'),
        content: const Text('Your edits have not been saved yet.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    if (discard == true && mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmDelete() async {
    final note = widget.note;
    if (note == null) return;
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this note?'),
        content: const Text(
          'This note will be removed from your list. You can undo straight '
          'after.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final store = NotesScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final removed = store.delete(note.id);
    HapticFeedback.mediumImpact();
    messenger.hideCurrentSnackBar();
    Navigator.of(context).pop();
    if (removed != null) {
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _buildTopBar(theme),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 4, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _title,
                        autofocus: !_isEditing,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.next,
                        minLines: 1,
                        maxLines: 3,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontSize: 30,
                          letterSpacing: -0.6,
                          height: 1.15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Title',
                          hintStyle: theme.textTheme.headlineMedium?.copyWith(
                            fontSize: 30,
                            letterSpacing: -0.6,
                            color:
                                scheme.onSurfaceVariant.withValues(alpha: 0.6),
                          ),
                          border: InputBorder.none,
                          isCollapsed: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Divider(color: scheme.outlineVariant),
                      const SizedBox(height: 10),
                      Expanded(
                        child: TextField(
                          controller: _body,
                          expands: true,
                          minLines: null,
                          maxLines: null,
                          textAlignVertical: TextAlignVertical.top,
                          keyboardType: TextInputType.multiline,
                          textCapitalization: TextCapitalization.sentences,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Start writing...',
                            hintStyle: theme.textTheme.bodyLarge?.copyWith(
                              color: scheme.onSurfaceVariant
                                  .withValues(alpha: 0.8),
                            ),
                            border: InputBorder.none,
                            isCollapsed: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _buildBottomBar(theme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(ThemeData theme) {
    final scheme = theme.colorScheme;
    return SizedBox(
      height: 56,
      child: Stack(
        children: [
          Positioned(
            left: 8,
            top: 4,
            child: IconButton(
              onPressed: _handleBack,
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          Positioned.fill(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 96),
                child: Text(
                  _isEditing ? 'Edit note' : 'New note',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 8,
            top: 4,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: _togglePin,
                  tooltip: _pinned ? 'Unpin note' : 'Pin note',
                  icon: Icon(
                    _pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                    color: _pinned
                        ? AppAccents.of(_accent)
                        : scheme.onSurfaceVariant,
                  ),
                ),
                if (_isEditing)
                  IconButton(
                    onPressed: _confirmDelete,
                    tooltip: 'Delete note',
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: scheme.error,
                    ),
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    final scheme = theme.colorScheme;
    final mutedLabel = theme.textTheme.labelLarge?.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.2,
      color: scheme.onSurfaceVariant,
    );

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'ACCENT',
                  style: theme.textTheme.labelSmall,
                ),
                const Spacer(),
                Text(
                  _wordCount == 0
                      ? 'Nothing written yet'
                      : countLabel(_wordCount, 'word'),
                  style: mutedLabel,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final entry in AppAccents.all)
                  _AccentDot(
                    color: entry.color,
                    label: entry.label,
                    selected: _accent == entry.accent,
                    onTap: () => _selectAccent(entry.accent),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _hasContent ? _save : null,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Save changes' : 'Save note'),
                style: FilledButton.styleFrom(
                  backgroundColor: scheme.primary,
                  foregroundColor: scheme.onPrimary,
                  disabledBackgroundColor: scheme.surfaceContainerHighest,
                  disabledForegroundColor: scheme.onSurfaceVariant,
                  elevation: 0,
                  textStyle: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  Color _checkColor() {
    return color.computeLuminance() > 0.3
        ? const Color(0xFF1C1A17)
        : const Color(0xFFFFFFFF);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label accent',
      child: InkResponse(
        onTap: onTap,
        radius: 24,
        containedInkWell: true,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: reducedMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : Colors.transparent,
                  width: 2.5,
                ),
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.35),
                          blurRadius: 10,
                          spreadRadius: 1,
                        ),
                      ]
                    : null,
              ),
              child: selected
                  ? Icon(Icons.check_rounded, size: 18, color: _checkColor())
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
