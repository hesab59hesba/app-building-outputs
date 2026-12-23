import 'package:flutter/material.dart';

import '../models/counter_entry.dart';

enum _CardAction { edit, delete }

/// A single counter card with a large day count and a one-tap reset.
class CounterCard extends StatelessWidget {
  const CounterCard({
    super.key,
    required this.entry,
    required this.today,
    required this.onReset,
    required this.onEdit,
    required this.onDelete,
    this.showEvent = true,
  });

  final CounterEntry entry;
  final DateTime today;
  final VoidCallback onReset;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool showEvent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final reading = entry.readAt(today);
    final hasPerson = entry.person.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 8, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (showEvent) ...[
                          Text(
                            entry.event,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                        ],
                        Row(
                          children: [
                            Icon(
                              hasPerson
                                  ? Icons.person_outline_rounded
                                  : Icons.groups_outlined,
                              size: 16,
                              color: colors.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                hasPerson
                                    ? 'For ${entry.person}'
                                    : 'For anyone',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<_CardAction>(
                  tooltip: 'More options',
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: colors.onSurfaceVariant,
                  ),
                  onSelected: (action) {
                    switch (action) {
                      case _CardAction.edit:
                        onEdit();
                      case _CardAction.delete:
                        onDelete();
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<_CardAction>(
                      value: _CardAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                      ),
                    ),
                    PopupMenuItem<_CardAction>(
                      value: _CardAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline_rounded,
                        label: 'Delete',
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          label: '${reading.count} ${reading.caption}',
                          child: ExcludeSemantics(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                '${reading.count}',
                                style: theme.textTheme.displayMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                  height: 1.05,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          reading.caption,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    key: Key('reset-${entry.id}'),
                    onPressed: reading.isAtZero ? null : onReset,
                    icon: const Icon(Icons.restart_alt_rounded, size: 20),
                    label: const Text('Reset'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 12),
        Text(label),
      ],
    );
  }
}
