import 'package:flutter/material.dart';

import 'state/recipe_box.dart';
import 'ui/recipe_list_screen.dart';

void main() {
  runApp(const StressStress004App());
}

class StressStress004App extends StatelessWidget {
  const StressStress004App({super.key});

  @override
  Widget build(BuildContext context) {
    final seedColor = Colors.teal;
    return MaterialApp(
      title: 'Stress stress004',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      ),
      home: RecipeListScreen(box: RecipeBox()),
    );
  }
}
