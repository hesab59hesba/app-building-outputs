import 'package:flutter/material.dart';

import 'state/habit_tracker.dart';
import 'widgets/home_page.dart';

void main() {
  runApp(const MassApp());
}

class MassApp extends StatefulWidget {
  const MassApp({super.key, this.tracker});

  final HabitTracker? tracker;

  @override
  State<MassApp> createState() => _MassAppState();
}

class _MassAppState extends State<MassApp> {
  late final HabitTracker _tracker = widget.tracker ?? HabitTracker();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0007',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomePage(tracker: _tracker),
    );
  }
}
