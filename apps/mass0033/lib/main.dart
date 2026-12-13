import 'package:flutter/material.dart';

import 'state/expense_store.dart';
import 'ui/home_screen.dart';

void main() {
  runApp(MassMass0033App(store: ExpenseStore()));
}

class MassMass0033App extends StatelessWidget {
  const MassMass0033App({super.key, required this.store});

  final ExpenseStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mass mass0033',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      themeMode: ThemeMode.system,
      home: HomeScreen(store: store),
    );
  }
}
