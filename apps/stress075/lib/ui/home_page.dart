import 'package:flutter/material.dart';

import '../models/workout_entry.dart';
import '../state/workout_log.dart';
import 'add_entry_sheet.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddEntrySheet(context, log),
        icon: const Icon(Icons.add),
        label: const Text('Log exercise'),
      ),
      body: ListenableBuilder(
        listenable: log,
        builder: (context, _) {
          final entries = log.entries;
          if (entries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.fitness_center, size: 48),
                  SizedBox(height: 12),
                  Text('No exercises logged yet.'),
                  SizedBox(height: 4),
                  Text('Tap "Log exercise" to start.'),
                ],
              ),
            );
          }
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    '${entries.length} exercises · ${log.totalSets} sets done · ${log.totalReps} total reps',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
              SliverList.builder(
                itemCount: entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return _EntryTile(log: log, entry: entry);
                },
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 88)),
            ],
          );
        },
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.log, required this.entry});

  final WorkoutLog log;
  final WorkoutEntry entry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: Icon(Icons.delete, color: scheme.onErrorContainer),
      ),
      onDismissed: (_) {
        log.remove(entry.id);
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('Removed ${entry.exercise}'),
              action: SnackBarAction(
                label: 'Undo',
                onPressed: () => log.restore(entry),
              ),
            ),
          );
      },
      child: CheckboxListTile(
        value: entry.done,
        onChanged: (_) => log.toggleDone(entry.id),
        title: Text(
          entry.exercise,
          style: TextStyle(
            decoration: entry.done ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(entry.subtitle),
        secondary: const Icon(Icons.fitness_center),
      ),
    );
  }
}
