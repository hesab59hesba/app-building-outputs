import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/recipe.dart';
import 'screens/recipe_detail_screen.dart';
import 'screens/recipe_list_screen.dart';
import 'state/recipe_store.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RecipeStore(),
      child: MaterialApp(
        title: 'Recipe Box',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: Colors.orange,
        ),
        themeMode: ThemeMode.system,
        home: const RecipeListScreen(),
      ),
    );
  }
}

void openRecipe(BuildContext context, Recipe recipe) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => RecipeDetailScreen(recipe: recipe)),
  );
}
