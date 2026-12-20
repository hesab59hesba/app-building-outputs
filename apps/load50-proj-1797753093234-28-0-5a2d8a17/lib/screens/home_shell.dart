import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../theme/habit_palette.dart';
import '../widgets/habit_editor_sheet.dart';
import 'habits_screen.dart';
import 'insights_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  final HabitStore store;

  const HomeShell({super.key, required this.store});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  Future<void> _openEditor({Habit? existing}) async {
    HapticFeedback.selectionClick();
    final result = await showModalBottomSheet<HabitEditorResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (sheetContext) {
        return HabitEditorSheet(
          existing: existing,
          suggestedColorIndex: existing == null
              ? widget.store.habits.length % HabitPalette.count
              : existing.colorIndex,
        );
      },
    );

    if (!mounted || result == null) {
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final draft = result.draft;

    if (result.deleted && existing != null) {
      final removed = widget.store.deleteHabit(existing.id);
      if (removed == null) {
        return;
      }
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text('"${removed.title}" deleted'),
          duration: const Duration(seconds: 5),
          persist: false,
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.store.restoreHabit(removed),
          ),
        ),
      );
      return;
    }

    if (draft == null) {
      return;
    }

    messenger.hideCurrentSnackBar();
    if (existing == null) {
      widget.store.addHabit(draft);
    } else {
      widget.store.updateHabit(existing.id, draft);
    }
  }

  void _selectDestination(int index) {
    if (index == _selectedIndex) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          TodayScreen(
            store: widget.store,
            onAddHabit: () => _openEditor(),
          ),
          HabitsScreen(
            store: widget.store,
            onAddHabit: () => _openEditor(),
            onEditHabit: (habit) => _openEditor(existing: habit),
          ),
          InsightsScreen(
            store: widget.store,
            onAddHabit: () => _openEditor(),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _selectDestination,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_rounded),
            selectedIcon: Icon(Icons.fact_check_rounded),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights_rounded),
            label: 'Progress',
          ),
        ],
      ),
    );
  }
}
