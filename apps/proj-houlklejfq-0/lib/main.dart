import 'package:flutter/material.dart';

import 'app_state.dart';
import 'data_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

void main() {
  runApp(const TawasolApp());
}

class TawasolApp extends StatefulWidget {
  const TawasolApp({super.key, DataStore? store}) : _store = store;

  final DataStore? _store;

  @override
  State<TawasolApp> createState() => _TawasolAppState();
}

class _TawasolAppState extends State<TawasolApp> {
  late final AppState _appState;
  late final Future<void> _loaded;

  @override
  void initState() {
    super.initState();
    _appState = AppState(store: widget._store);
    _loaded = _appState.load();
  }

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _loaded,
      builder: (context, snapshot) {
        final ready = snapshot.connectionState == ConnectionState.done;
        return MaterialApp(
          title: 'تواصل',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: ThemeMode.system,
          builder: (context, child) => Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          ),
          home: ready
              ? AppStateScope(
                  notifier: _appState,
                  child: const HomeShell(),
                )
              : const _Splash(),
        );
      },
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: scheme.surfaceContainerLow,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)],
                ),
              ),
              child: const Icon(Icons.forum_rounded,
                  size: 36, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'تواصل',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                color: scheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
