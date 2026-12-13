import 'package:flutter/material.dart';

import 'list_screen.dart';
import 'recipe_box.dart';

void main() {
  runApp(RecipeBoxApp(box: RecipeBox()));
}

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key, required this.box});

  final RecipeBox box;

  @override
  Widget build(BuildContext context) {
    final seed = Colors.deepOrange;
    return MaterialApp(
      title: 'Recipe Box',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: seed),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: ListScreen(box: box),
    );
  }
}
