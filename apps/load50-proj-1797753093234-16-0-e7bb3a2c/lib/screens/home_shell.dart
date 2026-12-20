import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'manage_habits_screen.dart';
import 'progress_screen.dart';
import 'today_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _titles = ['Today', 'Progress', 'Habits'];

  int _index = 0;

  Future<void> _openAddHabit() async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => AddHabitSheet(
        onSubmit: (name, emoji) {
          widget.store.addHabit(name, emoji);
          Navigator.of(sheetContext).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index]),
            actions: [
              if (_index == 0)
                IconButton(
                  tooltip: 'Add habit',
                  onPressed: _openAddHabit,
                  icon: const Icon(Icons.add),
                ),
            ],
          ),
          body: IndexedStack(
            index: _index,
            children: [
              TodayScreen(
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
              ProgressScreen(
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
              ManageHabitsScreen(
                store: widget.store,
                onAddHabit: _openAddHabit,
              ),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (value) {
              HapticFeedback.selectionClick();
              setState(() => _index = value);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.today_outlined),
                selectedIcon: Icon(Icons.today),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights),
                label: 'Progress',
              ),
              NavigationDestination(
                icon: Icon(Icons.list_alt_outlined),
                selectedIcon: Icon(Icons.list_alt),
                label: 'Habits',
              ),
            ],
          ),
        );
      },
    );
  }
}
