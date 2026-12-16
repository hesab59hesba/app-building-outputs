import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class BookmarkButton extends StatelessWidget {
  const BookmarkButton({
    super.key,
    required this.saved,
    required this.onPressed,
    this.tooltip,
  });

  final bool saved;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final label =
        tooltip ?? (saved ? 'إزالة من المحفوظات' : 'احفظ للقراءة لاحقًا');

    return IconButton(
      tooltip: label,
      onPressed: () {
        HapticFeedback.lightImpact();
        onPressed();
      },
      icon: TweenAnimationBuilder<double>(
        key: ValueKey<bool>(saved),
        tween: Tween<double>(begin: 0.7, end: 1),
        duration:
            reduceMotion ? Duration.zero : const Duration(milliseconds: 320),
        curve: Curves.easeOutBack,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: Icon(
          saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: saved ? scheme.secondary : scheme.onSurfaceVariant,
          semanticLabel: saved ? 'محفوظ' : label,
        ),
      ),
    );
  }
}
