import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/workout_log.dart';

void main() {
  runApp(const WorkoutLogApp());
}

class WorkoutLogApp extends StatefulWidget {
  const WorkoutLogApp({super.key});

  @override
  State<WorkoutLogApp> createState() => _WorkoutLogAppState();
}

class _WorkoutLogAppState extends State<WorkoutLogApp> {
  final WorkoutLog _log = WorkoutLog();

  static const Color _seed = Color(0xFF3F51B5);

  @override
  void dispose() {
    _log.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Log',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
      ),
      home: HomeScreen(log: _log),
    );
  }
}
