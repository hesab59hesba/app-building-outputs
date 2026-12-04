import 'package:flutter/material.dart';

import 'screens/home_shell.dart';

void main() {
  runApp(const AlMotammarinApp());
}

class AlMotammarinApp extends StatelessWidget {
  const AlMotammarinApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF00695C);
    return MaterialApp(
      title: 'المتمرن المنزلي',
      debugShowCheckedModeBanner: false,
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
      themeMode: ThemeMode.system,
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const HomeShell(),
    );
  }
}
