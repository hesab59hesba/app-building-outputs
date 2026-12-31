import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'controller.dart';
import 'screens/chat_screen.dart';
import 'screens/home_screen.dart';
import 'screens/projects_screen.dart';
import 'screens/settings_screen.dart';
import 'theme.dart';

void main() {
  runApp(const BuildAIApp());
}

class BuildAIApp extends StatefulWidget {
  const BuildAIApp({super.key});

  @override
  State<BuildAIApp> createState() => _BuildAIAppState();
}

class _BuildAIAppState extends State<BuildAIApp> {
  late final AppController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AppController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final palette = _controller.palette;
        return MaterialApp(
          title: 'BuildAI',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(Brightness.light, palette.seed),
          darkTheme: buildAppTheme(Brightness.dark, palette.seed),
          themeMode: ThemeMode.system,
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: AppShell(controller: _controller),
        );
      },
    );
  }
}

class AppShell extends StatelessWidget {
  final AppController controller;

  const AppShell({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        return Scaffold(
          resizeToAvoidBottomInset: false,
          body: IndexedStack(
            index: controller.tabIndex,
            children: [
              HomeScreen(controller: controller),
              ProjectsScreen(controller: controller),
              ChatScreen(controller: controller),
              SettingsScreen(controller: controller),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.tabIndex,
            onDestinationSelected: (index) {
              if (controller.haptics) HapticFeedback.selectionClick();
              controller.setTab(index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'الرئيسية',
              ),
              NavigationDestination(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder_rounded),
                label: 'المشاريع',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome_rounded),
                label: 'المنشئ',
              ),
              NavigationDestination(
                icon: Icon(Icons.tune_outlined),
                selectedIcon: Icon(Icons.tune_rounded),
                label: 'الإعدادات',
              ),
            ],
          ),
        );
      },
    );
  }
}
