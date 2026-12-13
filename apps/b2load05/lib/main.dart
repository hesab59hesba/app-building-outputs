import 'package:flutter/material.dart';

import 'pages/home_page.dart';

void main() {
  runApp(const LoadTestB2load05App());
}

class LoadTestB2load05App extends StatelessWidget {
  const LoadTestB2load05App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Load test b2load05',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.teal,
      ),
      themeMode: ThemeMode.system,
      home: const HomePage(),
    );
  }
}
