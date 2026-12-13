import 'package:flutter/material.dart';

import '../models.dart';
import '../store.dart';
import 'exercise_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final exercises = store.exercises;
        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Icon(
                  Icons.fitness_center,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                const Text('Mass mass0030'),
              ],
            ),
            actions: [
              if (exercises.isNotEmpty)
                IconButton(
                  tooltip: 'Clear workout',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirmClear(context),
                ),
            ],
          ),
          body: exercises.isEmpty
              ? _EmptyState(onStart: () => _showNameDialog(context))
              : ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    _SummaryCard(store: store),
                    for (final exercise in exercises)
                      _ExerciseTile(store: store, exercise: exercise),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'add-exercise',
            onPressed: () => _showNameDialog(context),
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
        );
      },
    );
  }

  Future<void> _showNameDialog(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => const _NameDialog(title: 'New exercise'),
    );
    if (name != null && name.trim().isNotEmpty) {
      store.addExercise(name);
    }
  }

  Future<void> _confirmClear(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear workout?'),
        content: const Text('This removes every exercise and set.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.clearAll();
    }
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.store});

  final WorkoutStore store;

  @override
  Widget build(BuildContext context) {
    final stats = <(String, int)>[
      ('Exercises', store.exerciseCount),
      ('Sets', store.totalSets),
      ('Reps', store.totalReps),
      ('Done', store.completedSets),
    ];
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            for (final (label, value) in stats)
              Expanded(
                child: Column(
                  children: [
                    Text(
                      '$value',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelMedium,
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

class _ExerciseTile extends StatelessWidget {
  const _ExerciseTile({required this.store, required this.exercise});

  final WorkoutStore store;
  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final progress =
        exercise.sets.isEmpty ? 0.0 : exercise.completedSets / exercise.sets.length;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.fitness_center,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(
              exercise.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${exercise.completedSets} / ${exercise.sets.length} sets · '
              '${exercise.totalReps} reps',
            ),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ExerciseScreen(
                    store: store,
                    exerciseId: exercise.id,
                  ),
                ),
              );
            },
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'rename') {
                  _rename(context);
                } else if (value == 'delete') {
                  store.removeExercise(exercise.id);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _rename(BuildContext context) async {
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) =>
          _NameDialog(title: 'Rename exercise', initial: exercise.name),
    );
    if (name != null && name.trim().isNotEmpty) {
      store.renameExercise(exercise.id, name);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.note_add_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          const Text('No exercises yet'),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: onStart,
            child: const Text('Add exercise'),
          ),
        ],
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, this.initial});

  final String title;
  final String? initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          labelText: 'Exercise name',
          hintText: 'e.g. Bench press',
        ),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
