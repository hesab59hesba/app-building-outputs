import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late final HabitStore _store;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store = HabitStore();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    setState(() => _selectedIndex = index);
    HapticFeedback.selectionClick();
  }

  void _showMessage(String message, {SnackBarAction? action}) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          action: action,
          duration: action == null
              ? const Duration(seconds: 3)
              : const Duration(seconds: 5),
        ),
      );
  }

  Future<void> _openAddHabit() async {
    final draft = await showHabitEditorSheet(context);
    if (draft == null || !mounted) {
      return;
    }
    final habit = _store.addHabit(
      title: draft.title,
      emoji: draft.emoji,
      colorValue: draft.colorValue,
    );
    HapticFeedback.mediumImpact();
    _showMessage('"${habit.title}" added to your checklist');
  }

  Future<void> _openEditHabit(Habit habit) async {
    final draft = await showHabitEditorSheet(context, habit: habit);
    if (draft == null || !mounted) {
      return;
    }
    _store.updateHabit(
      habit.id,
      title: draft.title,
      emoji: draft.emoji,
      colorValue: draft.colorValue,
    );
    HapticFeedback.selectionClick();
    _showMessage('"${draft.title}" updated');
  }

  Future<void> _deleteHabit(Habit habit) async {
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete ${habit.title}?'),
          content: const Text(
            'Its check-in history will be removed from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep habit'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) {
      return;
    }
    final index = _store.deleteHabit(habit.id);
    if (index < 0) {
      return;
    }
    HapticFeedback.mediumImpact();
    _showMessage(
      '"${habit.title}" deleted',
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () {
          _store.restoreHabit(habit, index);
          HapticFeedback.selectionClick();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          TodayScreen(store: _store, onAddHabit: _openAddHabit),
          ProgressScreen(
            store: _store,
            onGoToToday: () => _selectTab(0),
            onAddHabit: _openAddHabit,
          ),
          HabitsScreen(
            store: _store,
            onAddHabit: _openAddHabit,
            onEditHabit: _openEditHabit,
            onDeleteHabit: _deleteHabit,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
          NavigationDestination(
            icon: Icon(Icons.fact_check_outlined),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Habits',
          ),
        ],
      ),
    );
  }
}
