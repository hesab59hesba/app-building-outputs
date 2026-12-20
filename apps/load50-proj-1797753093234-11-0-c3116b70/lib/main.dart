import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'habit_store.dart';
import 'screens/habits_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/today_screen.dart';
import 'theme.dart';
import 'widgets/add_habit_sheet.dart';

void main() => runApp(const HabitApp());

class HabitApp extends StatefulWidget {
  const HabitApp({super.key});

  @override
  State<HabitApp> createState() => _HabitAppState();
}

class _HabitAppState extends State<HabitApp> {
  final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load 11-0',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: _HomeShell(store: _store),
    );
  }
}

class _HomeShell extends StatefulWidget {
  const _HomeShell({required this.store});

  final HabitStore store;

  @override
  State<_HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<_HomeShell> {
  int _index = 0;

  static const List<String> _titles = ['Today', 'Your habits', 'Progress'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(_titles[_index]),
            actions: [
              IconButton(
                tooltip: 'Add habit',
                onPressed: () => showAddHabitSheet(context, widget.store),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          body: IndexedStack(
            index: _index,
            children: [
              TodayScreen(store: widget.store),
              HabitsScreen(store: widget.store),
              ProgressScreen(store: widget.store),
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
                icon: Icon(Icons.check_circle_outline),
                selectedIcon: Icon(Icons.check_circle),
                label: 'Habits',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Progress',
              ),
            ],
          ),
        );
      },
    );
  }
}
