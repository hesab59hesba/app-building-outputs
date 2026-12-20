import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../theme/app_theme.dart';

class HabitDraft {
  const HabitDraft({
    required this.title,
    required this.emoji,
    required this.colorValue,
  });

  final String title;
  final String emoji;
  final int colorValue;
}

Future<HabitDraft?> showHabitEditorSheet(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<HabitDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => HabitEditorSheet(habit: habit),
  );
}

class HabitEditorSheet extends StatefulWidget {
  const HabitEditorSheet({super.key, this.habit});

  final Habit? habit;

  @override
  State<HabitEditorSheet> createState() => _HabitEditorSheetState();
}

class _HabitEditorSheetState extends State<HabitEditorSheet> {
  static const List<String> _emojis = [
    '💧',
    '🧘',
    '📚',
    '🚶',
    '🥗',
    '😴',
    '✍️',
    '🎯',
    '🌿',
    '☀️',
    '🎸',
    '🧹',
  ];

  late final TextEditingController _controller;
  late String _emoji;
  late int _colorValue;
  String? _error;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    _controller = TextEditingController(text: habit?.title ?? '');
    _emoji = habit?.emoji ?? _emojis.first;
    _colorValue =
        habit?.colorValue ?? HabitPalette.accents.first.color.toARGB32();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectEmoji(String emoji) {
    if (_emoji == emoji) {
      return;
    }
    setState(() => _emoji = emoji);
    HapticFeedback.selectionClick();
  }

  void _selectColor(int colorValue) {
    if (_colorValue == colorValue) {
      return;
    }
    setState(() => _colorValue = colorValue);
    HapticFeedback.selectionClick();
  }

  void _submit() {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Add a short name first.');
      HapticFeedback.mediumImpact();
      return;
    }
    FocusScope.of(context).unfocus();
    Navigator.of(context)
        .pop(HabitDraft(title: title, emoji: _emoji, colorValue: _colorValue));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final mediaQuery = MediaQuery.of(context);
    final bottomInset =
        mediaQuery.viewInsets.bottom > mediaQuery.viewPadding.bottom
            ? mediaQuery.viewInsets.bottom
            : mediaQuery.viewPadding.bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _isEditing ? 'Edit habit' : 'New habit',
              style: textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              _isEditing
                  ? 'Adjust the name, icon, or color.'
                  : 'Choose one small action you can repeat every day.',
              style: textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 32,
              onSubmitted: (_) => _submit(),
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
              decoration: InputDecoration(
                labelText: 'Habit name',
                hintText: 'e.g. Drink a glass of water',
                errorText: _error,
                counterText: '',
                prefixIcon: const Icon(Icons.edit_outlined),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Choose an icon',
              style: textTheme.titleSmall?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 8,
              children: [
                for (final emoji in _emojis)
                  Semantics(
                    button: true,
                    selected: emoji == _emoji,
                    label: 'Icon $emoji',
                    onTap: () => _selectEmoji(emoji),
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: () => _selectEmoji(emoji),
                        customBorder: const CircleBorder(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: emoji == _emoji
                                ? scheme.primaryContainer
                                : scheme.surfaceContainerHighest.withValues(
                                    alpha: 0.55,
                                  ),
                            border: Border.all(
                              color: emoji == _emoji
                                  ? scheme.primary
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              Center(
                                child: Text(
                                  emoji,
                                  style: const TextStyle(fontSize: 21),
                                ),
                              ),
                              if (emoji == _emoji)
                                Positioned(
                                  right: 1,
                                  bottom: 1,
                                  child: Container(
                                    width: 16,
                                    height: 16,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: scheme.primary,
                                      border: Border.all(
                                        color: scheme.surfaceContainerLow,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 10,
                                      color: scheme.onPrimary,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Choose a color',
              style: textTheme.titleSmall?.copyWith(color: scheme.onSurface),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 8,
              children: [
                for (final accent in HabitPalette.accents)
                  Semantics(
                    button: true,
                    selected: accent.color.toARGB32() == _colorValue,
                    label: '${accent.name} color',
                    onTap: () => _selectColor(accent.color.toARGB32()),
                    child: ExcludeSemantics(
                      child: InkWell(
                        onTap: () => _selectColor(accent.color.toARGB32()),
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 48,
                          height: 48,
                          child: Center(
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 42,
                              height: 42,
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: accent.color.toARGB32() == _colorValue
                                      ? scheme.onSurface
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent.color,
                                ),
                                child: accent.color.toARGB32() == _colorValue
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _submit,
              icon: Icon(_isEditing ? Icons.check_rounded : Icons.add_rounded),
              label: Text(_isEditing ? 'Save changes' : 'Add habit'),
            ),
            const SizedBox(height: 4),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }
}
