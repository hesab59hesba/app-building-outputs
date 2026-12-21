import 'package:flutter/material.dart';

import 'habit_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const Stress81App());
}

class Stress81App extends StatefulWidget {
  const Stress81App({super.key, this.store});

  final HabitStore? store;

  @override
  State<Stress81App> createState() => _Stress81AppState();
}

class _Stress81AppState extends State<Stress81App> {
  late final HabitStore _store;
  late final bool _ownsStore;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? HabitStore.seeded();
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
      title: 'Stress 81',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      home: HomeShell(store: _store),
    );
  }
}
