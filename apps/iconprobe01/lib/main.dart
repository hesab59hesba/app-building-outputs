import 'package:flutter/material.dart';

import 'screens/notes_home_screen.dart';
import 'state/notes_store.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const IconProbeApp());
}

class IconProbeApp extends StatefulWidget {
  const IconProbeApp({super.key});

  @override
  State<IconProbeApp> createState() => _IconProbeAppState();
}

class _IconProbeAppState extends State<IconProbeApp> {
  late final NotesStore _store;

  @override
  void initState() {
    super.initState();
    _store = NotesStore();
    _store.load();
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NotesScope(
      store: _store,
      child: MaterialApp(
        title: 'Icon Probe',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        home: const NotesHomeScreen(),
      ),
    );
  }
}
