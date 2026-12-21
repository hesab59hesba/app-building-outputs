import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const StressTenApp());
}

class StressTenApp extends StatefulWidget {
  const StressTenApp({super.key});

  @override
  State<StressTenApp> createState() => _StressTenAppState();
}

class _StressTenAppState extends State<StressTenApp> {
  late final HabitStore _store = HabitStore();

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 10',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
