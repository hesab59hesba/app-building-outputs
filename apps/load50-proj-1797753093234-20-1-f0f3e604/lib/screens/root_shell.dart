import 'package:flutter/material.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'insights_screen.dart';
import 'today_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  void _openAddSheet() {
    showAddHabitSheet(context, widget.store);
  }

  void _goToToday() {
    setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          TodayScreen(store: widget.store, onAddHabit: _openAddSheet),
          HabitsScreen(store: widget.store, onAddHabit: _openAddSheet),
          InsightsScreen(
            store: widget.store,
            onGoToToday: _goToToday,
            onAddHabit: _openAddSheet,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.eco_outlined),
            selectedIcon: Icon(Icons.eco),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
        ],
      ),
    );
  }
}
