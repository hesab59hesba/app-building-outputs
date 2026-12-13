import 'package:flutter/material.dart';

import 'calendar.dart';
import 'models.dart';
import 'mood_store.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final MoodStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDay = dateOnly(DateTime.now());
  late DateTime _visibleMonth = DateTime(_selectedDay.year, _selectedDay.month);

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  Future<void> _openEditor() {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => MoodEditorSheet(
        store: widget.store,
        day: _selectedDay,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mood Journal')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openEditor,
        icon: const Icon(Icons.edit_calendar_outlined),
        label: const Text('Log mood'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CalendarGrid(
                    month: _visibleMonth,
                    selectedDay: _selectedDay,
                    entryFor: widget.store.entryFor,
                    onDaySelected: (day) =>
                        setState(() => _selectedDay = dateOnly(day)),
                    onPreviousMonth: () => _shiftMonth(-1),
                    onNextMonth: () => _shiftMonth(1),
                  ),
                  const SizedBox(height: 12),
                  _EntryCard(
                    day: _selectedDay,
                    entry: widget.store.entryFor(_selectedDay),
                    onEdit: _openEditor,
                  ),
                  const SizedBox(height: 12),
                  _MonthSummary(
                    counts: widget.store
                        .countsInMonth(_visibleMonth.year, _visibleMonth.month),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({required this.day, required this.entry, required this.onEdit});

  final DateTime day;
  final MoodEntry? entry;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final MoodEntry? current = entry;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: current == null
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No mood logged yet',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tap a day on the calendar, then use the button below to '
                    'log how you felt on ${formatDate(day)}.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              )
            : Row(
                children: [
                  Text(current.mood.emoji,
                      style: const TextStyle(fontSize: 40)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          current.mood.label,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        if (current.note.isNotEmpty)
                          Text(
                            current.note,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Edit entry',
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                ],
              ),
      ),
    );
  }
}

class _MonthSummary extends StatelessWidget {
  const _MonthSummary({required this.counts});

  final Map<Mood, int> counts;

  @override
  Widget build(BuildContext context) {
    final total = counts.values.fold<int>(0, (sum, n) => sum + n);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Month overview — $total ${total == 1 ? 'entry' : 'entries'}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (total == 0)
              Text(
                'No moods logged yet this month.',
                style: Theme.of(context).textTheme.bodyMedium,
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final mood in Mood.values)
                    if (counts[mood]! > 0)
                      Chip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: mood.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text('${mood.label} × ${counts[mood]}'),
                          ],
                        ),
                      ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class MoodEditorSheet extends StatefulWidget {
  const MoodEditorSheet({super.key, required this.store, required this.day});

  final MoodStore store;
  final DateTime day;

  @override
  State<MoodEditorSheet> createState() => _MoodEditorSheetState();
}

class _MoodEditorSheetState extends State<MoodEditorSheet> {
  late Mood? _mood = widget.store.entryFor(widget.day)?.mood;
  late final TextEditingController _noteController =
      TextEditingController(text: widget.store.entryFor(widget.day)?.note ?? '');

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasEntry = widget.store.entryFor(widget.day) != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: 16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'How did you feel on ${formatDate(widget.day)}?',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final mood in Mood.values)
                ChoiceChip(
                  label: Text('${mood.emoji} ${mood.label}'),
                  selected: _mood == mood,
                  onSelected: (selected) =>
                      setState(() => _mood = selected ? mood : null),
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 2,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              hintText: 'What shaped your mood today?',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (hasEntry)
                TextButton.icon(
                  onPressed: () {
                    widget.store.deleteEntry(widget.day);
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              const Spacer(),
              FilledButton.icon(
                onPressed: _mood == null
                    ? null
                    : () {
                        widget.store.setEntry(
                            widget.day, _mood!, _noteController.text);
                        Navigator.of(context).pop();
                      },
                icon: const Icon(Icons.check),
                label: const Text('Save'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
