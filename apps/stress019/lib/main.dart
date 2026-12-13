import 'package:flutter/material.dart';

import 'screens/recipe_list_screen.dart';
import 'state/recipe_store.dart';

void main() {
  runApp(const RecipeBoxApp());
}

class StoreScope extends InheritedNotifier<RecipeStore> {
  const StoreScope({super.key, required RecipeStore store, required super.child})
      : super(notifier: store);

  static RecipeStore of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope != null, 'StoreScope not found above this context');
    return scope!.notifier!;
  }
}

class RecipeBoxApp extends StatelessWidget {
  const RecipeBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return StoreScope(
      store: RecipeStore(),
      child: MaterialApp(
        title: 'Stress stress019',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.orange),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.orange,
          brightness: Brightness.dark,
        ),
        themeMode: ThemeMode.system,
        home: const RecipeListScreen(),
      ),
    );
  }
}
