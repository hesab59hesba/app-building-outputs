import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.onDark = false,
  });

  final bool saved;
  final VoidCallback onPressed;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final reduceMotion = context.reduceMotion;
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 200);
    final background = onDark
        ? Colors.white.withValues(alpha: saved ? 0.24 : 0.10)
        : saved
            ? scheme.primaryContainer
            : palette.surfaceAlt;
    final foreground = onDark
        ? AppTheme.featuredText
        : saved
            ? scheme.onPrimaryContainer
            : scheme.onSurfaceVariant;
    final label = saved ? 'محفوظ' : 'احفظ';
    final semanticLabel = saved ? 'إزالة من المحفوظات' : 'احفظ الكود';

    return Tooltip(
      message: semanticLabel,
      child: Semantics(
        button: true,
        toggled: saved,
        label: semanticLabel,
        excludeSemantics: true,
        child: Material(
          color: background,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: onDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : saved
                      ? Colors.transparent
                      : palette.border,
            ),
          ),
          child: InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onPressed();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: duration,
                      transitionBuilder: (child, animation) {
                        return ScaleTransition(
                          scale: CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                          child: child,
                        );
                      },
                      child: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        key: ValueKey<bool>(saved),
                        size: 18,
                        color: foreground,
                      ),
                    ),
                    const SizedBox(width: 6),
                    AnimatedSwitcher(
                      duration: duration,
                      child: Text(
                        label,
                        key: ValueKey<bool>(saved),
                        maxLines: 1,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
