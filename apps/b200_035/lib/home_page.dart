import 'package:flutter/material.dart';

import 'exercise_dialog.dart';
import 'workout_log.dart';

class WorkoutHomePage extends StatefulWidget {
  const WorkoutHomePage({super.key});

  @override
  State<WorkoutHomePage> createState() => _WorkoutHomePageState();
}

class _WorkoutHomePageState extends State<WorkoutHomePage> {
  final WorkoutLog _log = WorkoutLog();

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  Future<void> _openAddDialog() async {
    final ExerciseDraft? draft = await showExerciseDialog(context);
    if (!mounted || draft == null) {
      return;
    }
    _log.addExercise(name: draft.name, sets: draft.sets, reps: draft.reps);
  }

  Future<void> _openEditDialog(Exercise exercise) async {
    final ExerciseDraft? draft = await showExerciseDialog(
      context,
      initial: exercise,
    );
    if (!mounted || draft == null) {
      return;
    }
    _log.updateExercise(
      exercise,
      name: draft.name,
      sets: draft.sets,
      reps: draft.reps,
    );
  }

  Future<void> _confirmClear() async {
    final bool confirmed = await _confirm(
      title: 'Clear workout?',
      message: 'All exercises and completed sets will be removed.',
      confirmLabel: 'Clear',
    );
    if (!mounted || !confirmed) {
      return;
    }
    _log.clear();
  }

  Future<void> _confirmDelete(Exercise exercise) async {
    final bool confirmed = await _confirm(
      title: 'Delete exercise?',
      message: 'Remove "${exercise.name}" from this workout?',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!mounted || !confirmed) {
      return;
    }
    _log.removeExercise(exercise);
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String confirmLabel,
    bool destructive = false,
  }) async {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: destructive
                  ? FilledButton.styleFrom(
                      backgroundColor: scheme.error,
                      foregroundColor: scheme.onError,
                    )
                  : null,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _log,
      builder: (BuildContext context, Widget? child) {
        final List<Exercise> exercises = _log.exercises;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Workout Log'),
            actions: <Widget>[
              if (exercises.isNotEmpty)
                PopupMenuButton<String>(
                  tooltip: 'Workout options',
                  onSelected: (String value) {
                    if (value == 'clear') {
                      _confirmClear();
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'clear',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.delete_sweep_outlined),
                            SizedBox(width: 12),
                            Text('Clear workout'),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
            ],
          ),
          body: SafeArea(
            child: exercises.isEmpty
                ? _EmptyState(onAdd: _openAddDialog)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    children: <Widget>[
                      _SummaryCard(log: _log),
                      const SizedBox(height: 20),
                      Row(
                        children: <Widget>[
                          Text(
                            'Exercises',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const Spacer(),
                          Text(
                            '${exercises.length} '
                            '${exercises.length == 1 ? 'item' : 'items'}',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap a set to log it as complete.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 12),
                      for (final Exercise exercise in exercises)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _ExerciseCard(
                            exercise: exercise,
                            onToggleSet: (int index) =>
                                _log.toggleSet(exercise, index),
                            onEdit: () => _openEditDialog(exercise),
                            onDelete: () => _confirmDelete(exercise),
                          ),
                        ),
                    ],
                  ),
          ),
          floatingActionButton: exercises.isEmpty
              ? null
              : FloatingActionButton.extended(
                  onPressed: _openAddDialog,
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
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.fitness_center,
                  size: 48,
                  color: scheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'No exercises yet',
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Build your workout by adding exercises, then tap each set '
                'as you finish it. Your sets and reps stay in memory for '
                'this session.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('Add first exercise'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.log});

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final Color onContainer = scheme.onPrimaryContainer;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.today_outlined, color: onContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Today's workout",
                    style: textTheme.titleMedium?.copyWith(
                      color: onContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '${log.completedSets}/${log.totalSets} sets',
                  style: textTheme.labelLarge?.copyWith(color: onContainer),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: log.progress,
                minHeight: 8,
                color: onContainer,
                backgroundColor: onContainer.withValues(alpha: 0.18),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                _Stat(
                  value: '${log.exerciseCount}',
                  label: 'Exercises',
                  color: onContainer,
                ),
                _StatDivider(color: onContainer),
                _Stat(
                  value: '${log.completedSets}',
                  label: 'Sets done',
                  color: onContainer,
                ),
                _StatDivider(color: onContainer),
                _Stat(
                  value: '${log.completedReps}',
                  label: 'Reps done',
                  color: onContainer,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: color.withValues(alpha: 0.18),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  const _ExerciseCard({
    required this.exercise,
    required this.onToggleSet,
    required this.onEdit,
    required this.onDelete,
  });

  final Exercise exercise;
  final ValueChanged<int> onToggleSet;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: exercise.isComplete
            ? BorderSide(color: scheme.primary, width: 1.5)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                CircleAvatar(
                  backgroundColor: scheme.secondaryContainer,
                  child: Icon(
                    Icons.fitness_center,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        exercise.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${exercise.sets} sets × ${exercise.reps} reps',
                        style: textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Exercise options',
                  onSelected: (String value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (BuildContext context) {
                    return const <PopupMenuEntry<String>>[
                      PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 12),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: <Widget>[
                            Icon(Icons.delete_outline, size: 20),
                            SizedBox(width: 12),
                            Text('Delete'),
                          ],
                        ),
                      ),
                    ];
                  },
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Text(
                  'Sets',
                  style: textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${exercise.completedSets}/${exercise.sets} done',
                  style: textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int index = 0; index < exercise.sets; index++)
                  FilterChip(
                    label: Text('${index + 1} × ${exercise.reps}'),
                    tooltip:
                        'Set ${index + 1}: ${exercise.reps} reps',
                    selected: exercise.completed.contains(index),
                    showCheckmark: true,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => onToggleSet(index),
                  ),
              ],
            ),
            if (exercise.isComplete) ...<Widget>[
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Icon(Icons.check_circle, size: 18, color: scheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    'All sets complete',
                    style: textTheme.labelMedium?.copyWith(
                      color: scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
