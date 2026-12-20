import 'package:flutter/material.dart';

import 'screens/root_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const HabitApp());
}

class HabitApp extends StatefulWidget {
  const HabitApp({super.key, this.store});

  final HabitStore? store;

  @override
  State<HabitApp> createState() => _HabitAppState();
}

class _HabitAppState extends State<HabitApp> {
  late final HabitStore _store = widget.store ?? HabitStore.seeded();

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
      title: 'Load 20-1',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: RootShell(store: _store),
    );
  }
}
