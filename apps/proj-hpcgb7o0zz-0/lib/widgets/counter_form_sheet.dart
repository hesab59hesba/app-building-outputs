import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/counter_entry.dart';

/// Values collected by the add/edit form.
class CounterFormResult {
  const CounterFormResult({
    required this.event,
    required this.person,
    required this.startDate,
  });

  final String event;
  final String person;
  final DateTime startDate;
}

Future<CounterFormResult?> showCounterFormSheet(
  BuildContext context, {
  CounterEntry? initial,
  required DateTime today,
}) {
  return showModalBottomSheet<CounterFormResult>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => _CounterFormSheet(initial: initial, today: today),
  );
}

class _CounterFormSheet extends StatefulWidget {
  const _CounterFormSheet({required this.initial, required this.today});

  final CounterEntry? initial;
  final DateTime today;

  @override
  State<_CounterFormSheet> createState() => _CounterFormSheetState();
}

class _CounterFormSheetState extends State<_CounterFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _eventController;
  late final TextEditingController _personController;
  late DateTime _startDate;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _eventController = TextEditingController(text: initial?.event ?? '');
    _personController = TextEditingController(text: initial?.person ?? '');
    _startDate = initial?.startDate ?? widget.today;
  }

  @override
  void dispose() {
    _eventController.dispose();
    _personController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = widget.today;
    final firstDate = DateTime(1950);
    final lastDate = DateTime(today.year + 25, today.month, today.day);
    var initialDate = _startDate;
    if (initialDate.isBefore(firstDate)) initialDate = firstDate;
    if (initialDate.isAfter(lastDate)) initialDate = lastDate;

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      helpText: 'Pick a start date',
    );
    if (picked == null || !mounted) return;
    HapticFeedback.selectionClick();
    setState(() => _startDate = dateOnly(picked));
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    HapticFeedback.lightImpact();
    Navigator.of(context).pop(
      CounterFormResult(
        event: _eventController.text.trim(),
        person: _personController.text.trim(),
        startDate: _startDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isToday = _startDate == widget.today;
    final dateLabel = isToday
        ? 'Today, ${formatDate(_startDate)}'
        : formatDate(_startDate);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                _isEditing ? 'Edit counter' : 'New counter',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Count days since a moment that matters, for any person and any event.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                key: const Key('event-field'),
                controller: _eventController,
                autofocus: !_isEditing,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 60,
                decoration: const InputDecoration(
                  labelText: 'Event',
                  hintText: 'e.g. New job, Wedding day',
                  prefixIcon: Icon(Icons.celebration_outlined),
                  counterText: '',
                ),
                validator: (value) => (value == null || value.trim().isEmpty)
                    ? 'Tell us what the event is'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('person-field'),
                controller: _personController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                maxLength: 40,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Person (optional)',
                  hintText: 'e.g. Sara',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                  counterText: '',
                ),
              ),
              const SizedBox(height: 24),
              Text('Start date', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('date-button'),
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(dateLabel),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isToday
                          ? 'Counting starts today.'
                          : 'Pick a past date to count up, or a future date to count down.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (!isToday)
                    TextButton(
                      onPressed: () => setState(() => _startDate = widget.today),
                      child: const Text('Use today'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('cancel-button'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      key: const Key('submit-button'),
                      onPressed: _submit,
                      child: Text(_isEditing ? 'Save changes' : 'Add counter'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
