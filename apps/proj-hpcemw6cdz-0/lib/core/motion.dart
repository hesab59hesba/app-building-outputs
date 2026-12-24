import 'package:flutter/material.dart';

class RiwaqMotion {
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration quick = Duration(milliseconds: 180);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration gentle = Duration(milliseconds: 360);

  static const Cubic enter = Cubic(0.2, 0.8, 0.2, 1.0);
  static const Cubic exit = Cubic(0.4, 0.0, 1.0, 1.0);

  static const SpringDescription spring = SpringDescription(
    mass: 1,
    stiffness: 280,
    damping: 26,
  );
}

class RiwaqPageRoute<T> extends PageRouteBuilder<T> {
  RiwaqPageRoute({
    required WidgetBuilder builder,
    super.settings,
  }) : super(
          transitionDuration: const Duration(milliseconds: 320),
          reverseTransitionDuration: const Duration(milliseconds: 240),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.035),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}
