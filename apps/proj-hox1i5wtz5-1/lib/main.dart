import 'package:flutter/material.dart';

import 'state/app_controller.dart';
import 'services/news_service.dart';
import 'ui/screens/home_screen.dart';

void main() {
  runApp(const NewsyApp());
}

/// Root widget. Builds both the light and dark Material 3 themes from a
/// trustworthy deep-blue seed and follows the system theme by default.
class NewsyApp extends StatefulWidget {
  const NewsyApp({super.key, this.newsService});

  final NewsService? newsService;

  @override
  State<NewsyApp> createState() => _NewsyAppState();
}

class _NewsyAppState extends State<NewsyApp> {
  late final AppController _controller =
      AppController(newsService: widget.newsService);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, _) {
        return MaterialApp(
          title: 'Newsy · نيوزي',
          debugShowCheckedModeBanner: false,
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: _controller.themeMode,
          locale: _controller.locale,
          home: HomeScreen(controller: _controller),
        );
      },
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF0F4C81),
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor:
          brightness == Brightness.light ? const Color(0xFFF6F8FB) : null,
    );
  }
}
