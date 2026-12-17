import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app.dart';
import '../models/snippet.dart';
import '../theme/app_theme.dart';

class CopyCodeButton extends StatefulWidget {
  const CopyCodeButton({
    super.key,
    required this.snippet,
    this.expanded = false,
    this.compact = false,
    this.inverse = false,
  });

  final Snippet snippet;
  final bool expanded;
  final bool compact;
  final bool inverse;

  @override
  State<CopyCodeButton> createState() => _CopyCodeButtonState();
}

class _CopyCodeButtonState extends State<CopyCodeButton> {
  Timer? _resetTimer;
  bool _copied = false;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.snippet.code));
    if (!mounted) {
      return;
    }
    AppScope.of(context).recordCopy(widget.snippet.id);
    await HapticFeedback.mediumImpact();
    if (!mounted) {
      return;
    }
    setState(() => _copied = true);
    _resetTimer?.cancel();
    _resetTimer = Timer(const Duration(milliseconds: 1700), () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.palette;
    final reduceMotion = context.reduceMotion;
    final background = _copied
        ? palette.success
        : widget.inverse
            ? AppTheme.featuredText
            : scheme.primary;
    final foreground = _copied
        ? scheme.onPrimary
        : widget.inverse
            ? const Color(0xFF173F35)
            : scheme.onPrimary;
    final label = _copied
        ? 'تم النسخ'
        : widget.compact
            ? 'نسخ'
            : 'نسخ الكود';
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    return Semantics(
      button: true,
      label: _copied ? 'تم نسخ الكود' : 'نسخ الكود',
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: background),
        duration: duration,
        builder: (context, color, _) {
          return Material(
            color: color ?? background,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _copy,
              child: SizedBox(
                height: 48,
                width: widget.expanded ? double.infinity : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: widget.expanded
                      ? Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: _buttonContent(
                              context,
                              label,
                              foreground,
                              reduceMotion,
                            ),
                          ),
                        )
                      : _buttonContent(
                          context,
                          label,
                          foreground,
                          reduceMotion,
                        ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buttonContent(
    BuildContext context,
    String label,
    Color foreground,
    bool reduceMotion,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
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
            _copied ? Icons.check_rounded : Icons.content_copy_rounded,
            key: ValueKey<bool>(_copied),
            size: 18,
            color: foreground,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: foreground,
              ),
        ),
      ],
    );
  }
}
