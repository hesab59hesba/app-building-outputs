import 'dart:io';

import 'package:flutter/material.dart';

import '../core/book_category.dart';
import 'arch_mark.dart';

class BookCover extends StatelessWidget {
  const BookCover({
    super.key,
    required this.title,
    required this.author,
    required this.category,
    this.coverPath,
    this.borderRadius = 14,
  });

  final String title;
  final String author;
  final BookCategory category;
  final String? coverPath;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final fallback = _GeneratedCover(
      title: title,
      author: author,
      category: category,
      borderRadius: borderRadius,
    );
    final path = coverPath;
    if (path == null || path.isEmpty) {
      return Semantics(label: title, image: true, child: fallback);
    }
    return ClipRRect(
      borderRadius: radius,
      child: Image.file(
        File(path),
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        semanticLabel: title,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}

class _GeneratedCover extends StatelessWidget {
  const _GeneratedCover({
    required this.title,
    required this.author,
    required this.category,
    required this.borderRadius,
  });

  final String title;
  final String author;
  final BookCategory category;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFE7C57D);
    const paper = Color(0xFFF8F2E6);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 160.0;
        final tiny = width < 84;
        final compact = width < 130;
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: category.coverColors,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Stack(
              fit: StackFit.expand,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const AlignmentDirectional(0.72, -0.82),
                      radius: 1.05,
                      colors: [
                        gold.withValues(alpha: 0.26),
                        gold.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
                PositionedDirectional(
                  end: -width * 0.24,
                  top: -width * 0.14,
                  child: ExcludeSemantics(
                    child: ArchMark(
                      size: width * 0.96,
                      color: gold.withValues(alpha: 0.28),
                      accent: gold.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: width < 100 ? 3 : 5,
                    color: gold.withValues(alpha: 0.9),
                  ),
                ),
                if (tiny)
                  Center(
                    child: ExcludeSemantics(
                      child: ArchMark(
                        size: width * 0.58,
                        color: gold,
                        accent: paper,
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: EdgeInsetsDirectional.fromSTEB(
                      width * 0.12,
                      compact ? 12 : 18,
                      width * 0.09,
                      compact ? 12 : 18,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              category.icon,
                              size: compact ? 14 : 18,
                              color: gold,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'RIWAQ',
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: TextStyle(
                                  color: gold.withValues(alpha: 0.95),
                                  fontSize: compact ? 8 : 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.4,
                                  height: 1.1,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          title,
                          maxLines: compact ? 3 : 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: paper,
                            fontSize: compact ? 14 : 21,
                            fontWeight: FontWeight.w700,
                            height: 1.28,
                          ),
                        ),
                        SizedBox(height: compact ? 6 : 10),
                        Container(
                          width: compact ? 20 : 30,
                          height: 2,
                          color: gold,
                        ),
                        SizedBox(height: compact ? 5 : 8),
                        Text(
                          author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: paper.withValues(alpha: 0.8),
                            fontSize: compact ? 10 : 12,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
