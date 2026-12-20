import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_tracker.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  late final HabitTracker _tracker;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tracker = HabitTracker();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tracker.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _tracker.refreshDay();
    }
  }

  void _selectTab(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _openEditor({Habit? habit}) async {
    HapticFeedback.selectionClick();
    final saved = await showHabitEditorSheet(
      context: context,
      tracker: _tracker,
      habit: habit,
    );
    if (!mounted || saved != true) {
      return;
    }
    HapticFeedback.mediumImpact();
    final message = habit == null ? 'Habit added' : 'Habit updated';
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _deleteHabit(Habit habit) async {
    HapticFeedback.selectionClick();
    final scheme = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          title: Text('Delete "${habit.title}"?'),
          content: const Text('Its check-off history will be removed too.'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Keep it'),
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
    if (!mounted || confirmed != true) {
      return;
    }
    final deleted = _tracker.deleteHabit(habit.id);
    if (!deleted || !mounted) {
      return;
    }
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('"${habit.title}" deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!mounted) {
                return;
              }
              if (_tracker.undoDelete()) {
                HapticFeedback.lightImpact();
                if (!mounted) {
                  return;
                }
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Habit restored'),
                      duration: Duration(seconds: 2),
                    ),
                  );
              }
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _tracker,
      builder: (context, child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayScreen(
                tracker: _tracker,
                onAddHabit: () => _openEditor(),
              ),
              HabitsScreen(
                tracker: _tracker,
                onAddHabit: () => _openEditor(),
                onEditHabit: (habit) => _openEditor(habit: habit),
                onDeleteHabit: _deleteHabit,
              ),
              ProgressScreen(
                tracker: _tracker,
                onAddHabit: () => _openEditor(),
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: const <Widget>[
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today_rounded),
                label: 'Today',
                tooltip: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Habits',
                tooltip: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Progress',
                tooltip: 'Progress',
              ),
            ],
          ),
        );
      },
    );
  }
}
