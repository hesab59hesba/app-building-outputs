import 'package:flutter/material.dart';

import 'dialogs.dart';
import 'models.dart';
import 'store.dart';
import 'workout_detail_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.store});

  final WorkoutStore store;

  Future<void> _createWorkout(BuildContext context) async {
    final name = await promptText(
      context,
      title: 'New workout',
      hint: 'e.g. Push Day',
      confirmLabel: 'Create',
    );
    if (name == null) return;
    final workout = store.addWorkout(name);
    if (!context.mounted) return;
    _openWorkout(context, workout);
  }

  void _openWorkout(BuildContext context, Workout workout) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutDetailPage(store: store, workoutId: workout.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createWorkout(context),
        icon: const Icon(Icons.add),
        label: const Text('New workout'),
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final workouts = store.workouts;
          if (workouts.isEmpty) {
            return const _EmptyState();
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            itemCount: workouts.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final workout = workouts[index];
              return _WorkoutCard(
                workout: workout,
                onTap: () => _openWorkout(context, workout),
                onRename: () async {
                  final name = await promptText(
                    context,
                    title: 'Rename workout',
                    initialValue: workout.name,
                  );
                  if (name != null) {
                    store.renameWorkout(workout.id, name);
                  }
                },
                onDelete: () => _confirmDelete(context, workout),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Workout workout) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete workout?'),
        content: Text('"${workout.name}" and its logged sets will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      store.removeWorkout(workout.id);
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('🏋️', style: TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              'No workouts yet',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "New workout" to start logging sets and reps.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkoutCard extends StatelessWidget {
  const _WorkoutCard({
    required this.workout,
    required this.onTap,
    required this.onRename,
    required this.onDelete,
  });

  final Workout workout;
  final VoidCallback onTap;
  final VoidCallback onRename;
  final VoidCallback onDelete;

  static const List<String> _emojis = ['💪', '🔥', '🏃', '🧘', '🚴', '🥇'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emoji = _emojis[workout.id.hashCode.abs() % _emojis.length];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(emoji, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(workout),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'rename') onRename();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'rename', child: Text('Rename')),
                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _subtitle(Workout workout) {
    final exercises = workout.exercises.length;
    final sets = workout.totalSets;
    final reps = workout.totalReps;
    if (exercises == 0) return 'No exercises yet · tap to add';
    final parts = <String>[
      '$exercises exercise${exercises == 1 ? '' : 's'}',
      '$sets set${sets == 1 ? '' : 's'}',
      '$reps reps',
    ];
    return parts.join(' · ');
  }
}
