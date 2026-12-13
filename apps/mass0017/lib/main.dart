import 'package:flutter/material.dart';

import 'state/habit_store.dart';
import 'ui/home_page.dart';

void main() {
  runApp(MassMass0017App(store: HabitStore()));
}

class MassMass0017App extends StatelessWidget {
  const MassMass0017App({super.key, required this.store});

  final HabitStore store;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    return MaterialApp(
      title: 'Mass mass0017',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomePage(store: store),
    );
  }
}
