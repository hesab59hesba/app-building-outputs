import 'package:flutter/material.dart';

import 'screens/home_shell.dart';
import 'theme.dart';

class LoadTest8App extends StatelessWidget {
  const LoadTest8App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load Test 8',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const HomeShell(),
    );
  }
}
