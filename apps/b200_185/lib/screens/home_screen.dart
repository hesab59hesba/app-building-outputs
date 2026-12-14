import 'package:flutter/material.dart';

import '../models/workout_entry.dart';
import '../state/workout_log.dart';
import '../widgets/add_entry_sheet.dart';
import '../widgets/entry_card.dart';
import '../widgets/summary_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.log});

  final WorkoutLog log;

  Future<void> _openAddSheet(BuildContext context) async {
    final draft = await showModalBottomSheet<WorkoutDraft>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => const AddEntrySheet(),
    );

    if (draft == null) return;

    log.add(draft);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Logged ${draft.exercise}'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text(
          'This removes every logged entry from the current session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (shouldClear ?? false) log.clear();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: [
              if (!log.isEmpty)
                PopupMenuButton<String>(
                  tooltip: 'More options',
                  onSelected: (value) {
                    if (value == 'clear') _confirmClear(context);
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem<String>(
                      value: 'clear',
                      child: ListTile(
                        leading: Icon(Icons.delete_sweep_outlined),
                        title: Text('Clear all'),
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                ),
            ],
          ),
          body: log.isEmpty
              ? _EmptyState(onAdd: () => _openAddSheet(context))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  children: [
                    SummaryCard(log: log),
                    const SizedBox(height: 16),
                    ...log.entries.map(
                      (entry) => EntryCard(
                        key: ValueKey<String>(entry.id),
                        entry: entry,
                        onDelete: () => log.remove(entry.id),
                      ),
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openAddSheet(context),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Text('💪', style: TextStyle(fontSize: 44)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No sets logged yet',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Add exercise" to record your first '
              'sets and reps for this workout.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add first exercise'),
            ),
          ],
        ),
      ),
    );
  }
}
