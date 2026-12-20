import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AddHabitSheet extends StatefulWidget {
  const AddHabitSheet({super.key, required this.onSubmit});

  final void Function(String name, String emoji) onSubmit;

  @override
  State<AddHabitSheet> createState() => _AddHabitSheetState();
}

class _AddHabitSheetState extends State<AddHabitSheet> {
  static const _options = [
    _EmojiOption('💧', 'Water'),
    _EmojiOption('🚶', 'Walking'),
    _EmojiOption('📖', 'Reading'),
    _EmojiOption('🧘', 'Meditation'),
    _EmojiOption('🏋️', 'Strength'),
    _EmojiOption('🥗', 'Healthy food'),
    _EmojiOption('😴', 'Sleep'),
    _EmojiOption('✍️', 'Writing'),
    _EmojiOption('🎯', 'Focus'),
    _EmojiOption('🌿', 'Nature'),
  ];

  final _controller = TextEditingController();
  String _emoji = _options.first.emoji;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _canSubmit => _controller.text.trim().isNotEmpty;

  void _submit() {
    if (!_canSubmit) {
      return;
    }
    HapticFeedback.mediumImpact();
    widget.onSubmit(_controller.text.trim(), _emoji);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New habit', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              'Choose something small enough to repeat every day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 36,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Stretch for five minutes',
              ),
            ),
            const SizedBox(height: 8),
            Text('Pick a symbol', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final option in _options)
                  Semantics(
                    label: option.label,
                    selected: _emoji == option.emoji,
                    button: true,
                    child: ChoiceChip(
                      label: Text(
                        option.emoji,
                        style: const TextStyle(fontSize: 22),
                      ),
                      selected: _emoji == option.emoji,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _emoji = option.emoji),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _canSubmit ? _submit : null,
                icon: const Icon(Icons.check),
                label: const Text('Add habit'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmojiOption {
  const _EmojiOption(this.emoji, this.label);

  final String emoji;
  final String label;
}
