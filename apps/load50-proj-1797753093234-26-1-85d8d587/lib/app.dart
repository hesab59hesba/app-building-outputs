import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'state/app_settings.dart';
import 'state/habit_store.dart';
import 'theme.dart';

class HabitApp extends StatefulWidget {
  const HabitApp({super.key, this.store, this.settings});

  final HabitStore? store;
  final AppSettings? settings;

  @override
  State<HabitApp> createState() => _HabitAppState();
}

class _HabitAppState extends State<HabitApp> {
  late final bool _ownsStore = widget.store == null;
  late final bool _ownsSettings = widget.settings == null;
  late final HabitStore _store = widget.store ?? HabitStore.seeded();
  late final AppSettings _settings = widget.settings ?? AppSettings();

  @override
  void dispose() {
    if (_ownsStore) _store.dispose();
    if (_ownsSettings) _settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Load 26-1',
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: _settings.themeMode,
          home: HomeShell(store: _store, settings: _settings),
        );
      },
    );
  }
}
