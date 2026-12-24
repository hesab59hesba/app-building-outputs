import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_strings.dart';
import 'core/app_theme.dart';
import 'data/library_repository.dart';
import 'data/local_library_repository.dart';
import 'screens/home_shell.dart';
import 'screens/startup_screens.dart';
import 'state/library_controller.dart';

class RiwaqApp extends StatefulWidget {
  const RiwaqApp({super.key, this.repository});

  final LibraryRepository? repository;

  @override
  State<RiwaqApp> createState() => _RiwaqAppState();
}

class _RiwaqAppState extends State<RiwaqApp> {
  late final LibraryRepository _repository;
  late final LibraryController _controller;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? LocalLibraryRepository();
    _controller = LibraryController(_repository);
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(_repository.dispose());
    super.dispose();
  }

  Widget _buildHome() {
    final controller = _controller;
    if (controller.isInitializing) {
      return const SplashScreen();
    }
    if (controller.hasInitError) {
      return InitErrorScreen(controller: controller);
    }
    return HomeShell(controller: controller);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'RIWAQ',
          theme: RiwaqTheme.light(),
          darkTheme: RiwaqTheme.dark(),
          themeMode: _controller.themeMode,
          locale: _controller.locale,
          supportedLocales: AppStrings.supportedLocales,
          localizationsDelegates: const [
            AppStrings.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: _buildHome(),
        );
      },
    );
  }
}
