import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/habit_store.dart';
import '../widgets/add_habit_sheet.dart';
import 'habits_screen.dart';
import 'insights_screen.dart';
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

  void _openAddHabit() {
    FocusManager.instance.primaryFocus?.unfocus();
    AddHabitSheet.show(context, _store);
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
    return AnimatedBuilder(
      animation: _store,
      builder: (BuildContext context, Widget? child) {
        return Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: <Widget>[
              TodayScreen(store: _store, onAddHabit: _openAddHabit),
              InsightsScreen(store: _store, onAddHabit: _openAddHabit),
              HabitsScreen(store: _store, onAddHabit: _openAddHabit),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectDestination,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.check_circle_outline_rounded),
                selectedIcon: Icon(Icons.check_circle_rounded),
                label: 'Today',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Insights',
              ),
              NavigationDestination(
                icon: Icon(Icons.checklist_outlined),
                selectedIcon: Icon(Icons.checklist_rounded),
                label: 'Habits',
              ),
            ],
          ),
        );
      },
    );
  }
}
