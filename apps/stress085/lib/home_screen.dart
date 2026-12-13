import 'package:flutter/material.dart';

import 'workout_store.dart';

typedef ExerciseDraft = ({String name, int sets, int reps});

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final WorkoutLog _log = WorkoutLog();

  Future<void> _openAddDialog() async {
    final ExerciseDraft? draft = await showDialog<ExerciseDraft>(
      context: context,
      builder: (_) => const _AddEntryDialog(),
    );
    if (draft == null || !mounted) {
      return;
    }
    _log.addEntry(name: draft.name, sets: draft.sets, reps: draft.reps);
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout Log'),
        backgroundColor: scheme.inversePrimary,
      ),
      floatingActionButton: FloatingActionButton(
        key: const Key('add-exercise-fab'),
        tooltip: 'Log an exercise',
        onPressed: _openAddDialog,
        child: const Icon(Icons.add),
      ),
      body: ListenableBuilder(
        listenable: _log,
        builder: (BuildContext context, Widget? _) {
          if (_log.isEmpty) {
            return const _EmptyState();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SummaryCard(log: _log),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: _log.entries.length,
                  itemBuilder: (BuildContext context, int index) {
                    final WorkoutEntry entry = _log.entries[index];
                    return _EntryCard(
                      entry: entry,
                      onCompleteSet: () => _log.completeSet(entry.id),
                      onUndoSet: () => _log.undoSet(entry.id),
                      onRemove: () => _log.removeEntry(entry.id),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.fitness_center, size: 64, color: textTheme.bodyMedium?.color),
          const SizedBox(height: 12),
          const Text('No exercises logged yet'),
          const SizedBox(height: 4),
          Text('Tap + to add your first exercise.', style: textTheme.bodySmall),
        ],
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

    return Card(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Session summary', style: textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${log.entries.length} exercises \u00b7 ${log.completedSetCount} of ${log.totalSetCount} sets done',
              key: const Key('summary-line'),
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                key: const Key('session-progress'),
                value: log.sessionProgress,
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.entry,
    required this.onCompleteSet,
    required this.onUndoSet,
    required this.onRemove,
  });

  final WorkoutEntry entry;
  final VoidCallback onCompleteSet;
  final VoidCallback onUndoSet;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.name,
                    style: textTheme.titleMedium?.copyWith(
                      decoration: entry.isComplete ? TextDecoration.lineThrough : null,
                      color: entry.isComplete ? textTheme.bodySmall?.color : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(entry.progressLabel, style: textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: entry.sessionProgressValue,
                      minHeight: 6,
                      backgroundColor: scheme.surfaceContainerHighest,
                    ),
                  ),
                ],
              ),
            ),
            if (!entry.isComplete)
              IconButton(
                key: Key('complete-set-${entry.id}'),
                tooltip: 'Log a completed set',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: onCompleteSet,
              )
            else
              IconButton(
                key: Key('undo-set-${entry.id}'),
                tooltip: 'Undo last set',
                icon: const Icon(Icons.undo),
                onPressed: onUndoSet,
              ),
            IconButton(
              tooltip: 'Remove exercise',
              icon: const Icon(Icons.delete_outline),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _AddEntryDialog extends StatefulWidget {
  const _AddEntryDialog();

  @override
  State<_AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<_AddEntryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _setsController = TextEditingController(text: '3');
  final TextEditingController _repsController = TextEditingController(text: '10');

  @override
  void dispose() {
    _nameController.dispose();
    _setsController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final ExerciseDraft draft = (
      name: _nameController.text.trim(),
      sets: int.parse(_setsController.text.trim()),
      reps: int.parse(_repsController.text.trim()),
    );
    Navigator.of(context).pop(draft);
  }

  String? _positiveIntValidator(String? value) {
    final int? parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed < 1) {
      return 'Enter a whole number of 1 or more';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log an exercise'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              key: const Key('exercise-name-field'),
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Exercise name',
                hintText: 'e.g. Bench press',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              autofocus: true,
              validator: (String? value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an exercise name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  child: TextFormField(
                    key: const Key('exercise-sets-field'),
                    controller: _setsController,
                    decoration: const InputDecoration(
                      labelText: 'Sets',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    validator: _positiveIntValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    key: const Key('exercise-reps-field'),
                    controller: _repsController,
                    decoration: const InputDecoration(
                      labelText: 'Reps',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    validator: _positiveIntValidator,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('save-exercise-button'),
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
