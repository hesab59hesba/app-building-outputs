import 'package:flutter/material.dart';

import 'dialogs.dart';
import 'models.dart';
import 'store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutStore _store = WorkoutStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  Future<void> _showAddSheet() async {
    final result = await showModalBottomSheet<({String name, int sets, int reps})>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddExerciseSheet(),
    );
    if (result != null) {
      _store.addExercise(result.name, result.sets, result.reps);
    }
  }

  Future<void> _logSet(Exercise exercise) async {
    final reps = await showDialog<int>(
      context: context,
      builder: (_) => LogSetDialog(exercise: exercise),
    );
    if (reps != null) {
      _store.logSet(exercise.id, reps);
    }
  }

  /// Shows a confirmation dialog; returns true when the user chooses remove.
  Future<bool> _confirmDelete(Exercise exercise) async {
    final deleted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${exercise.name}?'),
        content:
            const Text('This exercise and its logged sets will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    return deleted ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final exercises = _store.exercises;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            backgroundColor:
                Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add exercise'),
          ),
          body: exercises.isEmpty
              ? _EmptyState(onAdd: _showAddSheet)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Today: ${_store.totalCompletedSets}/'
                              '${_store.totalTargetSets} sets · '
                              '${_store.totalReps} reps',
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.only(bottom: 96),
                        itemCount: exercises.length,
                        itemBuilder: (context, index) {
                          final exercise = exercises[index];
                          return Dismissible(
                            key: ValueKey(exercise.id),
                            direction: DismissDirection.endToStart,
                            background: const _DeleteBackground(),
                            confirmDismiss: (_) => _confirmDelete(exercise),
                            onDismissed: (_) =>
                                _store.removeExercise(exercise.id),
                            child: _ExerciseCard(
                              exercise: exercise,
                              onLogSet: () => _logSet(exercise),
                              onUndo: () => _store.undoLastSet(exercise.id),
                              onDelete: () async {
                                if (await _confirmDelete(exercise)) {
                                  _store.removeExercise(exercise.id);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  ],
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
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.fitness_center,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 12),
          Text('No exercises yet', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'Tap "Add exercise" to start\nlogging sets and reps.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.errorContainer,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 24),
      child: Icon(
        Icons.delete_outline,
        color: Theme.of(context).colorScheme.onErrorContainer,
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onLogSet,
    required this.onUndo,
    required this.onDelete,
  });

  final Exercise exercise;
  final VoidCallback onLogSet;
  final VoidCallback onUndo;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = exercise.isComplete;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (done)
                  Chip(
                    avatar: const Icon(Icons.check_circle, size: 18),
                    label: const Text('Done'),
                    visualDensity: VisualDensity.compact,
                  ),
                IconButton(
                  tooltip: 'Remove exercise',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Target: ${exercise.targetSets} × ${exercise.targetReps}'
              '${exercise.completedSets > 0 ? ' · Logged: ${exercise.loggedReps.join(', ')}' : ''}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: exercise.completedSets / exercise.targetSets,
              minHeight: 6,
              borderRadius: BorderRadius.circular(3),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: done ? null : onLogSet,
                  icon: Icon(done ? Icons.check : Icons.add),
                  label: Text(done ? 'Complete' : 'Log set'),
                ),
                const Spacer(),
                Text(
                  '${exercise.completedSets}/${exercise.targetSets} sets',
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
                IconButton(
                  tooltip: 'Undo last set',
                  icon: const Icon(Icons.undo),
                  onPressed: exercise.completedSets > 0 ? onUndo : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
