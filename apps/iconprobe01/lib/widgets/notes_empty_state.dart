import 'package:flutter/material.dart';

/// Purposeful empty states for "no notes yet" and "no search matches".
class NotesEmptyState extends StatelessWidget {
  const NotesEmptyState({
    super.key,
    required this.filtered,
    this.onClearSearch,
  });

  final bool filtered;
  final VoidCallback? onClearSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final icon = filtered ? Icons.search_off_rounded : Icons.edit_note_rounded;
    final title = filtered ? 'Nothing matches' : 'A blank page awaits';
    final body = filtered
        ? 'Try a different word, or clear the search to see every note.'
        : 'Capture a thought, a list, or a spark. Everything you write stays '
            'right here on this device.';

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 36, 32, 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Icon(icon, size: 42, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 22),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
          if (filtered) ...[
            const SizedBox(height: 18),
            TextButton.icon(
              onPressed: onClearSearch,
              icon: const Icon(Icons.close_rounded),
              label: const Text('Clear search'),
            ),
          ],
        ],
      ),
    );
  }
}
