import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'store.dart';

void main() {
  runApp(PetCareApp(store: ReminderStore()));
}

class PetCareApp extends StatelessWidget {
  const PetCareApp({super.key, required this.store});

  final ReminderStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load19',
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
