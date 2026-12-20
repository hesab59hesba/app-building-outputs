import 'package:flutter/material.dart';

import 'screens/habits_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/today_screen.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';
import 'widgets/habit_editor_sheet.dart';

void main() => runApp(const HabitTrackerApp());

class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key});

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 30-1',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.store});

  final HabitStore store;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _openHabitEditor() {
    showHabitEditorSheet(context, widget.store);
  }

  void _openToday() {
    setState(() => _index = 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: <Widget>[
          TodayScreen(
            key: const Key('today-screen'),
            store: widget.store,
            onAddHabit: _openHabitEditor,
          ),
          HabitsScreen(
            key: const Key('habits-screen'),
            store: widget.store,
            onAddHabit: _openHabitEditor,
          ),
          InsightsScreen(
            key: const Key('insights-screen'),
            store: widget.store,
            onOpenToday: _openToday,
            onAddHabit: _openHabitEditor,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) {
          if (index == _index) {
            return;
          }
          setState(() => _index = index);
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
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
