import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_box.dart';
import 'state/recipe_box_scope.dart';

void main() => runApp(const RecipeBoxApp());

class RecipeBoxApp extends StatefulWidget {
  const RecipeBoxApp({super.key});

  @override
  State<RecipeBoxApp> createState() => _RecipeBoxAppState();
}

class _RecipeBoxAppState extends State<RecipeBoxApp> {
  final RecipeBox _box = RecipeBox();

  @override
  void dispose() {
    _box.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFFB45534);
    final lightScheme = ColorScheme.fromSeed(seedColor: seed);
    final darkScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    );

    return RecipeBoxScope(
      notifier: _box,
      child: MaterialApp(
        title: 'Bound b200_069',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.system,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: lightScheme,
          scaffoldBackgroundColor: lightScheme.surface,
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: darkScheme,
          scaffoldBackgroundColor: darkScheme.surface,
        ),
        home: const RecipeListScreen(),
      ),
    );
  }
}
