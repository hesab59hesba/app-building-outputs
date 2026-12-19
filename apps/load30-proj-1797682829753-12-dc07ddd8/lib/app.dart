import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

/// Root widget for Load Test 12, a calm daily habit tracker.
class HabitTrackerApp extends StatefulWidget {
  const HabitTrackerApp({super.key, this.store});

  /// Optional injected store, mainly useful for tests.
  final HabitStore? store;

  @override
  State<HabitTrackerApp> createState() => _HabitTrackerAppState();
}

class _HabitTrackerAppState extends State<HabitTrackerApp> {
  late final HabitStore _store = widget.store ?? HabitStore();

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load Test 12',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
