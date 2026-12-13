import 'package:flutter/material.dart';

import 'screens/home_screen.dart';
import 'state/recipe_box.dart';

void main() {
  runApp(const StressStress074App());
}

class StressStress074App extends StatefulWidget {
  const StressStress074App({super.key});

  @override
  State<StressStress074App> createState() => _StressStress074AppState();
}

class _StressStress074AppState extends State<StressStress074App> {
  final RecipeBox _box = RecipeBox();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stress stress074',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB3401B)),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB3401B),
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(box: _box),
    );
  }
}
