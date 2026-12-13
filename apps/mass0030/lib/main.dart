import 'package:flutter/material.dart';

import 'store.dart';
import 'ui/home_screen.dart';

void main() {
  runApp(const MassApp());
}

class MassApp extends StatefulWidget {
  const MassApp({super.key});

  @override
  State<MassApp> createState() => _MassAppState();
}

class _MassAppState extends State<MassApp> {
  final WorkoutStore _store = WorkoutStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0030',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepOrange,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: _store),
    );
  }
}
