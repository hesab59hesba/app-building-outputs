import 'package:flutter/material.dart';

/// A miniature of the launcher mark: an inked page with a persimmon spine.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 30});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(size * 0.32);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: radius,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Stack(
        children: [
          Positioned(
            left: size * 0.18,
            top: size * 0.18,
            bottom: size * 0.18,
            child: Container(
              width: size * 0.14,
              decoration: BoxDecoration(
                color: scheme.primary,
                borderRadius: BorderRadius.circular(size * 0.07),
              ),
            ),
          ),
          Positioned(
            left: size * 0.42,
            top: size * 0.3,
            right: size * 0.2,
            child: Container(
              height: size * 0.08,
              decoration: BoxDecoration(
                color: scheme.onSurface,
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Positioned(
            left: size * 0.42,
            top: size * 0.48,
            right: size * 0.32,
            child: Container(
              height: size * 0.08,
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
          Positioned(
            left: size * 0.42,
            top: size * 0.66,
            right: size * 0.42,
            child: Container(
              height: size * 0.08,
              decoration: BoxDecoration(
                color: scheme.onSurface.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(size),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
