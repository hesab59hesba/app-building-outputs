import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: 'شعار أكواد ومشاركات',
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: scheme.primary,
          borderRadius: BorderRadius.circular(size * 0.32),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.22),
              blurRadius: size * 0.35,
              offset: Offset(0, size * 0.14),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                '</>',
                style: TextStyle(
                  fontFamily: 'monospace',
                  fontFamilyFallback: const [
                    'Menlo',
                    'Courier New',
                    'Courier',
                  ],
                  fontSize: size * 0.26,
                  fontWeight: FontWeight.w800,
                  color: scheme.onPrimary,
                  letterSpacing: -0.8,
                ),
              ),
            ),
            Positioned(
              top: size * 0.16,
              right: size * 0.16,
              child: Container(
                width: size * 0.13,
                height: size * 0.13,
                decoration: BoxDecoration(
                  color: scheme.secondary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
