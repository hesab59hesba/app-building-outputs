import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

class InkTabBar extends StatelessWidget {
  const InkTabBar({
    super.key,
    required this.currentIndex,
    required this.onChanged,
    required this.onCompose,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;
  final VoidCallback onCompose;

  static const List<_TabSpec> _tabs = [
    _TabSpec(
      label: 'اكتشف',
      icon: Icons.explore_outlined,
      activeIcon: Icons.explore_rounded,
    ),
    _TabSpec(
      label: 'محفوظاتي',
      icon: Icons.bookmark_border_rounded,
      activeIcon: Icons.bookmark_rounded,
    ),
    _TabSpec(
      label: 'ملفي',
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 72,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: palette.border),
          boxShadow: [
            BoxShadow(
              color: palette.shadow.withValues(
                alpha: theme.brightness == Brightness.dark ? 0.35 : 0.10,
              ),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: _TabItem(
                spec: _tabs[0],
                selected: currentIndex == 0,
                onTap: () => _select(0),
              ),
            ),
            Expanded(
              child: _TabItem(
                spec: _tabs[1],
                selected: currentIndex == 1,
                onTap: () => _select(1),
              ),
            ),
            Expanded(child: _ComposeItem(onTap: onCompose)),
            Expanded(
              child: _TabItem(
                spec: _tabs[2],
                selected: currentIndex == 2,
                onTap: () => _select(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _select(int index) {
    if (currentIndex == index) {
      return;
    }
    HapticFeedback.selectionClick();
    onChanged(index);
  }
}

class _ComposeItem extends StatelessWidget {
  const _ComposeItem({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      label: 'شارك كودًا',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            HapticFeedback.mediumImpact();
            onTap();
          },
          borderRadius: BorderRadius.circular(19),
          child: Container(
            decoration: BoxDecoration(
              color: scheme.secondary,
              borderRadius: BorderRadius.circular(19),
              boxShadow: [
                BoxShadow(
                  color: scheme.secondary.withValues(alpha: 0.26),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: 22,
                  color: scheme.onSecondary,
                ),
                const SizedBox(height: 3),
                Text(
                  'شارك',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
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

class _TabSpec {
  const _TabSpec({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.spec,
    required this.selected,
    required this.onTap,
  });

  final _TabSpec spec;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    final duration = context.motion(const Duration(milliseconds: 240));

    return Semantics(
      button: true,
      selected: selected,
      label: spec.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(19),
          child: AnimatedContainer(
            duration: duration,
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: selected ? scheme.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(19),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  selected ? spec.activeIcon : spec.icon,
                  size: 22,
                  color: selected ? scheme.onPrimary : palette.muted,
                ),
                const SizedBox(height: 3),
                Text(
                  spec.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: selected ? scheme.onPrimary : palette.muted,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    fontSize: 11.5,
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
