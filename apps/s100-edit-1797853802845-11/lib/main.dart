import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() => runApp(const Stress11App());

class Stress11App extends StatefulWidget {
  const Stress11App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress11App> createState() => _Stress11AppState();
}

class _Stress11AppState extends State<Stress11App> {
  late final HabitStore _store = widget.store ?? HabitStore.sample();
  late final bool _ownsStore = widget.store == null;

  @override
  void dispose() {
    if (_ownsStore) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress 11',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
