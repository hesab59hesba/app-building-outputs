import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../theme/app_theme.dart';

Future<void> showAddHabitSheet(BuildContext context, HabitStore store) async {
  final addedName = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    enableDrag: false,
    showDragHandle: true,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    builder: (sheetContext) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.55,
        maxChildSize: 0.95,
        snap: true,
        snapSizes: const <double>[0.78, 0.95],
        builder: (context, scrollController) {
          return _AddHabitForm(
            store: store,
            scrollController: scrollController,
          );
        },
      );
    },
  );

  if (addedName != null && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$addedName added to today.')),
    );
  }
}

class _HabitSymbol {
  const _HabitSymbol(this.symbol, this.label);

  final String symbol;
  final String label;
}

const List<_HabitSymbol> _symbols = <_HabitSymbol>[
  _HabitSymbol('💧', 'Water'),
  _HabitSymbol('🚶', 'Walk'),
  _HabitSymbol('📖', 'Read'),
  _HabitSymbol('🧹', 'Tidy'),
  _HabitSymbol('🧘', 'Breathe'),
  _HabitSymbol('🥗', 'Eat well'),
  _HabitSymbol('😴', 'Sleep'),
  _HabitSymbol('🎯', 'Focus'),
];

class _AddHabitForm extends StatefulWidget {
  const _AddHabitForm({
    required this.store,
    required this.scrollController,
  });

  final HabitStore store;
  final ScrollController scrollController;

  @override
  State<_AddHabitForm> createState() => _AddHabitFormState();
}

class _AddHabitFormState extends State<_AddHabitForm> {
  final TextEditingController _nameController = TextEditingController();
  _HabitSymbol _selectedSymbol = _symbols.first;
  int _selectedColor = 0;
  bool _canSave = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_handleNameChanged);
  }

  @override
  void dispose() {
    _nameController
      ..removeListener(_handleNameChanged)
      ..dispose();
    super.dispose();
  }

  void _handleNameChanged() {
    final canSave = _nameController.text.trim().isNotEmpty;
    if (canSave != _canSave) {
      setState(() => _canSave = canSave);
    }
  }

  void _chooseSymbol(_HabitSymbol symbol) {
    HapticFeedback.selectionClick();
    setState(() => _selectedSymbol = symbol);
  }

  void _chooseColor(int index) {
    HapticFeedback.selectionClick();
    setState(() => _selectedColor = index);
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    HapticFeedback.lightImpact();
    widget.store.addHabit(
      name: name,
      emoji: _selectedSymbol.symbol,
      colorIndex: _selectedColor,
    );
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return ListView(
      controller: widget.scrollController,
      padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + bottomInset),
      children: <Widget>[
        Text(
          'New habit',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose one small action to repeat each day.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _nameController,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: const InputDecoration(
            labelText: 'Habit name',
            hintText: 'e.g. Drink a glass of water',
            prefixIcon: Icon(Icons.edit_outlined),
            counterText: '',
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Pick a symbol',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: <Widget>[
            for (final symbol in _symbols)
              Semantics(
                label: symbol.label,
                button: true,
                selected: _selectedSymbol == symbol,
                onTap: () => _chooseSymbol(symbol),
                child: ExcludeSemantics(
                  child: ChoiceChip(
                    selected: _selectedSymbol == symbol,
                    onSelected: (_) => _chooseSymbol(symbol),
                    showCheckmark: true,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    label: Text(
                      symbol.symbol,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 20, height: 1),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Pick an accent',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: <Widget>[
            for (var index = 0; index < 5; index++)
              _AccentSwatch(
                index: index,
                selected: _selectedColor == index,
                onTap: () => _chooseColor(index),
              ),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _canSave ? _save : null,
            icon: const Icon(Icons.add_task_rounded),
            label: const Text('Add to today'),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ),
      ],
    );
  }
}

class _AccentSwatch extends StatelessWidget {
  const _AccentSwatch({
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final accent = AppPalette.habitAccent(context, index);
    final checkColor = AppPalette.onAccent(accent);

    return Semantics(
      label: 'Accent ${index + 1}',
      button: true,
      selected: selected,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.onSurface : scheme.outlineVariant,
                  width: selected ? 3 : 1,
                ),
              ),
              alignment: Alignment.center,
              child: selected
                  ? Icon(Icons.check_rounded, size: 24, color: checkColor)
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}
