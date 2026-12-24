import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/motion.dart';
import '../state/library_controller.dart';
import '../widgets/arch_mark.dart';
import '../widgets/common.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.dark;
    final s = AppStrings.of(context);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Scaffold(
      backgroundColor: palette.inkDeep,
      body: DecoratedBox(
        decoration: BoxDecoration(gradient: palette.inkGradient),
        child: Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 520),
            curve: RiwaqMotion.enter,
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.scale(
                  scale: 0.94 + 0.06 * value,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ArchMark(
                  size: 108,
                  color: palette.goldBright,
                  accent: palette.onInk,
                ),
                const SizedBox(height: 20),
                Text(
                  s.appName,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: palette.onInk,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  s.tagline,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: palette.onInkMuted,
                      ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: palette.goldBright,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class InitErrorScreen extends StatelessWidget {
  const InitErrorScreen({super.key, required this.controller});

  final LibraryController controller;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      body: SafeArea(
        child: EmptyStateView(
          title: s.initErrorTitle,
          body: s.initErrorBody,
          actionLabel: s.retry,
          actionIcon: Icons.refresh_rounded,
          onAction: controller.initialize,
        ),
      ),
    );
  }
}
