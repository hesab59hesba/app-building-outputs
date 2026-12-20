import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/news_tile.dart';
import '../widgets/section_header.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الأخبار')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              const SectionHeader(title: 'آخر الأخبار'),
              ...state.news.map(
                (article) => NewsTile(state: state, article: article),
              ),
            ],
          );
        },
      ),
    );
  }
}
