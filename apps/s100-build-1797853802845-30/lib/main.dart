import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/habit_store.dart';
import 'theme.dart';

void main() {
  runApp(const Stress30App());
}

class Stress30App extends StatefulWidget {
  const Stress30App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress30App> createState() => _Stress30AppState();
}

class _Stress30AppState extends State<Stress30App> {
  late final HabitStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? HabitStore();
  }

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
      title: 'Stress 30',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
