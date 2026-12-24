import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/motion.dart';
import 'arch_mark.dart';

class PressableScale extends StatefulWidget {
  const PressableScale({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius,
    this.semanticLabel,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final VoidCallback? onTap;
  final BorderRadius? borderRadius;
  final String? semanticLabel;
  final double pressedScale;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return Semantics(
      button: widget.onTap != null,
      label: widget.semanticLabel,
      child: AnimatedScale(
        scale: _pressed && widget.onTap != null ? widget.pressedScale : 1.0,
        duration: reduceMotion ? Duration.zero : RiwaqMotion.fast,
        curve: Curves.easeOut,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            onHighlightChanged: _setPressed,
            borderRadius: widget.borderRadius ?? BorderRadius.circular(16),
            splashColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            highlightColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.06),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

void showRiwaqSnack(
  BuildContext context, {
  required String message,
  String? description,
  IconData? icon,
  bool isError = false,
}) {
  final palette = RiwaqPalette.of(context);
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: Duration(seconds: description == null ? 3 : 5),
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              icon ??
                  (isError
                      ? Icons.error_outline_rounded
                      : Icons.check_circle_outline_rounded),
              color: isError ? palette.danger : palette.goldBright,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: palette.onInk,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                if (description != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.onInkMuted,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final forward = Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 4,
                    height: 20,
                    decoration: BoxDecoration(
                      color: palette.gold,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                ],
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14),
                  child: Text(
                    subtitle!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            onPressed: onAction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!),
                const SizedBox(width: 2),
                Icon(forward, size: 20),
              ],
            ),
          ),
      ],
    );
  }
}

class EmptyStateView extends StatelessWidget {
  const EmptyStateView({
    super.key,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.actionIcon,
    this.compact = false,
  });

  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData? actionIcon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 24,
            vertical: compact ? 20 : 32,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 104 : 132,
                height: compact ? 104 : 132,
                decoration: BoxDecoration(
                  gradient: palette.inkGradient,
                  borderRadius: BorderRadius.circular(compact ? 30 : 38),
                  border: Border.all(
                    color: palette.goldBright.withValues(alpha: 0.4),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: palette.inkDeep.withValues(alpha: 0.24),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Center(
                  child: ArchMark(
                    size: compact ? 66 : 84,
                    color: palette.goldBright,
                    accent: palette.onInk,
                  ),
                ),
              ),
              SizedBox(height: compact ? 18 : 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: compact
                    ? theme.textTheme.titleLarge
                    : theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 24),
                ConstrainedBox(
                  constraints:
                      const BoxConstraints(maxWidth: 320, minWidth: 220),
                  child: FilledButton.icon(
                    onPressed: onAction,
                    icon: Icon(actionIcon ?? Icons.lock_open_rounded),
                    label: Text(actionLabel!, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class RiwaqNavBar extends StatelessWidget {
  const RiwaqNavBar({
    super.key,
    required this.selectedIndex,
    required this.onHome,
    required this.onLibrary,
    required this.onAdmin,
  });

  final int selectedIndex;
  final VoidCallback onHome;
  final VoidCallback onLibrary;
  final VoidCallback onAdmin;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: _NavSurface(
            children: [
              _NavItem(
                label: s.navDiscover,
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore_rounded,
                selected: selectedIndex == 0,
                onTap: onHome,
              ),
              _NavItem(
                label: s.navLibrary,
                icon: Icons.local_library_outlined,
                activeIcon: Icons.local_library_rounded,
                selected: selectedIndex == 1,
                onTap: onLibrary,
              ),
              _NavItem(
                label: s.navAdmin,
                icon: Icons.lock_outline_rounded,
                activeIcon: Icons.lock_rounded,
                selected: false,
                onTap: onAdmin,
                tooltip: s.adminTooltip,
                gold: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavSurface extends StatelessWidget {
  const _NavSurface({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        gradient: palette.inkGradient,
        borderRadius: BorderRadius.circular(RiwaqRadius.xl),
        border: Border.all(color: palette.goldBright.withValues(alpha: 0.26)),
        boxShadow: [
          BoxShadow(
            color: palette.inkDeep.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(children: children),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.onTap,
    this.tooltip,
    this.gold = false,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final VoidCallback onTap;
  final String? tooltip;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.of(context);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final activeColor = gold ? palette.goldBright : palette.goldBright;
    final inactiveColor = palette.onInkMuted;
    final content = Semantics(
      selected: selected,
      button: true,
      label: label,
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : RiwaqMotion.standard,
        curve: RiwaqMotion.enter,
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? palette.goldBright.withValues(alpha: 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected
                ? palette.goldBright.withValues(alpha: 0.36)
                : Colors.transparent,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? activeIcon : icon,
              size: 23,
              color: (selected || gold) ? activeColor : inactiveColor,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: (selected || gold) ? palette.onInk : inactiveColor,
                    fontWeight:
                        selected || gold ? FontWeight.w700 : FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
    return Expanded(
      child: Tooltip(
        message: tooltip ?? label,
        excludeFromSemantics: true,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(22),
            splashColor: palette.goldBright.withValues(alpha: 0.12),
            highlightColor: palette.goldBright.withValues(alpha: 0.06),
            child: content,
          ),
        ),
      ),
    );
  }
}
