import 'package:flutter/material.dart';

import '../../models/article.dart';
import '../../state/app_controller.dart';
import '../logo.dart';
import '../strings.dart';
import '../widgets/article_cards.dart';
import '../widgets/category_bar.dart';
import '../widgets/status_views.dart';
import 'article_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (BuildContext context, _) {
        final AppController controller = widget.controller;
        final AppStrings strings = controller.strings;
        return Scaffold(
          appBar: AppBar(
            toolbarHeight: 68,
            title: Row(
              children: [
                const NewsyLogo(size: 36),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.appTitle,
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        strings.tagline,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                tooltip: strings.themeTooltip,
                onPressed: controller.cycleThemeMode,
                icon: Icon(switch (controller.themeMode) {
                  ThemeMode.system => Icons.brightness_auto,
                  ThemeMode.light => Icons.light_mode,
                  ThemeMode.dark => Icons.dark_mode,
                }),
              ),
              TextButton(
                onPressed: () =>
                    controller.setLanguage(arabic: !controller.arabic),
                child: Text(
                  strings.language,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: controller.setQuery,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: strings.searchHint,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: controller.query.isEmpty
                        ? null
                        : IconButton(
                            tooltip: strings.clearSearch,
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              controller.clearQuery();
                            },
                          ),
                    filled: true,
                    fillColor: Theme.of(context).colorScheme.surfaceContainerHighest,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              CategoryBar(
                selected: controller.category,
                strings: strings,
                onSelect: controller.setCategory,
              ),
              Expanded(child: _Feed(controller: controller, strings: strings)),
            ],
          ),
        );
      },
    );
  }
}

class _Feed extends StatelessWidget {
  const _Feed({required this.controller, required this.strings});

  final AppController controller;
  final AppStrings strings;

  void _openArticle(BuildContext context, Article article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            ArticleScreen(article: article, strings: strings),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (controller.loading && controller.articles.isEmpty) {
      return LoadingFeed(message: strings.loadingNews);
    }
    if (controller.hasError && controller.articles.isEmpty) {
      return StatusView(
        icon: Icons.cloud_off,
        title: strings.errorTitle,
        body: controller.errorToken == 'blocked'
            ? strings.errorBlocked
            : strings.errorBody,
        actionLabel: strings.retry,
        onAction: () => controller.refresh(force: true),
      );
    }
    if (controller.articles.isEmpty) {
      return StatusView(
        icon: Icons.newspaper,
        title: strings.emptyTitle,
        body: strings.emptyHint,
      );
    }

    final List<Article> articles = controller.articles;
    return RefreshIndicator(
      onRefresh: () => controller.refresh(force: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: articles.length,
        separatorBuilder: (BuildContext context, int index) =>
            const Divider(indent: 16, endIndent: 16, height: 1),
        itemBuilder: (BuildContext context, int index) {
          final Article article = articles[index];
          return index == 0
              ? FeaturedArticleCard(
                  article: article,
                  strings: strings,
                  onTap: () => _openArticle(context, article),
                )
              : ArticleTile(
                  article: article,
                  strings: strings,
                  onTap: () => _openArticle(context, article),
                );
        },
      ),
    );
  }
}
