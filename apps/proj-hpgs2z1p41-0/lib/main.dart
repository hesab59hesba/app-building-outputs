import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_store.dart';
import 'screens.dart';
import 'theme.dart';

void main() {
  runApp(const SandouqiApp());
}

class SandouqiApp extends StatefulWidget {
  const SandouqiApp({super.key, this.store});

  final AppStore? store;

  @override
  State<SandouqiApp> createState() => _SandouqiAppState();
}

class _SandouqiAppState extends State<SandouqiApp> {
  late final AppStore _store = widget.store ?? AppStore();

  @override
  void dispose() {
    if (widget.store == null) {
      _store.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'صندوقي',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(Brightness.light),
      darkTheme: buildAppTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: _AppShell(store: _store),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({required this.store});

  final AppStore store;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _index = 0;

  void _goTo(int index) {
    if (index == _index) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (BuildContext context, Widget? _) {
        final AppStore store = widget.store;
        return Scaffold(
          body: IndexedStack(
            index: _index,
            children: <Widget>[
              HomeScreen(store: store, onNavigate: _goTo),
              ExpensesScreen(store: store),
              SettleScreen(store: store),
              MembersScreen(store: store),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTo,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            destinations: const <NavigationDestination>[
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'الرئيسية',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'المصاريف',
              ),
              NavigationDestination(
                icon: Icon(Icons.swap_horiz_outlined),
                selectedIcon: Icon(Icons.swap_horiz_rounded),
                label: 'التسوية',
              ),
              NavigationDestination(
                icon: Icon(Icons.group_outlined),
                selectedIcon: Icon(Icons.group_rounded),
                label: 'الأعضاء',
              ),
            ],
          ),
        );
      },
    );
  }
}
