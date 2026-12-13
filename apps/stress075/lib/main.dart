import 'package:flutter/material.dart';

import 'state/workout_log.dart';
import 'ui/home_page.dart';

void main() {
  runApp(StressStress075App());
}

class StressStress075App extends StatelessWidget {
  StressStress075App({super.key, WorkoutLog? log}) : log = log ?? WorkoutLog();

  final WorkoutLog log;

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF6750A4);
    return MaterialApp(
      title: 'Stress stress075',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomePage(log: log),
    );
  }
}
