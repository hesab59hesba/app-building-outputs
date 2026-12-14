import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'workout_log.dart';

void main() {
  runApp(WorkoutLogApp(log: WorkoutLog.seeded()));
}

class WorkoutLogApp extends StatelessWidget {
  const WorkoutLogApp({super.key, required this.log});

  final WorkoutLog log;

  static const _seed = Color(0xFF4F6DF5);

  @override
  Widget build(BuildContext context) {
    final lightScheme = ColorScheme.fromSeed(seedColor: _seed);
    final darkScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    );
    return MaterialApp(
      title: 'Bound b200_005',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorScheme: lightScheme),
      darkTheme: ThemeData(useMaterial3: true, colorScheme: darkScheme),
      themeMode: ThemeMode.system,
      home: HomeScreen(log: log),
    );
  }
}
