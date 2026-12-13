import 'package:flutter/material.dart';

import 'store/recipe_store.dart';
import 'ui/recipe_list_screen.dart';

void main() => runApp(const RecipeBoxApp());

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Recipe Box',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.deepOrange),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepOrange,
      ),
      themeMode: ThemeMode.system,
      home: RecipeListScreen(store: RecipeStore()),
    );
  }
}
