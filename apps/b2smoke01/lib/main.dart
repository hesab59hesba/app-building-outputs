import 'package:flutter/material.dart';

import 'notes_state.dart';
import 'screens/notes_list_screen.dart';

void main() {
  runApp(const LoadTestB2smoke01App());
}

class LoadTestB2smoke01App extends StatelessWidget {
  const LoadTestB2smoke01App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2smoke01',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: NotesListScreen(state: NotesState()),
    );
  }
}
