import 'package:flutter/material.dart';

import 'home_tab.dart';
import 'plans_tab.dart';
import 'progress_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المتمرن المنزلي'),
        centerTitle: true,
      ),
      body: IndexedStack(
        index: _tab,
        children: const [HomeTab(), PlansTab(), ProgressScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center),
            label: 'الخطط',
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: 'التقدم',
          ),
        ],
      ),
    );
  }
}
