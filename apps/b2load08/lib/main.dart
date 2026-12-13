import 'package:flutter/material.dart';

import 'home_screen.dart';
import 'mood_store.dart';

void main() {
  runApp(MoodJournalApp(store: MoodStore()));
}

class MoodJournalApp extends StatelessWidget {
  const MoodJournalApp({super.key, required this.store});

  final MoodStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mood Journal',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: brightness,
      ),
    );
  }
}
