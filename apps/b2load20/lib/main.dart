import 'package:flutter/material.dart';

import 'models/packing.dart';
import 'packing_scope.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PackingApp());
}

class PackingApp extends StatefulWidget {
  const PackingApp({super.key});

  @override
  State<PackingApp> createState() => _PackingAppState();
}

class _PackingAppState extends State<PackingApp> {
  final PackingData _data = PackingData();

  @override
  void dispose() {
    _data.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PackingScope(
      notifier: _data,
      child: MaterialApp(
        title: 'Travel Packing Checklist',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.teal,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: ThemeMode.system,
        home: const HomeScreen(),
      ),
    );
  }
}
