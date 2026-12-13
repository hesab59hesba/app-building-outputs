import 'package:flutter/material.dart';

import 'tracker.dart';
import 'ui/home_screen.dart';

void main() {
  runApp(MassApp(tracker: ExpenseTracker()));
}

class MassApp extends StatelessWidget {
  const MassApp({super.key, required this.tracker});

  final ExpenseTracker tracker;

  @override
  Widget build(BuildContext context) {
    return TrackerScope(
      tracker: tracker,
      child: MaterialApp(
        title: 'Mass',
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
        home: const HomeScreen(),
      ),
    );
  }
}
