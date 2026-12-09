import 'package:flutter/material.dart';

/// Network image with a branded newspaper placeholder used while loading or
/// when the story has no picture.
class ArticleImage extends StatelessWidget {
  const ArticleImage({super.key, required this.url, this.heroTag});

  final String url;
  final Object? heroTag;

  @override
  Widget build(BuildContext context) {
    final Widget image = url.isEmpty
        ? _placeholder(context)
        : Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, Object error, StackTrace? stackTrace) =>
                _placeholder(context),
          );
    if (heroTag == null) return image;
    return Hero(tag: heroTag!, child: image);
  }

  Widget _placeholder(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      color: scheme.surfaceContainerHighest,
      alignment: Alignment.center,
      child: Icon(
        Icons.newspaper,
        size: 32,
        color: scheme.onSurfaceVariant,
      ),
    );
  }
}
