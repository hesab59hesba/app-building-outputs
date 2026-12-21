import 'package:flutter/material.dart';

class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.value,
    this.size = 84,
    this.label,
    this.color,
  });

  final double value;
  final double size;
  final String? label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final double safeValue = value.clamp(0.0, 1.0).toDouble();
    final String visibleLabel = label ?? '${(safeValue * 100).round()}%';

    return Semantics(
      label: label ?? '$visibleLabel complete',
      child: ExcludeSemantics(
        child: SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: safeValue),
                duration: const Duration(milliseconds: 450),
                curve: Curves.easeOutCubic,
                builder:
                    (BuildContext context, double animated, Widget? child) {
                  return SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: animated,
                      strokeWidth: size * 0.09,
                      strokeCap: StrokeCap.round,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: color ?? scheme.primary,
                    ),
                  );
                },
              ),
              Text(
                visibleLabel,
                style:
                    (size >= 80 ? textTheme.titleLarge : textTheme.titleMedium)
                        ?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
